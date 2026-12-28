import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../models/lokasi.dart';
import '../models/ulasan.dart';
import '../widgets/form_ulasan.dart';
import 'film_edit_page.dart';
import 'kamera_page.dart';
import 'peta_page.dart';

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

  Widget bangunDetail(BuildContext context, Film film) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;
    final lokasiPoster = film.posterPath;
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
    final ratingBintang = film.rating.round();
    final tanggal = MaterialLocalizations.of(context)
        .formatFullDate(film.tglTonton);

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
                    semanticLabel: 'Poster ${film.judul}',
                    errorBuilder: (_, _, _) => posterKosong,
                  ),
          ),
        ),
        const SizedBox(height: 16),
        Text(film.judul, style: tema.textTheme.headlineMedium),
        Align(
          alignment: Alignment.centerLeft,
          child: Chip(
            label: Text(film.genre.label),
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
            Text('Rating: ${film.rating.toStringAsFixed(1)}/10'),
          ],
        ),
        const SizedBox(height: 8),
        Text('Tanggal Tonton: $tanggal'),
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
                  film.catatan.trim().isEmpty
                      ? 'Belum ada catatan.'
                      : film.catatan,
                ),
                if (film.jenisTempat case final jenis?)
                  Text('Tempat menonton: ${tempatMenonton[jenis]}'),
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
              ],
            ),
          ),
        ),
      ],
    );
  }
}
