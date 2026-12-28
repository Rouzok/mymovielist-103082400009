import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../controllers/lokasi_controller.dart';
import '../models/film.dart';
import '../models/lokasi.dart';
import '../models/ulasan.dart';
import '../pages/peta_page.dart';
import '../utils/film_helper.dart';

Future<bool> bukaBagikanUlasan(
  BuildContext context,
  Film film,
  List<Lokasi> lokasi, {
  Ulasan? sebelumnya,
  Future<void> Function()? sebelumPublikasi,
}) async {
  final controller = Get.find<FilmController>();
  final indeks = film.indeksLokasi;
  final dipilih = indeks != null && indeks >= 0 && indeks < lokasi.length
      ? lokasi[indeks]
      : null;
  var tersimpan = sebelumPublikasi == null;
  return await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        enableDrag: false,
        isDismissible: false,
        builder: (_) => FormUlasan(
          publikFilm: true,
          helper: controller.helper,
          data: Ulasan(
            id: sebelumnya?.id,
            judul: film.judul,
            namaPengulas: '',
            rating: film.rating,
            ulasan: film.catatan,
            genre: film.genre,
            jenis: film.jenisTempat ?? sebelumnya?.jenis ?? 'none',
            publik: film.jenisTempat == null
                ? sebelumnya?.publik
                : dipilih?.osm,
            lokasi: dipilih?.osm == null ? null : dipilih,
          ),
          simpan: (data) async {
            if (!tersimpan) {
              await sebelumPublikasi!();
              tersimpan = true;
            }
            try {
              await controller.ulasan.bagikanFilm(film.id, data);
            } catch (_) {
              throw const _PublikasiGagal();
            } finally {
              await controller.muatFilm();
            }
          },
        ),
      ) ??
      false;
}

class _PublikasiGagal implements Exception {
  const _PublikasiGagal();
}

class FormUlasan extends StatefulWidget {
  const FormUlasan({
    super.key,
    this.data,
    required this.simpan,
    this.publikFilm = false,
    this.helper = const FilmHelper(),
  });

  final Ulasan? data;
  final Future<void> Function(Ulasan) simpan;
  final bool publikFilm;
  final FilmHelper helper;

  @override
  State<FormUlasan> createState() => _FormUlasanState();
}

class _FormUlasanState extends State<FormUlasan> {
  final form = GlobalKey<FormState>();
  final nilai = <String, String>{};
  late double rating = widget.data?.rating ?? 5;
  late String jenis = widget.data?.jenis ?? 'none';
  late Referensi? publik = widget.data?.publik;
  late Lokasi? lokasi = widget.data?.lokasi;
  bool memuat = false;
  bool gagalMuat = false;
  bool memuatNama = false;
  bool gagalMuatNama = false;
  String? namaPublik;
  @override
  void initState() {
    super.initState();
    if (widget.publikFilm || widget.data?.id == null) muatNamaPublik();
    if (!widget.publikFilm &&
        widget.data?.id != null &&
        (jenis == 'bioskop' || jenis == 'lainnya')) {
      muat();
    }
  }

  Future<void> muatNamaPublik() async {
    memuatNama = true;
    try {
      final nama = (await widget.helper.bacaProfil())['namaPublik']?.trim();
      if (nama != null && nama.isNotEmpty) namaPublik = nama;
    } catch (_) {
      gagalMuatNama = true;
    }
    if (mounted) setState(() => memuatNama = false);
  }

  Future<void> muat() async {
    setState(() {
      memuat = true;
      gagalMuat = false;
    });
    try {
      lokasi = await LokasiController().lokasiUlasan(widget.data!.id!);
    } catch (_) {
      gagalMuat = true;
    }
    if (mounted) setState(() => memuat = false);
  }

  bool sibuk = false;
  bool gagalPublikasi = false;
  String? pesan;

  Future<void> simpan() async {
    if (sibuk || memuatNama || !form.currentState!.validate()) return;
    form.currentState!.save();
    setState(() {
      sibuk = true;
      pesan = null;
    });
    try {
      await widget.simpan(
        Ulasan(
          id: widget.data?.id,
          jenis: jenis,
          publik: publik,
          lokasi: lokasi,
          genre: widget.data?.genre,
          judul: nilai['Judul film']!,
          namaPengulas: namaPublik ?? nilai['Nama samaran']!,
          rating: rating,
          ulasan: nilai['Ulasan']!,
        ),
      );
      if (mounted) Navigator.pop(context, widget.publikFilm ? true : null);
    } catch (error) {
      if (mounted) {
        setState(() {
          sibuk = false;
          gagalPublikasi = error is _PublikasiGagal;
          pesan = gagalPublikasi
              ? 'Review tersimpan di perangkat. Publikasi gagal.'
              : widget.publikFilm
              ? 'Gagal menyimpan review di perangkat. Coba lagi.'
              : error is FirebaseException && error.code == 'permission-denied'
              ? 'Akun ini tidak memiliki izin untuk menyimpan ulasan ini.'
              : 'Gagal menyimpan ulasan. Periksa koneksi dan izin Firestore.';
        });
      }
    }
  }

  Widget isian(
    String label,
    String? awal, {
    int baris = 1,
    bool baca = false,
  }) => TextFormField(
    enabled: !sibuk,
    readOnly: baca,
    initialValue: awal,
    decoration: InputDecoration(labelText: label),
    maxLines: baris,
    validator: (text) => text!.trim().isEmpty ? 'Wajib diisi' : null,
    onSaved: (text) => nilai[label] = text!.trim(),
  );

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final publikFilm = widget.publikFilm;
    return PopScope(
      canPop: !sibuk,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: SafeArea(
          child: Form(
            key: form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  publikFilm
                      ? data?.id == null
                            ? 'Pratinjau Publik'
                            : 'Perbarui Ulasan Publik'
                      : data == null
                      ? 'Tambah Ulasan'
                      : 'Edit Ulasan',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                isian('Judul film', data?.judul, baca: publikFilm),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: memuatNama
                      ? const LinearProgressIndicator(
                          semanticsLabel: 'Memuat nama tampilan',
                        )
                      : namaPublik != null
                      ? Text('Dipublikasikan sebagai ${namaPublik!}')
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (gagalMuatNama)
                              const Text(
                                'Nama profil gagal dimuat. Isi nama samaran untuk ulasan ini.',
                              ),
                            isian('Nama samaran', data?.namaPengulas),
                          ],
                        ),
                ),
                isian('Ulasan', data?.ulasan, baris: 3, baca: publikFilm),
                const SizedBox(height: 16),
                Text('Rating: ${rating.toStringAsFixed(1)}'),
                if (!publikFilm)
                  Slider(
                    value: rating,
                    max: 10,
                    divisions: 20,
                    onChanged: sibuk
                        ? null
                        : (value) => setState(() => rating = value),
                  ),
                if (publikFilm) ...[
                  if (data?.genre case final genre?) Text(genre.label),
                  Text(tempatMenonton[jenis]!),
                  if (jenis == 'bioskop' && publik != null)
                    Text(lokasi?.nama ?? 'Bioskop OpenStreetMap'),
                ] else
                  DropdownButtonFormField<String>(
                    initialValue: jenis,
                    decoration: const InputDecoration(
                      labelText: 'Tempat menonton (opsional)',
                    ),
                    items: [
                      for (final e in tempatMenonton.entries)
                        DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ],
                    onChanged: sibuk || memuat || gagalMuat
                        ? null
                        : (v) => setState(() {
                            if (v != jenis) {
                              jenis = v!;
                              lokasi = null;
                              publik = null;
                            }
                          }),
                  ),
                if (!publikFilm &&
                    (jenis == 'bioskop' || jenis == 'lainnya')) ...[
                  OutlinedButton.icon(
                    icon: const Icon(Icons.place),
                    label: Text(lokasi?.nama ?? 'Pilih Lokasi'),
                    onPressed: sibuk || memuat || gagalMuat
                        ? null
                        : () async {
                            FocusScope.of(context).unfocus();
                            final l = await bukaPeta(context, awal: lokasi);
                            if (mounted && l != null) {
                              setState(() {
                                lokasi = l;
                                publik = null;
                                pesan = null;
                              });
                            }
                          },
                  ),
                  if (jenis == 'bioskop' && !publikFilm)
                    SwitchListTile(
                      title: const Text('Bagikan bioskop ke publik'),
                      subtitle: const Text(
                        'Hanya bioskop dari hasil pencarian atau Bioskop Terdekat.',
                      ),
                      value: publik != null,
                      onChanged:
                          sibuk ||
                              memuat ||
                              gagalMuat ||
                              (lokasi?.osm == null && publik == null)
                          ? null
                          : (v) =>
                                setState(() => publik = v ? lokasi?.osm : null),
                    ),
                ],
                if (gagalMuat)
                  TextButton(
                    onPressed: muat,
                    child: const Text('Gagal membaca lokasi. Coba lagi'),
                  ),
                if (pesan != null)
                  Text(
                    pesan!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                FilledButton(
                  onPressed: sibuk || memuat || gagalMuat || memuatNama
                      ? null
                      : simpan,
                  child: Text(
                    sibuk
                        ? 'Menyimpan…'
                        : gagalPublikasi
                        ? 'Coba Lagi'
                        : publikFilm
                        ? data?.id == null
                              ? 'Konfirmasi Publikasi'
                              : 'Perbarui Ulasan Publik'
                        : 'SIMPAN',
                  ),
                ),
                TextButton(
                  onPressed: sibuk ? null : () => Navigator.pop(context),
                  child: Text(
                    publikFilm
                        ? (gagalPublikasi ? 'Tutup' : 'Kembali')
                        : 'BATAL',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
