import 'package:flutter_test/flutter_test.dart';
import 'package:my_movie_list/models/film.dart';
import 'package:my_movie_list/utils/statistik.dart';

void main() {
  final daftarFilm = [
    for (final (judul, genre, rating) in [
      ('Langit Senja', FilmGenres.drama, 8.5),
      ('Kota Terakhir', FilmGenres.action, 9.0),
      ('Pulang', FilmGenres.drama, 7.0),
    ])
      Film(
        id: judul,
        judul: judul,
        genre: genre,
        rating: rating,
        tglTonton: DateTime(2026, 1, 1),
        catatan: '',
      ),
  ];

  group('hitungRataRating', () {
    test('mengembalikan 0.0 saat daftar kosong', () {
      expect(hitungRataRating([]), 0.0);
    });

    test('membulatkan rata-rata menjadi dua desimal', () {
      expect(hitungRataRating(daftarFilm), 8.17);
    });
  });

  group('genreTerbanyak', () {
    test('mengembalikan Belum ada saat daftar kosong', () {
      expect(genreTerbanyak([]), 'Belum ada');
    });

    test('mengembalikan nama genre yang paling sering muncul', () {
      expect(genreTerbanyak(daftarFilm), 'Drama');
    });
  });

  group('filterFavorit', () {
    test('menyaring secara inklusif dan mengurutkan rating menurun', () {
      expect(filterFavorit(daftarFilm, 8.5), [daftarFilm[1], daftarFilm[0]]);
    });

    test('mengembalikan daftar kosong saat tidak ada film yang memenuhi', () {
      expect(filterFavorit(daftarFilm, 9.5), isEmpty);
    });
  });
}
