import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:my_movie_list/pages/profil_page.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/controllers/film_controller.dart';
import 'package:my_movie_list/pages/beranda_page.dart';
import 'package:my_movie_list/utils/film_helper.dart';

class _PenyimpananProfil extends FilmHelper {
  Map<String, String> profil = {};
  bool gagal = true;

  @override
  Future<Map<String, String>> bacaProfil() async => profil;

  @override
  Future<void> simpanProfil(Map<String, String> data) async {
    if (gagal) throw StateError('Penyimpanan tidak tersedia');
    profil = data;
  }
}

void main() {
  testWidgets(
    'Profil memuat hasil simpan, menjaga draf saat gagal, dan membatalkan perubahan',
    (tester) async {
      final helper = _PenyimpananProfil();
      final app = MaterialApp(
        home: Scaffold(body: ProfilPage(helper: helper)),
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      Future<void> klik(String judul) async {
        final tombol = find.text(judul);
        await tester.ensureVisible(tombol);
        await tester.tap(tombol);
        await tester.pumpAndSettle();
      }

      await klik('Edit Profil');
      await tester.enterText(find.byType(TextField).first, 'Awan');
      await tester.enterText(
        find.widgetWithText(TextField, 'Nama Tampilan Publik'),
        'Penonton Awan',
      );
      await tester.pumpAndSettle();
      await klik('Simpan');
      expect(find.text('Gagal menyimpan profil. Coba lagi.'), findsOneWidget);
      expect(find.text('Awan'), findsOneWidget);
      expect(find.text('Penonton Awan'), findsOneWidget);
      expect(helper.profil, isEmpty);
      helper.gagal = false;
      await klik('Simpan');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      expect(find.text('Awan'), findsOneWidget);
      expect(find.text('Penonton Awan'), findsOneWidget);
      await klik('Edit Profil');
      await tester.enterText(find.byType(TextField).first, 'Senja');
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Awan'), findsOneWidget);
      expect(find.text('Senja'), findsNothing);
    },
  );
  testWidgets('Rekomendasi ringkas membuka sembilan kartu per halaman', (
    tester,
  ) async {
    Get.put(FilmController());
    addTearDown(Get.reset);
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final data = List.generate(
      10,
      (i) => {
        'id': '$i',
        'judul': 'Film $i',
        'genre': 'Drama',
        'rating': 8,
        'tahun_rilis': 2025,
        'sinopsis': 'Cerita',
        'alasan': 'Bagus',
      },
    );
    await http.runWithClient(() async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: BerandaPage())),
      );
      await tester.pumpAndSettle();
      expect(find.text('Film 0'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Rekomendasi Film')).dy,
        greaterThan(tester.getTopLeft(find.text('Review Terbaru')).dy),
      );
      await tester.tap(find.text('Lihat Semua'));
      await tester.pumpAndSettle();
      expect(find.byType(Card), findsNWidgets(9));
      expect(find.byTooltip('Tambah rekomendasi'), findsOneWidget);
      await tester.tap(find.byTooltip('Berikutnya'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Film 9'));
      await tester.pumpAndSettle();
      expect(find.text('Cerita'), findsOneWidget);
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Hapus'), findsOneWidget);
    }, () => MockClient((_) async => http.Response(jsonEncode(data), 200)));
  });
}
