enum FilmGenres {
  action('Action'),
  drama('Drama'),
  comedy('Comedy'),
  horror('Horror'),
  sciFi('Sci-Fi');

  final String label;
  const FilmGenres(this.label);
}

class Film {
  String id;
  String judul;
  FilmGenres genre;
  double rating;
  DateTime tglTonton;
  String catatan;
  String? posterPath;

  Film({
    required this.id,
    required this.judul,
    required this.genre,
    required this.rating,
    required this.tglTonton,
    required this.catatan,
    this.posterPath,
  });
}
