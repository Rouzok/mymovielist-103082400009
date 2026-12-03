import 'package:get/get.dart';

import '../models/film.dart';

class FilmController extends GetxController {
  FilmController([Iterable<Film> filmAwal = const []])
    : daftarFilm = filmAwal.toList().obs;

  final RxList<Film> daftarFilm;
  final filterGenre = ''.obs;

  void tambahFilm(Film film) {
    daftarFilm.add(film);
  }

  void updateFilm(Film film) {
    final indeks = daftarFilm.indexWhere((lama) => lama.id == film.id);
    if (indeks >= 0) daftarFilm[indeks] = film;
  }

  void hapusFilm(String id) {
    daftarFilm.removeWhere((film) => film.id == id);
  }

  void setPosterPath(String id, String? path) {
    final film = daftarFilm.firstWhereOrNull((film) => film.id == id);
    if (film == null) return;

    film.posterPath = path;
    daftarFilm.refresh();
  }

  void gantiFilter(String genre) {
    filterGenre.value = genre;
  }
}
