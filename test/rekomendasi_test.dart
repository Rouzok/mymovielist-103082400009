import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_movie_list/models/rekomendasi.dart';
import 'package:my_movie_list/widgets/form_rekomendasi.dart';

void main() {
  final data = Rekomendasi.fromJson({
    'id': '7',
    'judul': 'Langit',
    'genre': 'Drama',
    'rating': 8,
    'tahun_rilis': 2025,
    'sinopsis': 'Kisah persahabatan',
    'alasan': 'Mengharukan',
  });

  testWidgets('Validasi rating dan pertahankan isian saat gagal', (
    tester,
  ) async {
    Rekomendasi? dikirim;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FormRekomendasi(
            data: data,
            simpan: (item) async {
              dikirim = item;
              throw Exception();
            },
          ),
        ),
      ),
    );
    final rating = find.widgetWithText(TextFormField, 'Rating');
    await tester.enterText(rating, '47');
    await tester.tap(find.text('SIMPAN'));
    await tester.pumpAndSettle();
    expect(find.text('Rating harus 0–10'), findsOneWidget);
    expect(dikirim, isNull);
    await tester.enterText(rating, '8,5');
    await tester.tap(find.text('SIMPAN'));
    await tester.pumpAndSettle();
    expect(dikirim!.id, '7');
    expect(dikirim!.toJson()['rating'], 8.5);
    expect(dikirim!.toJson()['tahun_rilis'], 2025);
    expect(find.textContaining('Gagal menyimpan'), findsOneWidget);
    expect(find.text('Langit'), findsOneWidget);
  });
}
