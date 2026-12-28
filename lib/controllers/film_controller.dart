import 'package:get/get.dart';

import '../models/film.dart';
import '../models/lokasi.dart';

import '../utils/film_helper.dart';
import 'ulasan_controller.dart';

class FilmController extends GetxController {
  FilmController([Iterable<Film> filmAwal = const [], UlasanController? publik])
    : daftarFilm = filmAwal.toList().obs,
      ulasan = publik ?? UlasanController();

  final RxList<Film> daftarFilm;
  final UlasanController ulasan;

  final helper = FilmHelper();

  Future<bool> muatFilm([Future<int> Function()? perubahan]) async {
    try {
      if (perubahan != null && await perubahan() == 0) {
        throw StateError('Film tidak ditemukan.');
      }
      daftarFilm.assignAll(await helper.readItem());
      return true;
    } catch (error) {
      Get.snackbar('Gagal mengakses data film', error.toString());
      return false;
    }
  }

  Future<List<Lokasi>> lokasiFilm(String id) => helper.lokasiFilm(id);

  Future<void> simpanFilm(
    Film film,
    List<Lokasi> lokasi, {
    required bool baru,
  }) async {
    if (await helper.simpanFilm(film, lokasi, baru: baru) == 0) {
      throw StateError('Film tidak ditemukan.');
    }
    final indeks = daftarFilm.indexWhere((item) => item.id == film.id);
    if (indeks == -1) {
      daftarFilm.add(film);
    } else {
      daftarFilm[indeks] = film;
    }
  }

  Future<bool> updateFilm(Film film) => muatFilm(() => helper.updateItem(film));

  Future<void> tarikUlasan(String id) async {
    await ulasan.hapus(id);
    await muatFilm();
  }

  Future<bool> hapusFilm(String id) async {
    try {
      final publik = await helper.idUlasanPublik(id);
      if (publik != null) await ulasan.hapus(publik);
      return await muatFilm(() => helper.deleteItem(id));
    } catch (_) {
      await muatFilm();
      Get.snackbar(
        'Film belum dihapus',
        'Gagal menarik ulasan publik. Coba lagi.',
      );
      return false;
    }
  }

  Future<bool> setPosterPath(String id, String? path) async {
    final film = daftarFilm.firstWhereOrNull((film) => film.id == id);
    if (film == null) return false;
    return updateFilm(Film.fromMap(film.toMap())..posterPath = path);
  }
}
