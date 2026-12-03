import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/film.dart';
import '../widgets/chip_filter.dart';
import '../widgets/kartu_film.dart';
import 'film_detail_page.dart';
import 'film_edit_page.dart';

class FilmListPage extends StatefulWidget {
  const FilmListPage({
    super.key,
    required this.daftarFilm,
    required this.onPerbaruiFilm,
    required this.onHapusFilm,
  });

  final List<Film> daftarFilm;
  final ValueChanged<Film> onPerbaruiFilm;
  final ValueChanged<String> onHapusFilm;

  @override
  State<FilmListPage> createState() => _FilmListPageState();
}

class _FilmListPageState extends State<FilmListPage> {
  FilmGenres? genreAktif;

  Future<void> bukaEdit(Film film) async {
    final filmBaru = await Get.to<Film>(() => FilmEditPage(film: film));
    if (!mounted || filmBaru == null) return;

    widget.onPerbaruiFilm(filmBaru);
  }

  Future<void> konfirmasiHapus(Film film) async {
    final disetujui = await showDialog<bool>(
      context: context,
      builder: (konteksDialog) => AlertDialog(
        title: Text('Hapus film ${film.judul}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(konteksDialog).pop(false),
            child: const Text('BATAL'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(konteksDialog).pop(true),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (!mounted || disetujui != true) return;

    widget.onHapusFilm(film.id);
    Get.snackbar(
      'Film dihapus',
      '${film.judul} dihapus dari daftar.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  Widget build(BuildContext context) {
    final filmTampil = widget.daftarFilm
        .where((film) => genreAktif == null || film.genre == genreAktif)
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
                    aktif: genreAktif == genre,
                    onPilih: () => setState(() => genreAktif = genre),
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
                  onKetuk: () => Get.to<void>(() => FilmDetailPage(film: film)),
                  onTekanLama: () => bukaEdit(film),
                  onKetukGanda: () => konfirmasiHapus(film),
                );
              },
            ),
          ),
      ],
    );
  }
}
