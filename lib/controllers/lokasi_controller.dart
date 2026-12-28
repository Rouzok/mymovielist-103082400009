import 'package:sqflite/sqflite.dart';

import '../models/lokasi.dart';
import '../utils/film_helper.dart';

class LokasiController {
  final helper = FilmHelper();
  static const tabel = FilmHelper.tabelLokasi;
  static const tabelTersimpan = FilmHelper.tabelTersimpan;

  Future<List<({int id, Lokasi lokasi})>> tersimpan() async {
    final rows = await (await helper.db()).query(
      tabelTersimpan,
      orderBy: 'id DESC',
    );
    return [
      for (final row in rows) (id: row['id'] as int, lokasi: Lokasi.dari(row)),
    ];
  }

  Future<void> simpan(Lokasi titik, {int? id}) async {
    final db = await helper.db();
    if (id == null) {
      await db.insert(tabelTersimpan, titik.kolom());
    } else {
      await db.update(
        tabelTersimpan,
        titik.kolom(),
        where: 'id=?',
        whereArgs: [id],
      );
    }
  }

  Future<void> hapus(int id) async {
    await (await helper.db()).delete(
      tabelTersimpan,
      where: 'id=?',
      whereArgs: [id],
    );
  }

  Future<Lokasi?> lokasiUlasan(String id) async {
    final rows = await (await helper.db()).query(
      tabel,
      where: 'ulasanId=?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : Lokasi.dari(rows.single);
  }

  Future<void> ulasan(
    String id,
    String judul,
    Lokasi? titik,
    String jenis,
  ) async {
    final db = await helper.db();
    if (titik == null) {
      await db.delete(tabel, where: 'ulasanId=?', whereArgs: [id]);
    } else {
      await db.insert(tabel, {
        ...titik.kolom(),
        'ulasanId': id,
        'judulUlasan': judul,
        'jenisTempat': jenis,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }
}
