import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../models/lokasi.dart';
import '../pages/lokasi_page.dart';
import 'form_ulasan.dart';

class FormFilm extends StatefulWidget {
  const FormFilm({super.key, this.film, required this.tataLetak});

  final Film? film;
  final Widget Function(Widget isian, List<Widget> aksi) tataLetak;

  @override
  State<FormFilm> createState() => _FormFilmState();
}

class _FormFilmState extends State<FormFilm> {
  final kunciForm = GlobalKey<FormState>();
  late final pengendaliJudul = TextEditingController(text: widget.film?.judul);
  late final pengendaliCatatan = TextEditingController(
    text: widget.film?.catatan,
  );
  late final genre = (widget.film?.genre ?? FilmGenres.action).obs;
  late final rating = (widget.film?.rating ?? 5.0).obs;
  late final tanggalTonton =
      (widget.film?.tglTonton ?? DateUtils.dateOnly(DateTime.now())).obs;
  late final controller = Get.find<FilmController>();
  List<Lokasi>? lokasi;
  late String jenis = widget.film?.jenisTempat ?? 'none';
  late int? indeksLokasi = widget.film?.indeksLokasi;
  bool gagalMuat = false;
  bool menyimpan = false;
  String? pesan;

  @override
  void initState() {
    super.initState();
    final film = widget.film;
    if (film == null) {
      lokasi = [];
    } else {
      muatLokasi(film.id);
    }
  }

  Future<void> muatLokasi(String id) async {
    setState(() => gagalMuat = false);
    try {
      final hasil = await controller.lokasiFilm(id);
      if (mounted) setState(() => lokasi = hasil);
    } catch (_) {
      if (mounted) setState(() => gagalMuat = true);
    }
  }

  Future<void> pilihLokasi() async {
    FocusScope.of(context).unfocus();
    final titik = await LokasiPage.pilih(context);
    if (!mounted || titik == null) return;
    setState(() {
      lokasi = [titik];
      indeksLokasi = 0;
    });
  }

  @override
  void dispose() {
    pengendaliJudul.dispose();
    pengendaliCatatan.dispose();
    super.dispose();
  }

  Future<void> pilihTanggal() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate: tanggalTonton.value,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Pilih tanggal tonton',
      cancelText: 'BATAL',
      confirmText: 'PILIH',
    );
    if (!mounted || tanggal == null) return;

    tanggalTonton.value = tanggal;
  }

  Future<void> simpan() async {
    if (menyimpan || lokasi == null || !kunciForm.currentState!.validate()) {
      return;
    }
    final filmLama = widget.film;
    final indeks = indeksLokasi;
    final lokasiTerpilih = [
      if (jenis != 'none' && indeks != null && indeks >= 0 && indeks < lokasi!.length)
        lokasi![indeks],
    ];
    final film = Film(
      id: filmLama?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      judul: pengendaliJudul.text.trim(),
      genre: genre.value,
      rating: rating.value,
      tglTonton: tanggalTonton.value,
      catatan: pengendaliCatatan.text.trim(),
      posterPath: filmLama?.posterPath,
      ulasanPublikId: filmLama?.ulasanPublikId,
      jenisTempat: jenis,
      indeksLokasi: lokasiTerpilih.isEmpty ? null : 0,
    );
    setState(() {
      menyimpan = true;
      pesan = null;
    });
    try {
      Future<void> simpanPribadi() =>
          controller.simpanFilm(film, lokasiTerpilih, baru: filmLama == null);
      if (filmLama == null) {
        final bagikan = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Simpan Review'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Kembali'),
              ),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Simpan Pribadi'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Bagikan ke Publik'),
              ),
            ],
          ),
        );
        if (!mounted || bagikan == null) return;
        if (bagikan) {
          if (film.catatan.isEmpty) {
            setState(() => pesan = 'Isi catatan sebelum membagikan review.');
            return;
          }
          var tersimpan = false;
          final berhasil = await bukaBagikanUlasan(
            context,
            film,
            lokasiTerpilih,
            sebelumPublikasi: () async {
              await simpanPribadi();
              tersimpan = true;
            },
          );
          if (!mounted || !tersimpan) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                berhasil
                    ? 'Review dibagikan ke publik.'
                    : 'Review tersimpan di perangkat. Publikasi gagal.',
              ),
            ),
          );
        } else {
          await simpanPribadi();
        }
      } else {
        await simpanPribadi();
      }
      if (mounted) Navigator.pop(context, film);
    } catch (_) {
      if (mounted) {
        setState(() {
          menyimpan = false;
          pesan = 'Gagal menyimpan film. Coba lagi.';
        });
      }
    } finally {
      if (mounted) setState(() => menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) => Obx(bangunForm);

  Widget bangunForm() {
    final teksTanggal = MaterialLocalizations.of(context)
        .formatMediumDate(tanggalTonton.value);

    return PopScope(
      canPop: !menyimpan,
      child: widget.tataLetak(
        Form(
          key: kunciForm,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: pengendaliJudul,
                enabled: !menyimpan,
                decoration: const InputDecoration(labelText: 'Judul'),
                textInputAction: TextInputAction.next,
                validator: (nilai) {
                  if ((nilai?.trim().characters.length ?? 0) < 2) {
                    return 'Judul minimal 2 karakter.';
                  }
                  return null;
                },
              ),
              TextField(
                controller: pengendaliCatatan,
                enabled: !menyimpan,
                decoration: const InputDecoration(labelText: 'Catatan'),
                maxLines: 3,
              ),
              DropdownButtonFormField<FilmGenres>(
                initialValue: genre.value,
                decoration: const InputDecoration(labelText: 'Genre'),
                items: [
                  for (final pilihan in FilmGenres.values)
                    DropdownMenuItem(
                      value: pilihan,
                      child: Text(pilihan.label),
                    ),
                ],
                onChanged: menyimpan
                    ? null
                    : (pilihan) {
                        if (pilihan != null) genre.value = pilihan;
                      },
              ),
              const SizedBox(height: 16),
              Text('Rating: ${rating.value.toStringAsFixed(1)}'),
              Slider(
                value: rating.value,
                max: 10,
                divisions: 20,
                label: rating.value.toStringAsFixed(1),
                onChanged: menyimpan ? null : (nilai) => rating.value = nilai,
              ),
              OutlinedButton.icon(
                onPressed: menyimpan ? null : pilihTanggal,
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text('Tanggal Tonton: $teksTanggal'),
              ),
              if (gagalMuat)
                TextButton(
                  onPressed: () => muatLokasi(widget.film!.id),
                  child: const Text('Gagal memuat lokasi. Coba lagi'),
                )
              else if (lokasi == null)
                const LinearProgressIndicator()
              else ...[
                DropdownButtonFormField<String>(
                  initialValue: jenis,
                  decoration: const InputDecoration(
                    labelText: 'Tempat menonton',
                  ),
                  items: [
                    for (final item in tempatMenonton.entries)
                      DropdownMenuItem(
                        value: item.key,
                        child: Text(item.value),
                      ),
                  ],
                  onChanged: menyimpan
                      ? null
                      : (nilai) => setState(() {
                          if (nilai != jenis) indeksLokasi = null;
                          jenis = nilai!;
                        }),
                ),
                if (jenis != 'none') ...[
                  if (lokasi!.isNotEmpty)
                    DropdownButton<int>(
                      value: indeksLokasi,
                      isExpanded: true,
                      hint: const Text('Gunakan lokasi film (opsional)'),
                      items: [
                        const DropdownMenuItem(child: Text('Tanpa pin')),
                        for (var i = 0; i < lokasi!.length; i++)
                          DropdownMenuItem(
                            value: i,
                            child: Text(lokasi![i].nama),
                          ),
                      ],
                      onChanged: menyimpan
                          ? null
                          : (i) => setState(() => indeksLokasi = i),
                    ),
                  OutlinedButton.icon(
                    onPressed: menyimpan ? null : pilihLokasi,
                    icon: const Icon(Icons.add_location_alt_outlined),
                    label: const Text('Pilih lokasi menonton'),
                  ),
                ],
              ],
              if (pesan != null)
                Text(
                  pesan!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
        [
          TextButton(
            onPressed: menyimpan ? null : () => Navigator.pop(context),
            child: const Text('BATAL'),
          ),
          FilledButton(
            onPressed: menyimpan || lokasi == null ? null : simpan,
            child: Text(widget.film == null ? 'Lanjut' : 'Simpan Pribadi'),
          ),
        ],
      ),
    );
  }
}
