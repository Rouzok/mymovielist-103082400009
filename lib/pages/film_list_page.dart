import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../widgets/chip_filter.dart';
import '../widgets/kartu_film.dart';
import 'film_detail_page.dart';
import 'film_edit_page.dart';

class FilmListPage extends StatelessWidget {
  const FilmListPage({super.key});

  Future<void> bukaEdit(
    BuildContext context,
    FilmController c,
    Film film,
  ) async {
    if (Get.isSnackbarOpen) await Get.closeCurrentSnackbar();
    if (!context.mounted) return;
    final filmBaru = await Get.to<Film>(() => FilmEditPage(idFilm: film.id));
    if (!context.mounted || filmBaru == null) return;

    c.updateFilm(filmBaru);
    Get.snackbar(
      'Film diperbarui',
      'Perubahan film berhasil disimpan.',
      backgroundColor: Colors.blue.shade800,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
    );
  }

  Future<void> konfirmasiHapus(
    BuildContext context,
    FilmController c,
    Film film,
  ) async {
    if (Get.isSnackbarOpen) await Get.closeCurrentSnackbar();
    if (!context.mounted) return;

    final disetujui = await Get.dialog<bool>(
      AlertDialog(
        title: Text('Hapus film ${film.judul}?'),
        actions: [
          TextButton(
            onPressed: () => Get.back<bool>(result: false),
            child: const Text('BATAL'),
          ),
          FilledButton(
            onPressed: () => Get.back<bool>(result: true),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (!context.mounted || disetujui != true) return;

    c.hapusFilm(film.id);
    Get.snackbar(
      'Film dihapus',
      '${film.judul} dihapus dari daftar.',
      backgroundColor: Colors.brown.shade700,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();
    return Obx(() => bangunDaftar(context, c));
  }

  Widget bangunDaftar(BuildContext context, FilmController c) {
    final genreAktif = c.filterGenre.value;
    final filmTampil = c.daftarFilm
        .where((film) => genreAktif.isEmpty || film.genre.label == genreAktif)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Daftar Film',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              for (final genre in <FilmGenres?>[null, ...FilmGenres.values])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChipFilter(
                    genre: genre,
                    aktif: genreAktif == (genre?.label ?? ''),
                    onPilih: () => c.gantiFilter(genre?.label ?? ''),
                  ),
                ),
            ],
          ),
        ),
        if (filmTampil.isEmpty)
          const Expanded(child: Center(child: Text('Belum ada film.')))
        else
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 88),
              itemCount: filmTampil.length,
              itemBuilder: (context, indeks) {
                final film = filmTampil[indeks];
                return KartuFilm(
                  film: film,
                  onKetuk: () =>
                      Get.to<void>(() => FilmDetailPage(idFilm: film.id)),
                  onTekanLama: () => bukaEdit(context, c, film),
                  onKetukGanda: () => konfirmasiHapus(context, c, film),
                );
              },
            ),
          ),
      ],
    );
  }
}
