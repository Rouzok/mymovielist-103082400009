import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/rekomendasi.dart';

class HttpController {
  final endpoint = Uri.parse(
    'https://6b2d53ef8ba0cd654a3fa1df.mockapi.io/mobile-uas/recomendations',
  );

  Future<http.Response> _kirim(
    String method,
    Uri uri, [
    Rekomendasi? data,
  ]) async {
    final request = http.Request(method, uri)..followRedirects = false;
    if (data != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(data.toJson());
    }
    final response = await request
        .send()
        .then(http.Response.fromStream)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException('HTTP ${response.statusCode}', uri);
    }
    return response;
  }

  Future<List<Rekomendasi>> ambilSemua() async {
    final response = await _kirim('GET', endpoint);
    final rows = jsonDecode(utf8.decode(response.bodyBytes)) as List;
    return rows.map((row) => Rekomendasi.fromJson(row)).toList();
  }

  Future<void> tambah(Rekomendasi data) async {
    await _kirim('POST', endpoint, data);
  }

  Future<void> ubah(Rekomendasi data) async {
    await _kirim('PUT', _item(data.id!), data);
  }

  Future<void> hapus(String id) async {
    await _kirim('DELETE', _item(id));
  }

  Uri _item(String id) =>
      endpoint.replace(pathSegments: [...endpoint.pathSegments, id]);
}
