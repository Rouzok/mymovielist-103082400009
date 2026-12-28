class Rekomendasi {
  final String? id;
  final String judul;
  final String genre;
  final double rating;
  final String sinopsis;
  final int tahunRilis;
  final String alasan;

  const Rekomendasi({
    this.id,
    required this.judul,
    required this.genre,
    required this.rating,
    required this.sinopsis,
    required this.tahunRilis,
    required this.alasan,
  });

  factory Rekomendasi.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('ID rekomendasi tidak valid.');
    }
    return Rekomendasi(
      id: id,
      judul: json['judul'] as String,
      genre: json['genre'] as String,
      rating: (json['rating'] as num).toDouble(),
      sinopsis: json['sinopsis'] as String,
      tahunRilis: (json['tahun_rilis'] as num).toInt(),
      alasan: json['alasan'] as String,
    );
  }

  Map<String, Object> toJson() => {
    'judul': judul,
    'genre': genre,
    'rating': rating,
    'sinopsis': sinopsis,
    'tahun_rilis': tahunRilis,
    'alasan': alasan,
  };
}
