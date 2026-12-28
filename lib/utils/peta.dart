import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/lokasi.dart';

extension Koordinat on Lokasi {
  LatLng get titik => LatLng(lat, lon);
}

class Peta {
  static final cache = <Uri, dynamic>{};
  static DateTime berikut = DateTime.now();
  static Future<dynamic> ambil(Uri uri) async {
    if (cache.containsKey(uri)) return cache[uri];
    if (uri.host.contains('nominatim')) {
      final now = DateTime.now();
      final mulai = berikut.isAfter(now) ? berikut : now;
      berikut = mulai.add(const Duration(milliseconds: 1100));
      await Future.delayed(mulai.difference(now));
    }
    final r = await http
        .get(
          uri,
          headers: {
            'User-Agent': 'MyMovieList/1.0 (com.example.my_movie_list)',
          },
        )
        .timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) throw const FormatException();
    final data = jsonDecode(utf8.decode(r.bodyBytes));
    if (cache.length >= 100) cache.remove(cache.keys.first);
    return cache[uri] = data;
  }

  static Future<dynamic> nama(String path, Map<String, String> params) => ambil(
    Uri.https('nominatim.openstreetmap.org', path, {
      'format': 'jsonv2',
      ...params,
    }),
  );
  static Future<String> alamat(LatLng p) async =>
      (await nama('/reverse', {
            'lat': '${p.latitude}',
            'lon': '${p.longitude}',
          }))['display_name']
          as String;
  static Future<List<Lokasi>> cari(String q) async {
    final rows = await nama('/search', {'q': q, 'limit': '8'}) as List;
    return rows
        .map(
          (r) => Lokasi(
            r['name'],
            r['display_name'],
            double.parse(r['lat']),
            double.parse(r['lon']),
            osm: r['category'] == 'amenity' && r['type'] == 'cinema'
                ? (type: r['osm_type'] as String, id: r['osm_id'] as int)
                : null,
          ),
        )
        .toList();
  }

  static Future<List<Lokasi>> bioskop(String filter) async {
    final data = await ambil(
      Uri.https('overpass-api.de', '/api/interpreter', {
        'data':
            '[out:json][timeout:12];$filter["amenity"="cinema"];out center;',
      }),
    );
    return [
      for (final r in data['elements'])
        if (r['tags']['amenity'] == 'cinema')
          Lokasi(
            r['tags']['name'] ?? 'Bioskop',
            '',
            (r['center'] ?? r)['lat'].toDouble(),
            (r['center'] ?? r)['lon'].toDouble(),
            osm: (type: r['type'] as String, id: r['id'] as int),
          ),
    ];
  }

  static Future<Lokasi> publik(Referensi ref) async {
    if (!{'node', 'way', 'relation'}.contains(ref.type) || ref.id <= 0) {
      throw const FormatException();
    }
    final l = (await bioskop('${ref.type}(${ref.id})')).single;
    return Lokasi(l.nama, await alamat(l.titik), l.lat, l.lon, osm: l.osm);
  }

  static Future<List<Lokasi>> dekat() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw 'Aktifkan GPS atau gunakan pencarian.';
    }
    var izin = await Geolocator.checkPermission();
    if (izin == LocationPermission.denied) {
      izin = await Geolocator.requestPermission();
    }
    if (![
      LocationPermission.always,
      LocationPermission.whileInUse,
    ].contains(izin)) {
      throw 'Izin lokasi ditolak. Cari atau ketuk peta.';
    }
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        timeLimit: Duration(seconds: 15),
      ),
    );
    final hasil = await bioskop(
      'nwr(around:5000,${p.latitude},${p.longitude})',
    );
    double jarak(Lokasi l) =>
        Geolocator.distanceBetween(p.latitude, p.longitude, l.lat, l.lon);
    return hasil..sort((a, b) => jarak(a).compareTo(jarak(b)));
  }
}
