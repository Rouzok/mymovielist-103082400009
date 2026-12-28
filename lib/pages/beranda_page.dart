import 'lokasi_page.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../utils/statistik.dart';
import 'rekomendasi_page.dart';

class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key});

  // final VoidCallback? bukaReview;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();
    return Obx(() => bangunBeranda(context, c.daftarFilm));
  }

  Widget bangunBeranda(BuildContext context, List<Film> daftarFilm) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;
    final daftarTerurut = [...daftarFilm]
      ..sort((filmA, filmB) => filmB.tglTonton.compareTo(filmA.tglTonton));
    final filmTerbaru = daftarTerurut.take(3).toList();
    final statistik = [
      (label: 'Total Review', nilai: daftarFilm.length.toString()),
      (
        label: 'Rata Rating',
        nilai: hitungRataRating(daftarFilm).toStringAsFixed(2),
      ),
      (label: 'Genre Top', nilai: genreTerbanyak(daftarFilm)),
    ];

    return ListView(
      children: [
        Stack(
          children: [
            Positioned.fill(
              bottom: 36,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [warna.primary, warna.tertiary],
                  ),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(24),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 32, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'MyMovieList',
                    style: tema.textTheme.headlineMedium?.copyWith(
                      color: warna.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final metrik in statistik)
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    metrik.nilai,
                                    textAlign: TextAlign.center,
                                    style: tema.textTheme.titleMedium,
                                  ),
                                  Text(
                                    metrik.label,
                                    textAlign: TextAlign.center,
                                    style: tema.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: OutlinedButton.icon(
            onPressed: () => Get.to<void>(() => const LokasiPage()),
            icon: const Icon(Icons.place_outlined),
            label: const Text('Lokasi Menonton'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text('Review Terbaru', style: tema.textTheme.titleLarge),
        ),
        if (filmTerbaru.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Belum ada film.'),
          )
        else
          SizedBox(
            height: 128,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filmTerbaru.length,
              separatorBuilder: (context, indeks) => const SizedBox(width: 8),
              itemBuilder: (context, indeks) {
                final film = filmTerbaru[indeks];
                return SizedBox(
                  width: 176,
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      leading: const Icon(Icons.movie_outlined),
                      title: Text(
                        film.judul,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(film.genre.label),
                    ),
                  ),
                );
              },
            ),
          ),
        const RekomendasiPage.ringkas(),
      ],
    );
  }
}
