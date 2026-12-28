import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';

class KameraFilmPage extends StatefulWidget {
  const KameraFilmPage({super.key, required this.idFilm});

  final String idFilm;

  @override
  State<KameraFilmPage> createState() => _KameraFilmPageState();
}

class _KameraFilmPageState extends State<KameraFilmPage>
    with WidgetsBindingObserver {
  final kamera = Rxn<CameraController>();
  final foto = Rxn<XFile>();
  final pesan = RxnString();
  final jumlahTugas = 0.obs;
  Future<void> antrean = Future<void>.value();
  bool aplikasiAktif = true;
  List<CameraDescription> daftarKamera = [];
  CameraDescription? pilihanKamera;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    antrekan(bukaKamera, 'Kamera tidak dapat dibuka.');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState status) {
    final aktif = status == AppLifecycleState.resumed;
    if (aktif == aplikasiAktif) return;
    aplikasiAktif = aktif;

    if (aktif) {
      antrekan(() async {
        if (pesan.value == null) await bukaKamera();
      }, 'Kamera tidak dapat dibuka kembali.');
    } else {
      antrekan(lepasKamera, 'Kamera tidak dapat dilepas.');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(
      antrean.then((_) => lepasKamera()).catchError((Object galat) {
        debugPrint('Gagal melepas kamera: $galat');
      }),
    );
    super.dispose();
  }

  void antrekan(Future<void> Function() tugas, String pesanGagal) {
    jumlahTugas.value++;
    // Tunggu operasi sebelumnya agar kamera tidak dilepas saat mengambil foto.
    antrean = antrean.then((_) async {
      if (!mounted) return;
      try {
        await tugas();
      } catch (galat) {
        if (!mounted) return;
        pesan.value = switch (galat) {
          CameraException(
            code: 'CameraAccessDenied' || 'CameraAccessDeniedWithoutPrompt',
          ) =>
            'Izinkan akses kamera di pengaturan perangkat.',
          CameraException(code: 'CameraAccessRestricted') =>
            'Akses kamera dibatasi pada perangkat ini.',
          _ => pesanGagal,
        };
      } finally {
        if (mounted) jumlahTugas.value--;
      }
    });
  }

  Future<void> lepasKamera() async {
    final pengendali = kamera.value;
    kamera.value = null;
    await pengendali?.dispose();
  }

  Future<void> bukaKamera() async {
    if (!aplikasiAktif || !mounted) return;
    pesan.value = null;

    if (daftarKamera.isEmpty) daftarKamera = await availableCameras();
    if (!aplikasiAktif || !mounted) return;
    if (daftarKamera.isEmpty) {
      pesan.value = 'Kamera tidak tersedia pada perangkat ini.';
      return;
    }

    final pilihan = pilihanKamera ??= daftarKamera.firstWhere(
      (kamera) => kamera.lensDirection == CameraLensDirection.back,
      orElse: () => daftarKamera.first,
    );
    await lepasKamera();
    if (!aplikasiAktif || !mounted) return;

    final baru = CameraController(
      pilihan,
      ResolutionPreset.high,
      enableAudio: false,
    );
    try {
      await baru.initialize();
      if (mounted && aplikasiAktif) kamera.value = baru;
    } finally {
      if (kamera.value != baru) await baru.dispose();
    }
  }

  Future<void> ambilFoto() async {
    final pengendali = kamera.value;
    if (pengendali == null || !aplikasiAktif) return;
    pesan.value = null;
    final hasil = await pengendali.takePicture();
    if (mounted) foto.value = hasil;
  }

  Future<void> tinjauFoto(XFile hasil) async {
    final disetujui = await Get.bottomSheet<bool>(
      FractionallySizedBox(
        heightFactor: 0.85,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Image.file(
                    File(hasil.path),
                    fit: BoxFit.contain,
                    semanticLabel: 'Foto poster',
                  ),
                ),
                const SizedBox(height: 16),
                OverflowBar(
                  alignment: MainAxisAlignment.end,
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: () => Get.back<bool>(result: false),
                      child: const Text('Tutup'),
                    ),
                    FilledButton(
                      onPressed: () => Get.back<bool>(result: true),
                      child: const Text('Gunakan Foto Ini'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
    );
    if (!mounted || disetujui != true) return;

    final c = Get.find<FilmController>();
    if (!await c.setPosterPath(widget.idFilm, hasil.path) || !mounted) return;
    Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kamera Film')),
      body: SafeArea(child: Obx(bangunKamera)),
    );
  }

  Widget bangunKamera() {
    final pengendali = kamera.value;
    final hasil = foto.value;
    final pesanKamera = pesan.value;
    final sibuk = jumlahTugas.value > 0;
    final lensaLain = pilihanKamera?.lensDirection == CameraLensDirection.front
        ? CameraLensDirection.back
        : CameraLensDirection.front;
    final kameraLain = daftarKamera.firstWhereOrNull(
      (kamera) => kamera.lensDirection == lensaLain,
    );

    return Column(
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (pengendali != null)
                Center(child: CameraPreview(pengendali))
              else if (sibuk)
                const Center(child: CircularProgressIndicator()),
              if (hasil != null)
                Positioned(
                  right: 16,
                  top: 16,
                  child: SizedBox.square(
                    dimension: 60,
                    child: Material(
                      borderRadius: BorderRadius.circular(8),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: sibuk ? null : () => tinjauFoto(hasil),
                        child: Image.file(
                          File(hasil.path),
                          fit: BoxFit.cover,
                          semanticLabel: 'Lihat foto yang diambil',
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (pesanKamera != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(pesanKamera, textAlign: TextAlign.center),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (pengendali == null && pesanKamera != null)
                FilledButton(
                  onPressed: sibuk
                      ? null
                      : () =>
                            antrekan(bukaKamera, 'Kamera tidak dapat dibuka.'),
                  child: const Text('Coba Lagi'),
                )
              else ...[
                OutlinedButton.icon(
                  onPressed: sibuk || pengendali == null || kameraLain == null
                      ? null
                      : () {
                          pilihanKamera = kameraLain;
                          antrekan(bukaKamera, 'Kamera tidak dapat diganti.');
                        },
                  icon: const Icon(Icons.cameraswitch_outlined),
                  label: const Text('Ganti Kamera'),
                ),
                FilledButton.icon(
                  onPressed: sibuk || pengendali == null
                      ? null
                      : () => antrekan(ambilFoto, 'Foto gagal diambil.'),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Ambil Foto'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
