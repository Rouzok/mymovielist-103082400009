import '../models/film.dart';

double hitungRataRating(List<Film> daftarFilm) {
  if (daftarFilm.isEmpty) return 0.0;

  var totalRating = 0.0;
  for (final film in daftarFilm) {
    totalRating += film.rating;
  }

  final rataRating = totalRating / daftarFilm.length;

  return double.parse(rataRating.toStringAsFixed(2));
}

String genreTerbanyak(List<Film> daftarFilm) {
  if (daftarFilm.isEmpty) return 'Belum ada';

  final jumlahPerGenre = <FilmGenres, int>{};
  for (final film in daftarFilm) {
    jumlahPerGenre.update(
      film.genre,
      (jumlah) => jumlah + 1,
      ifAbsent: () => 1,
    );
  }

  var genrePilihan = jumlahPerGenre.entries.first;
  for (final genre in jumlahPerGenre.entries) {
    if (genre.value > genrePilihan.value) {
      genrePilihan = genre;
    }
  }

  return genrePilihan.key.label;
}

List<Film> filterFavorit(List<Film> daftarFilm, double minRating) {
  final daftarFavorit = daftarFilm
      .where((film) => film.rating >= minRating)
      .toList();

  daftarFavorit.sort((filmA, filmB) => filmB.rating.compareTo(filmA.rating));
  return daftarFavorit;
}
