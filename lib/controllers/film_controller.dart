import '../models/film.dart';

class FilmController {
  FilmController([Iterable<Film> filmAwal = const []])
    : daftarFilm = List.of(filmAwal);

  final List<Film> daftarFilm;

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
}
