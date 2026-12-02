import '../models/film.dart';

class FilmController {
  final daftarFilm = <Film>[];

  void tambahFilm(Film film) {
    daftarFilm.add(film);
  }
}
