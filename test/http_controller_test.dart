import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:my_movie_list/controllers/http_controller.dart';
import 'package:my_movie_list/pages/rekomendasi_page.dart';

void main() {
  final api = HttpController();
  test('Menolak respons non-2xx dan koneksi terputus', () async {
    for (final status in [302, 400, 503]) {
      await http.runWithClient(
        () => expectLater(api.hapus('7'), throwsA(isA<http.ClientException>())),
        () => MockClient((request) async => http.Response('', status)),
      );
    }
    await http.runWithClient(
      () => expectLater(api.ambilSemua(), throwsA(isA<http.ClientException>())),
      () =>
          MockClient((request) async => throw http.ClientException('offline')),
    );
  });

  testWidgets('Permintaan lambat, gagal, lalu coba lagi dengan daftar kosong', (
    tester,
  ) async {
    final lambat = Completer<http.Response>();
    var count = 0;
    await http.runWithClient(
      () async {
        await tester.pumpWidget(const MaterialApp(home: RekomendasiPage()));
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        lambat.complete(http.Response('[]', 500));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Coba lagi'));
        await tester.pumpAndSettle();
        expect(find.text('Belum ada rekomendasi.'), findsOneWidget);
      },
      () => MockClient(
        (request) async =>
            count++ == 0 ? lambat.future : http.Response('[]', 200),
      ),
    );
  });
}
