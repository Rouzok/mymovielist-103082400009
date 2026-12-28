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
  final String? ulasanPublikId;
  final String? jenisTempat;
  final int? indeksLokasi;

  Film({
    required this.id,
    required this.judul,
    required this.genre,
    required this.rating,
    required this.tglTonton,
    required this.catatan,
    this.posterPath,
    this.ulasanPublikId,
    this.jenisTempat,
    this.indeksLokasi,
  });

  Map<String, Object?> toMap() => {
    'id': id,
    'judul': judul,
    'genre': genre.name,
    'rating': rating,
    'tglTonton': tglTonton.toIso8601String(),
    'catatan': catatan,
    'posterPath': posterPath,
    'jenisTempat': jenisTempat,
    'indeksLokasi': indeksLokasi,
  };

  factory Film.fromMap(Map<String, Object?> row) => Film(
    id: row['id'] as String,
    judul: row['judul'] as String,
    genre: FilmGenres.values.byName(row['genre'] as String),
    rating: (row['rating'] as num).toDouble(),
    tglTonton: DateTime.parse(row['tglTonton'] as String),
    catatan: row['catatan'] as String,
    posterPath: row['posterPath'] as String?,
    ulasanPublikId: row['ulasanPublikId'] as String?,
    jenisTempat: row['jenisTempat'] as String?,
    indeksLokasi: row['indeksLokasi'] as int?,
  );
}
