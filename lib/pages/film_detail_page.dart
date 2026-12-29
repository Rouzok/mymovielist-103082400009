import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../models/lokasi.dart';
import '../models/ulasan.dart';
import '../utils/peta.dart';
import '../widgets/form_ulasan.dart';
import 'film_edit_page.dart';
import 'kamera_page.dart';
import 'peta_page.dart';

class DetailUlasanPublik extends StatefulWidget {
  const DetailUlasanPublik({
    super.key,
    required this.ulasan,
    required this.uid,
    required this.simpan,
  });

  final Ulasan ulasan;
  final Stream<String?> uid;
  final Future<void> Function(Ulasan) simpan;

  @override
  State<DetailUlasanPublik> createState() => _DetailUlasanPublikState();
}

class _DetailUlasanPublikState extends State<DetailUlasanPublik> {
  late Ulasan data = widget.ulasan;
  bool memuatPeta = false;

  Future<void> edit() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    isDismissible: false,
    builder: (_) => FormUlasan(
      data: data,
      simpan: (hasil) async {
        await widget.simpan(hasil);
        if (mounted) setState(() => data = hasil);
      },
    ),
  );

  Future<void> lihatBioskop(Referensi referensi) async {
    setState(() => memuatPeta = true);
    try {
      final lokasi = await Peta.publik(referensi);
      if (mounted) await bukaPeta(context, awal: lokasi, baca: true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bioskop tidak tersedia.')),
        );
      }
    } finally {
      if (mounted) setState(() => memuatPeta = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bioskop = data.jenis == 'bioskop' ? data.publik : null;
    final lokasiPublik = data.lokasiPublik;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Film')),
      body: SafeArea(
        child: _TataLetakDetail(
          judul: data.judul,
          pengulas: data.namaPengulas,
          genre: data.genre,
          rating: data.rating,
          catatan: data.ulasan,
          jenisTempat: data.jenis == 'none' ? null : data.jenis,
          tambahan: [
            if (lokasiPublik != null) ...[
              Text(lokasiPublik.alamat),
              TextButton.icon(
                onPressed: () =>
                    bukaPeta(context, awal: lokasiPublik, baca: true),
                icon: const Icon(Icons.map_outlined),
                label: Text('Lihat ${lokasiPublik.nama} di peta'),
              ),
            ] else if (bioskop != null)
              TextButton.icon(
                onPressed: memuatPeta ? null : () => lihatBioskop(bioskop),
                icon: const Icon(Icons.map_outlined),
                label: const Text('Lihat bioskop di peta'),
              ),
            StreamBuilder<String?>(
              stream: widget.uid,
              builder: (_, sesi) => widget.ulasan.milik(sesi.data)
                  ? OutlinedButton(onPressed: edit, child: const Text('Edit'))
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

class FilmDetailPage extends StatefulWidget {
  const FilmDetailPage({super.key, required this.idFilm});

  final String idFilm;

  @override
  State<FilmDetailPage> createState() => _FilmDetailPageState();
}

class _FilmDetailPageState extends State<FilmDetailPage> {
  final c = Get.find<FilmController>();
  Future<List<Lokasi>>? lokasi;
  Future<Ulasan?>? publik;
  bool sibuk = false;

  Future<Ulasan?> bacaPublik() async {
    final id = await c.helper.idUlasanPublik(widget.idFilm);
    if (id == null) return null;
    return c.ulasan.bacaPublik(id);
  }

  void muatPublik() => setState(() => publik = null);

  void muatLokasi() => setState(() => lokasi = null);

  void pesan(String isi) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isi)));

  Future<void> bagikan(Film film, Ulasan? lama) async {
    setState(() => sibuk = true);
    try {
      final tempat = await (lokasi ??= c.lokasiFilm(film.id));
      if (!mounted) return;
      final berhasil = await bukaBagikanUlasan(
        context,
        film,
        tempat,
        sebelumnya: lama,
      );
      if (!mounted) return;
      muatPublik();
      if (berhasil) pesan('Ulasan dibagikan ke publik.');
    } catch (_) {
      if (mounted) pesan('Gagal memuat lokasi review. Coba lagi.');
    } finally {
      if (mounted) setState(() => sibuk = false);
    }
  }

  Future<void> tarik(Ulasan data) async {
    setState(() => sibuk = true);
    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Tarik ulasan publik?'),
          content: const Text('Ulasan pribadi tetap tersimpan di perangkat.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Tarik Ulasan Publik'),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
      await c.tarikUlasan(data.id!);
      if (!mounted) return;
      muatPublik();
      pesan('Ulasan publik ditarik.');
    } catch (_) {
      if (mounted) pesan('Gagal menarik ulasan publik. Coba lagi.');
    } finally {
      if (mounted) setState(() => sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final idFilm = widget.idFilm;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Film')),
      floatingActionButton: Obx(
        () => c.daftarFilm.any((film) => film.id == idFilm)
            ? FloatingActionButton(
                heroTag: 'poster-film',
                tooltip: 'Ambil foto poster',
                onPressed: () =>
                    Get.to<void>(() => KameraFilmPage(idFilm: idFilm)),
                child: const Icon(Icons.camera_alt_outlined),
              )
            : const SizedBox.shrink(),
      ),
      body: SafeArea(
        child: Obx(() {
          final film = c.daftarFilm.firstWhereOrNull(
            (film) => film.id == idFilm,
          );
          if (film == null) {
            return const Center(child: Text('Film tidak ditemukan.'));
          }
          return bangunDetail(context, film);
        }),
      ),
    );
  }

  Widget bangunDetail(BuildContext context, Film film) => _TataLetakDetail(
    judul: film.judul,
    genre: film.genre,
    rating: film.rating,
    catatan: film.catatan,
    posterPath: film.posterPath,
    tglTonton: film.tglTonton,
    jenisTempat: film.jenisTempat,
    tambahan: aksiFilm(context, film),
  );

  List<Widget> aksiFilm(BuildContext context, Film film) => [
    FutureBuilder<List<Lokasi>>(
      future: lokasi ??= c.lokasiFilm(film.id),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return TextButton(
            onPressed: muatLokasi,
            child: const Text('Gagal memuat lokasi. Coba lagi'),
          );
        }
        if (!snapshot.hasData) {
          return const LinearProgressIndicator();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final titik in snapshot.requireData)
              TextButton.icon(
                onPressed: () =>
                    bukaPeta(context, awal: titik, baca: true),
                icon: const Icon(Icons.place_outlined),
                label: Text(titik.nama),
              ),
          ],
        );
      },
    ),
    OutlinedButton.icon(
      onPressed: sibuk
          ? null
          : () async {
              if (await FilmEditPage.buka(context, film) &&
                  mounted) {
                muatLokasi();
              }
            },
      icon: const Icon(Icons.edit_outlined),
      label: const Text('Edit Film'),
    ),
    FutureBuilder<Ulasan?>(
      future: publik ??= bacaPublik(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LinearProgressIndicator();
        }
        if (snapshot.hasError) {
          return Column(
            children: [
              TextButton(
                onPressed: muatPublik,
                child: const Text(
                  'Status publik belum terverifikasi',
                ),
              ),
              if (film.catatan.isNotEmpty)
                FilledButton.tonal(
                  onPressed: sibuk
                      ? null
                      : () => bagikan(film, null),
                  child: const Text('Tinjau Publikasi'),
                ),
            ],
          );
        }
        final data = snapshot.data;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (film.catatan.isNotEmpty)
              FilledButton.tonalIcon(
                onPressed: sibuk ? null : () => bagikan(film, data),
                icon: const Icon(Icons.share_outlined),
                label: Text(
                  data == null
                      ? film.ulasanPublikId == null
                            ? 'Bagikan ke Publik'
                            : 'Coba Lagi'
                      : 'Perbarui Ulasan Publik',
                ),
              ),
            if (data != null)
              TextButton(
                onPressed: sibuk ? null : () => tarik(data),
                child: const Text('Tarik Ulasan Publik'),
              ),
          ],
        );
      },
    ),
  ];
}

class _TataLetakDetail extends StatelessWidget {
  const _TataLetakDetail({
    required this.judul,
    required this.genre,
    required this.rating,
    required this.catatan,
    required this.tambahan,
    this.posterPath,
    this.pengulas,
    this.tglTonton,
    this.jenisTempat,
  });

  final String judul, catatan;
  final String? posterPath, pengulas, jenisTempat;
  final FilmGenres? genre;
  final double rating;
  final DateTime? tglTonton;
  final List<Widget> tambahan;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;
    final lokasiPoster = posterPath;
    final posterKosong = ColoredBox(
      color: warna.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.movie_outlined,
          size: 56,
          color: warna.onSurfaceVariant,
          semanticLabel: 'Poster belum tersedia',
        ),
      ),
    );
    final ratingBintang = rating.round();
    final tempat = tempatMenonton[jenisTempat];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 240,
            child: lokasiPoster == null || lokasiPoster.trim().isEmpty
                ? posterKosong
                : Image.file(
                    File(lokasiPoster),
                    fit: BoxFit.contain,
                    semanticLabel: 'Poster $judul',
                    errorBuilder: (_, _, _) => posterKosong,
                  ),
          ),
        ),
        const SizedBox(height: 16),
        Text(judul, style: tema.textTheme.headlineMedium),
        if (pengulas case final nama?) Text(nama),
        if (genre case final kategori?)
          Align(
            alignment: Alignment.centerLeft,
            child: Chip(
              label: Text(kategori.label),
              backgroundColor: warna.secondaryContainer,
              labelStyle: TextStyle(color: warna.onSecondaryContainer),
            ),
          ),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var indeks = 0; indeks < 5; indeks++)
                    Icon(switch (ratingBintang - indeks * 2) {
                      >= 2 => Icons.star,
                      1 => Icons.star_half,
                      _ => Icons.star_border,
                    }, color: warna.primary),
                ],
              ),
            ),
            Text('Rating: ${rating.toStringAsFixed(1)}/10'),
          ],
        ),
        if (tglTonton case final tanggal?) ...[
          const SizedBox(height: 8),
          Text(
            'Tanggal Tonton: ${MaterialLocalizations.of(context).formatFullDate(tanggal)}',
          ),
        ],
        const SizedBox(height: 16),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Catatan', style: tema.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                  catatan.trim().isEmpty ? 'Belum ada catatan.' : catatan,
                ),
                if (tempat != null) Text('Tempat menonton: $tempat'),
                ...tambahan,
              ],
            ),
          ),
        ),
      ],
    );
  }
}
