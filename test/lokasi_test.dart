import 'package:flutter_test/flutter_test.dart';
import 'package:my_movie_list/models/lokasi.dart';
import 'package:my_movie_list/models/ulasan.dart';

void main() {
  test('Alamat publik hanya dikirim setelah dipilih untuk dibagikan', () {
    const titik = Lokasi('Bioskop Contoh', 'Jalan Contoh', -6, 107);
    Ulasan buat(Lokasi? publik) => Ulasan(
      jenis: 'bioskop',
      judul: 'Senja',
      namaPengulas: 'Awan',
      rating: 8,
      ulasan: 'Bagus',
      lokasi: titik,
      lokasiPublik: publik,
    );
    expect(buat(null).toMap(), isNot(contains('lokasiPublik')));
    final dibaca = Ulasan.fromMap('1', buat(titik).toMap());
    expect(dibaca.lokasiPublik?.alamat, titik.alamat);
    expect(dibaca.lokasiPublik?.lat, titik.lat);
    expect(dibaca.lokasiPublik?.lon, titik.lon);
  });
  const pin = Lokasi(
    'Contoh',
    'Alamat pribadi',
    -6.9,
    107.6,
    osm: (type: 'node', id: 42),
  );
  test('Lokasi SQLite mempertahankan titik dan referensi', () {
    final saved = Lokasi.dari(pin.kolom());
    expect(
      [saved.lat, saved.lon, saved.alamat, saved.osm],
      [-6.9, 107.6, 'Alamat pribadi', pin.osm],
    );
  });
  test('Hanya referensi bioskop publik dikirim ke Firestore', () {
    for (final jenis in ['none', 'rumah', 'lainnya', 'bioskop']) {
      for (final share in [false, true]) {
        final data = Ulasan(
          judul: 'Film',
          namaPengulas: 'Awan',
          rating: 8,
          ulasan: 'Bagus',
          jenis: jenis,
          lokasi: pin,
          publik: share ? pin.osm : null,
        ).toMap();
        expect(
          data.keys,
          unorderedEquals([
            'judul',
            'namaPengulas',
            'rating',
            'ulasan',
            if (jenis != 'none') 'jenisTempat',
            if (share && jenis == 'bioskop') 'bioskopPublik',
          ]),
        );
        expect(
          data['bioskopPublik'],
          share && jenis == 'bioskop' ? {'type': 'node', 'id': 42} : null,
        );
        expect(Ulasan.fromMap('1', {...data, 'ownerId': 'user'}).jenis, jenis);
      }
    }
  });
}
