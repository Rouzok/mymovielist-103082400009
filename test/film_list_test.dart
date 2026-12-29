import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/controllers/film_controller.dart';
import 'package:my_movie_list/controllers/ulasan_controller.dart';
import 'package:my_movie_list/models/film.dart';
import 'package:my_movie_list/models/lokasi.dart';
import 'package:my_movie_list/models/ulasan.dart';
import 'package:my_movie_list/pages/film_edit_page.dart';
import 'package:my_movie_list/pages/film_list_page.dart';
import 'package:my_movie_list/pages/lokasi_page.dart';
import 'package:my_movie_list/utils/film_helper.dart';

class _FilmControllerUji extends FilmController {
  _FilmControllerUji([UlasanController? publik]) : super([], publik);

  Film? hasil;
  List<Lokasi>? lokasiTersimpan;
  bool gagalSimpan = true;
  int simpanLokal = 0;

  @override
  FilmHelper get helper => const _ProfilUji();

  @override
  Future<bool> muatFilm([Future<int> Function()? perubahan]) async => true;

  @override
  Future<List<Lokasi>> lokasiFilm(String id) async => [
    const Lokasi('Bioskop Lama', 'Alamat Lama', 1, 2),
  ];

  @override
  Future<void> simpanFilm(
    Film film,
    List<Lokasi> lokasi, {
    required bool baru,
  }) async {
    if (gagalSimpan) throw StateError('Penyimpanan tidak tersedia');
    simpanLokal++;
    hasil = film;
    lokasiTersimpan = List.of(lokasi);
  }
}

class _ProfilUji extends FilmHelper {
  const _ProfilUji();

  @override
  Future<Map<String, String>> bacaProfil() async => {};
}

class _PublikUji extends UlasanController {
  final percobaan = <String>[];
  Ulasan? hasil;

  @override
  Future<void> bagikanFilm(String filmId, Ulasan data) async {
    percobaan.add(filmId);
    if (percobaan.length == 1) throw StateError('Luring');
    hasil = data;
  }
}

void main() {
  testWidgets(
    'Konfirmasi publik menyimpan lokal satu kali meski publikasi diulang',
    (tester) async {
      final publik = _PublikUji();
      final controller = _FilmControllerUji(publik)..gagalSimpan = false;
      Get.put<FilmController>(controller);
      addTearDown(Get.reset);
      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => FilmEditPage.buka(context),
                child: const Text('Buka form'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Buka form'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Judul'),
        'Langit',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Catatan'),
        'Catatan fiktif',
      );
      Future<void> tap(String label) async {
        final tombol = find.text(label);
        await tester.ensureVisible(tombol);
        await tester.tap(tombol);
        await tester.pumpAndSettle();
      }

      await tap('Lanjut');
      await tap('Kembali');
      expect(find.text('Catatan fiktif'), findsOneWidget);
      await tap('Lanjut');
      await tap('Bagikan ke Publik');
      expect(controller.simpanLokal, 0);
      expect(publik.percobaan, isEmpty);
      await tap('Kembali');
      expect(find.text('Catatan fiktif'), findsOneWidget);
      await tap('Lanjut');
      await tap('Bagikan ke Publik');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama samaran'),
        'Awan',
      );
      await tap('Konfirmasi Publikasi');
      expect(controller.simpanLokal, 1);
      expect(controller.hasil?.catatan, 'Catatan fiktif');
      expect(
        find.text('Review tersimpan di perangkat. Publikasi gagal.'),
        findsOneWidget,
      );
      await tap('Coba Lagi');
      expect(controller.simpanLokal, 1);
      expect(publik.percobaan, [controller.hasil!.id, controller.hasil!.id]);
      expect(publik.hasil?.namaPengulas, 'Awan');
      expect(find.text('Tambah Review'), findsNothing);
    },
  );

  test('Data film tetap lengkap dengan atau tanpa poster', () {
    for (final poster in [null, 'poster.jpg']) {
      final film = Film(
        id: '007',
        judul: 'Langit',
        genre: FilmGenres.sciFi,
        rating: 8.5,
        tglTonton: DateTime(2026, 12, 24),
        catatan: 'Menarik',
        posterPath: poster,
      );
      final hasil = Film.fromMap(film.toMap());
      expect(hasil.id, '007');
      expect(hasil.judul, 'Langit');
      expect(hasil.genre, FilmGenres.sciFi);
      expect(hasil.rating, 8.5);
      expect(hasil.tglTonton, DateTime(2026, 12, 24));
      expect(hasil.catatan, 'Menarik');
      expect(hasil.posterPath, poster);
    }
  });

  testWidgets('Edit membuka data lama dan batal hapus mempertahankan film', (
    tester,
  ) async {
    final film = Film(
      id: '1',
      judul: 'Bulan',
      genre: FilmGenres.drama,
      rating: 8,
      tglTonton: DateTime(2026),
      catatan: 'Menarik',
    );
    Get.put(FilmController([film]));
    addTearDown(Get.reset);
    await tester.pumpWidget(
      const GetMaterialApp(home: Scaffold(body: FilmListPage())),
    );
    await tester.tap(find.byTooltip('Kelola review'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Bulan'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Menarik'), findsOneWidget);
    await tester.tap(find.text('BATAL'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Kelola review'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus review Bulan?'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Bulan'), findsOneWidget);
  });

  testWidgets(
    'Daftar lokasi dapat mencoba lagi saat penyimpanan tidak tersedia',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: LokasiPage()));
      await tester.pumpAndSettle();
      final cobaLagi = find.text('Gagal memuat lokasi. Coba lagi');
      expect(cobaLagi, findsOneWidget);
      await tester.tap(cobaLagi);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(cobaLagi, findsOneWidget);
    },
  );

  for (final edit in [false, true]) {
    testWidgets(
      '${edit ? 'Edit' : 'Tambah'} film menjaga isian saat memilih lokasi',
      (tester) async {
        final controller = _FilmControllerUji();
        Get.put<FilmController>(controller);
        addTearDown(Get.reset);
        final lama = Film(
          id: '1',
          judul: 'Bulan',
          genre: FilmGenres.drama,
          rating: 8,
          tglTonton: DateTime(2026),
          catatan: 'Catatan lama',
        );
        await tester.pumpWidget(
          GetMaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () =>
                      FilmEditPage.buka(context, edit ? lama : null),
                  child: const Text('Buka form'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Buka form'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Judul'),
          'Senja',
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'Catatan'),
          'Ulasan pribadi',
        );
        final tempat = find.text('Tanpa Lokasi');
        await tester.ensureVisible(tempat);
        await tester.tap(tempat);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Bioskop').last);
        await tester.pumpAndSettle();
        final tombolLokasi = find.text('Pilih lokasi menonton');
        await tester.ensureVisible(tombolLokasi);
        await tester.tap(tombolLokasi);
        await tester.pumpAndSettle();
        expect(find.byType(LokasiPage), findsOneWidget);
        expect(find.byType(DropdownButtonFormField<String>), findsNothing);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Senja'), findsOneWidget);
        expect(find.text('Ulasan pribadi'), findsOneWidget);

        await tester.tap(tombolLokasi);
        await tester.pumpAndSettle();
        const bioskop = Lokasi('Bioskop Baru', 'Alamat Baru', 3, 4);
        final navigator = tester.state<NavigatorState>(find.byType(Navigator));
        navigator.pop(bioskop);
        await tester.pumpAndSettle();
        await tester.ensureVisible(tombolLokasi);
        await tester.tap(tombolLokasi);
        await tester.pumpAndSettle();
        navigator.pop(bioskop);
        await tester.pumpAndSettle();
        expect(find.text('Bioskop Baru'), findsOneWidget);
        expect(find.text('Senja'), findsOneWidget);
        expect(find.text('Ulasan pribadi'), findsOneWidget);
        final simpan = find.text(edit ? 'Simpan Pribadi' : 'Lanjut');
        await tester.ensureVisible(simpan);
        await tester.tap(simpan);
        await tester.pumpAndSettle();
        if (!edit) {
          await tester.tap(find.text('Simpan Pribadi'));
          await tester.pumpAndSettle();
        }
        expect(find.text('Gagal menyimpan film. Coba lagi.'), findsOneWidget);
        expect(find.text('Ulasan pribadi'), findsOneWidget);
        controller.gagalSimpan = false;
        await tester.ensureVisible(simpan);
        await tester.tap(simpan);
        await tester.pumpAndSettle();
        if (!edit) {
          await tester.tap(find.text('Simpan Pribadi'));
          await tester.pumpAndSettle();
        }
        expect(controller.hasil?.judul, 'Senja');
        expect(controller.hasil?.catatan, 'Ulasan pribadi');
        expect(controller.hasil?.jenisTempat, 'bioskop');
        expect(controller.hasil?.indeksLokasi, 0);
        expect(controller.lokasiTersimpan, [bioskop]);
      },
    );
  }
}
