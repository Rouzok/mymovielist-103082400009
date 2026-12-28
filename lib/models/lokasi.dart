typedef Referensi = ({String type, int id});

const tempatMenonton = {
  'none': 'Tanpa Lokasi',
  'rumah': 'Di Rumah',
  'bioskop': 'Bioskop',
  'lainnya': 'Tempat Lain',
};

class Lokasi {
  const Lokasi(this.nama, this.alamat, this.lat, this.lon, {this.osm});
  final String nama, alamat;
  final double lat, lon;
  final Referensi? osm;

  factory Lokasi.dari(Map<String, dynamic> row) => Lokasi(
    row['namaTempat'],
    row['address'],
    row['latitude'],
    row['longitude'],
    osm: row['osmId'] == null
        ? null
        : (type: row['osmType'] as String, id: row['osmId'] as int),
  );

  Map<String, Object?> kolom() => {
    'namaTempat': nama,
    'address': alamat,
    'latitude': lat,
    'longitude': lon,
    'osmType': osm?.type,
    'osmId': osm?.id,
    'jenisTempat': osm == null ? 'lainnya' : 'bioskop',
  };
}
