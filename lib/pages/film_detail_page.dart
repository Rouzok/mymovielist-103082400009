import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import 'kamera_page.dart';

class FilmDetailPage extends StatelessWidget {
  const FilmDetailPage({super.key, required this.idFilm});

  final String idFilm;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();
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
              ],
            ),
          ),
        ),
      ],
    );
  }
}
