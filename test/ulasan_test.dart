import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/controllers/film_controller.dart';
import 'package:my_movie_list/controllers/ulasan_controller.dart';
import 'package:my_movie_list/models/film.dart';
import 'package:my_movie_list/models/lokasi.dart';
import 'package:my_movie_list/pages/film_list_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_movie_list/models/ulasan.dart';
import 'package:my_movie_list/utils/film_helper.dart';
import 'package:my_movie_list/widgets/form_ulasan.dart';

class _ProfilUji extends FilmHelper {
  const _ProfilUji(this.profil);

  final Map<String, String>? profil;

  @override
  Future<Map<String, String>> bacaProfil() async =>
      profil ?? (throw StateError('Profil tidak tersedia'));
}

class _PublikUji extends UlasanController {
  _PublikUji({this.luring = false});

  final bool luring;

  @override
  Stream<String?> pantauUid() => Stream.value('saya');

  @override
  Stream<FeedUlasan> pantau() async* {
    if (luring) throw StateError('Luring');
    yield (
      terverifikasi: true,
      ulasan: const [
        Ulasan(
          id: 'publik',
          ownerId: 'saya',
          genre: FilmGenres.drama,
          judul: 'Langit',
          namaPengulas: 'Awan',
          rating: 8,
          ulasan: 'Teks publik',
        ),
        Ulasan(
          id: 'lama',
          ownerId: 'orang lain',
          judul: 'Bulan',
          namaPengulas: 'Pembaca',
          rating: 8,
          ulasan: 'Ulasan lama',
        ),
      ],
    );
  }
}

class _FilmUji extends FilmController {
  _FilmUji(UlasanController publik) : super([], publik);

  String? ditarik, dihapus;

  @override
  Future<void> tarikUlasan(String id) async => ditarik = id;

  @override
  Future<bool> hapusFilm(String id) async {
    dihapus = id;
    daftarFilm.removeWhere((film) => film.id == id);
    return true;
  }
}

void main() {
  testWidgets(
    'Feed menggabungkan salinan dan memfilter judul, pengulas, dan genre',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 700));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final controller = _FilmUji(_PublikUji());
      controller.daftarFilm.addAll([
        Film(
          id: 'lokal',
          ulasanPublikId: 'publik',
          judul: 'Langit',
          genre: FilmGenres.drama,
          rating: 8,
          tglTonton: DateTime(2026),
          catatan: 'Teks lokal terbaru',
        ),
        Film(
          id: 'pribadi',
          judul: 'Matahari',
          genre: FilmGenres.action,
          rating: 8,
          tglTonton: DateTime(2026),
          catatan: 'Catatan pribadi',
        ),
      ]);
      Get.put<FilmController>(controller);
      addTearDown(Get.reset);
      await tester.pumpWidget(
        const GetMaterialApp(home: Scaffold(body: FilmListPage())),
      );
      await tester.pumpAndSettle();
      expect(find.text('Langit'), findsOneWidget);
      expect(find.text('Teks publik'), findsOneWidget);
      expect(find.text('Teks lokal terbaru'), findsNothing);
      expect(find.byTooltip('Kelola review'), findsNWidgets(2));
      expect(find.text('Ulasan Anda'), findsNWidgets(2));
      expect(find.text('Publik'), findsNothing);
      expect(find.text('Pribadi'), findsNothing);
      expect(
        tester
            .widgetList<Card>(find.byType(Card))
            .map((card) => card.color)
            .toSet(),
        hasLength(1),
      );
      await tester.tap(find.text('Milik Saya'));
      await tester.pumpAndSettle();
      expect(find.text('Langit'), findsOneWidget);
      expect(find.text('Teks lokal terbaru'), findsOneWidget);
      expect(find.text('Bulan'), findsNothing);
      expect(find.byTooltip('Salinan publik tersedia'), findsOneWidget);
      await tester.tap(find.text('Semua'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Cari review'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'pembaca');
      await tester.pumpAndSettle();
      expect(find.text('Bulan'), findsOneWidget);
      expect(find.text('Langit'), findsNothing);
      expect(find.byTooltip('Kelola review'), findsNothing);
      expect(find.text('Ulasan Anda'), findsNothing);
      await tester.tap(find.text('Bulan'));
      await tester.pumpAndSettle();
      expect(find.text('Detail Film'), findsOneWidget);
      expect(find.bySemanticsLabel('Poster belum tersedia'), findsOneWidget);
      expect(find.text('Catatan'), findsOneWidget);
      expect(find.text('Ulasan lama'), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Edit Film'), findsNothing);
      expect(find.text('Perbarui Ulasan Publik'), findsNothing);
      expect(find.text('Tarik Ulasan Publik'), findsNothing);
      expect(find.byTooltip('Ambil foto poster'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Tutup pencarian'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Filter genre'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(CheckedPopupMenuItem<String>, 'Drama'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Langit'), findsOneWidget);
      expect(find.text('Matahari'), findsNothing);
      expect(find.text('Bulan'), findsNothing);
      await tester.tap(find.byTooltip('Filter genre'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(CheckedPopupMenuItem<String>, 'Semua'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Bulan'), findsOneWidget);
      await tester.tap(find.byTooltip('Kelola review').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tarik dari Publik'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tarik dari Publik'));
      await tester.pumpAndSettle();
      expect(controller.ditarik, 'publik');
      expect(controller.daftarFilm.any((film) => film.id == 'lokal'), isTrue);
      await tester.tap(find.byTooltip('Kelola review').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      expect(
        find.text('Salinan publik yang tertaut juga akan ditarik.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      expect(controller.dihapus, 'lokal');
    },
  );

  testWidgets('Feed luring menjaga review lokal dan menandai status tautan', (
    tester,
  ) async {
    final controller = _FilmUji(_PublikUji(luring: true));
    controller.daftarFilm.add(
      Film(
        id: 'lokal',
        ulasanPublikId: 'publik',
        judul: 'Langit',
        genre: FilmGenres.drama,
        rating: 8,
        tglTonton: DateTime(2026),
        catatan: 'Teks lokal',
      ),
    );
    Get.put<FilmController>(controller);
    addTearDown(Get.reset);
    await tester.pumpWidget(
      const GetMaterialApp(home: Scaffold(body: FilmListPage())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Feed publik tidak tersedia. Coba Lagi'), findsOneWidget);
    expect(find.text('Status publik belum terverifikasi'), findsOneWidget);
    expect(find.text('Teks lokal'), findsOneWidget);
    expect(find.byTooltip('Kelola review'), findsOneWidget);
  });

  testWidgets('Edit menjaga ID dan tidak menimpa pemilik atau waktu', (
    tester,
  ) async {
    final data = Ulasan.fromMap('film7', {
      'judul': 'Langit',
      'namaPengulas': 'Awan',
      'rating': 8,
      'ulasan': 'Bagus',
      'ownerId': 'pengulas1',
    });
    Ulasan? hasil;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FormUlasan(
            data: data,
            helper: const _ProfilUji({'namaPublik': 'Nama profil baru'}),
            simpan: (item) async {
              hasil = item;
            },
          ),
        ),
      ),
    );
    expect(find.text('Langit'), findsOneWidget);
    expect(find.text('Awan'), findsOneWidget);
    expect(find.text('Rating: 8.0'), findsOneWidget);
    final field = find.widgetWithText(TextFormField, 'Ulasan');
    await tester.enterText(field, ' ');
    await tester.tap(find.text('SIMPAN'));
    await tester.pumpAndSettle();
    expect(find.text('Wajib diisi'), findsOneWidget);
    await tester.enterText(field, 'Menarik');
    await tester.tap(find.text('SIMPAN'));
    await tester.pumpAndSettle();
    expect(hasil!.id, 'film7');
    expect(hasil!.toMap(), {...data.toMap(), 'ulasan': 'Menarik'});
    expect(hasil!.toMap().keys, isNot(contains('ownerId')));
    expect(hasil!.toMap().keys, isNot(contains('createdAt')));
  });

  test('Edit ulasan publik memerlukan ID dokumen', () async {
    const ulasan = Ulasan(
      judul: 'Langit',
      namaPengulas: 'Awan',
      rating: 8,
      ulasan: 'Bagus',
    );
    await expectLater(UlasanController().simpan(ulasan), throwsArgumentError);
  });

  test('Dokumen tanpa pemilik tetap terbaca tanpa akses kelola', () {
    final ulasan = Ulasan.fromMap('film7', {
      'judul': 'Langit',
      'namaPengulas': 'Awan',
      'rating': 8,
      'ulasan': 'Bagus',
    });
    expect(ulasan.milik('pengulas1'), isFalse);
    expect(ulasan.milik(null), isFalse);
  });

  for (final jenis in tempatMenonton.keys) {
    testWidgets('Pratinjau memakai pilihan tempat $jenis', (tester) async {
      Ulasan? hasil;
      const titik = Lokasi(
        'Bioskop Uji',
        'Alamat pribadi',
        1,
        2,
        osm: (type: 'node', id: 7),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FormUlasan(
              publikFilm: true,
              helper: const _ProfilUji({}),
              data: Ulasan(
                judul: 'Langit',
                namaPengulas: 'Awan',
                rating: 8,
                ulasan: 'Ulasan saya',
                genre: FilmGenres.sciFi,
                jenis: jenis,
                publik: titik.osm,
                lokasi: titik,
              ),
              simpan: (data) async => hasil = data,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(tempatMenonton[jenis]!), findsOneWidget);
      expect(find.byType(DropdownButtonFormField<String>), findsNothing);
      expect(find.text('Alamat pribadi'), findsNothing);
      final bagikan = find.text('Konfirmasi Publikasi');
      await tester.ensureVisible(bagikan);
      await tester.tap(bagikan);
      await tester.pumpAndSettle();
      expect(hasil?.toMap(), {
        'judul': 'Langit',
        'namaPengulas': 'Awan',
        'rating': 8,
        'ulasan': 'Ulasan saya',
        'genre': 'sciFi',
        if (jenis != 'none') 'jenisTempat': jenis,
        if (jenis == 'bioskop') 'bioskopPublik': {'type': 'node', 'id': 7},
      });
    });
  }

  for (final publikFilm in [false, true]) {
    testWidgets(
      'Ulasan baru memakai nama profil untuk publikFilm=$publikFilm',
      (tester) async {
        Ulasan? hasil;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: FormUlasan(
                publikFilm: publikFilm,
                helper: const _ProfilUji({
                  'namaPublik': '  Penonton Awan  ',
                  'namaLengkap': 'Nama Pribadi',
                  'nim': '123',
                  'kelas': 'A',
                  'email': 'awan@example.com',
                }),
                data: publikFilm
                    ? const Ulasan(
                        judul: 'Langit',
                        namaPengulas: '',
                        rating: 8,
                        ulasan: 'Menarik',
                      )
                    : null,
                simpan: (data) async => hasil = data,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Dipublikasikan sebagai Penonton Awan'),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(TextFormField, 'Nama samaran'),
          findsNothing,
        );
        if (!publikFilm) {
          await tester.enterText(
            find.widgetWithText(TextFormField, 'Judul film'),
            'Langit',
          );
          await tester.enterText(
            find.widgetWithText(TextFormField, 'Ulasan'),
            'Menarik',
          );
        }
        final tombol = find.text(
          publikFilm ? 'Konfirmasi Publikasi' : 'SIMPAN',
        );
        await tester.ensureVisible(tombol);
        await tester.tap(tombol);
        await tester.pumpAndSettle();
        expect(hasil?.toMap(), {
          'judul': 'Langit',
          'namaPengulas': 'Penonton Awan',
          'rating': publikFilm ? 8 : 5,
          'ulasan': 'Menarik',
        });
      },
    );
  }

  testWidgets('Gagal memuat profil tetap memungkinkan nama samaran', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FormUlasan(
            helper: const _ProfilUji(null),
            simpan: (_) async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Nama profil gagal dimuat'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Nama samaran'), findsOneWidget);
  });
}
