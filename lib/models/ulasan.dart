import 'film.dart';
import 'lokasi.dart';

class Ulasan {
  const Ulasan({
    this.id,
    this.ownerId,
    this.jenis = 'none',
    this.publik,
    this.lokasi,
    this.lokasiPublik,
    this.genre,
    required this.judul,
    required this.namaPengulas,
    required this.rating,
    required this.ulasan,
  });

  final String jenis;
  final Referensi? publik;
  final Lokasi? lokasi;
  final Lokasi? lokasiPublik;
  final FilmGenres? genre;
  final String? id;
  final String? ownerId;
  final String judul;
  final String namaPengulas;
  final double rating;
  final String ulasan;

  bool milik(String? uid) => uid != null && uid.isNotEmpty && ownerId == uid;

  factory Ulasan.fromMap(String id, Map<String, dynamic> data) => Ulasan(
    id: id,
    lokasiPublik: switch (data['lokasiPublik']) {
      {
        'nama': final String nama,
        'address': final String alamat,
        'latitude': final num lat,
        'longitude': final num lon,
      } => Lokasi(nama, alamat, lat.toDouble(), lon.toDouble()),
      _ => null,
    },
    jenis: data['jenisTempat'] ?? 'none',
    genre: FilmGenres.values
        .where((genre) => genre.name == data['genre'])
        .firstOrNull,
    publik: data['bioskopPublik'] == null
        ? null
        : (
            type: data['bioskopPublik']['type'] as String,
            id: data['bioskopPublik']['id'] as int,
          ),
    ownerId: switch (data['ownerId']) {
      final String pemilik => pemilik,
      _ => null,
    },
    judul: data['judul'] as String,
    namaPengulas: data['namaPengulas'] as String,
    rating: (data['rating'] as num).toDouble(),
    ulasan: data['ulasan'] as String,
  );

  Map<String, Object> toMap() => {
    if (jenis != 'none')
      if (lokasiPublik case final titik?)
      'lokasiPublik': {
        'nama': titik.nama,
        'address': titik.alamat,
        'latitude': titik.lat,
        'longitude': titik.lon,
      },
    if (genre != null) 'genre': genre!.name,
    if (jenis != 'none') 'jenisTempat': jenis,
    if (jenis == 'bioskop' && publik != null)
      'bioskopPublik': {'type': publik!.type, 'id': publik!.id},
    'judul': judul,
    'namaPengulas': namaPengulas,
    'rating': rating,
    'ulasan': ulasan,
  };
}
