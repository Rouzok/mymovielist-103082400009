import 'package:sqflite/sqflite.dart';

import '../models/film.dart';
import '../models/lokasi.dart';

class FilmHelper {
  const FilmHelper();

  static const tabelLokasi = 'lokasi_menonton';
  static const tabelTersimpan = 'lokasi_tersimpan';

  Future<Database> db() => openDatabase(
    'film.db',
    version: 6,
    onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    onCreate: (db, version) async {
      await createTable(db, version);
      await buatLokasi(db);
      await buatLokasiTersimpan(db);
      await _buatProfil(db);
      await _buatPilihanTempat(db);
    },
    onUpgrade: (db, lama, baru) async {
      if (lama < 2) await buatLokasi(db);
      if (lama < 3) await buatLokasiTersimpan(db);
      if (lama < 4) await _buatProfil(db);
      if (lama < 5) await _buatPilihanTempat(db);
      if (lama < 6) {
        await db.execute('''
        INSERT INTO $tabelTersimpan
          (namaTempat, address, latitude, longitude, osmType, osmId, jenisTempat)
        SELECT DISTINCT l.namaTempat, l.address, l.latitude, l.longitude,
          l.osmType, l.osmId, l.jenisTempat
        FROM $tabelLokasi l
        WHERE l.filmId IS NOT NULL AND NOT EXISTS (
          SELECT 1 FROM $tabelTersimpan s
          WHERE s.namaTempat = l.namaTempat AND s.address = l.address
            AND s.latitude = l.latitude AND s.longitude = l.longitude
            AND s.osmType IS l.osmType AND s.osmId IS l.osmId
            AND s.jenisTempat = l.jenisTempat
        )
        ''');
      }
    },
  );

  Future<void> _buatPilihanTempat(Database db) async {
    await db.execute('ALTER TABLE film ADD COLUMN jenisTempat TEXT');
    await db.execute('ALTER TABLE film ADD COLUMN indeksLokasi INTEGER');
  }

  Future<void> _buatProfil(Database db) => db.execute('''
    CREATE TABLE profil (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      namaLengkap TEXT NOT NULL,
      namaPublik TEXT NOT NULL,
      nim TEXT NOT NULL,
      kelas TEXT NOT NULL,
      email TEXT NOT NULL
    )
  ''');

  Future<Map<String, String>> bacaProfil() async {
    final rows = await (await db()).query('profil');
    return {
      if (rows.isNotEmpty)
        for (final entry in rows.single.entries)
          if (entry.value case final String nilai) entry.key: nilai,
    };
  }

  Future<void> simpanProfil(Map<String, String> profil) async {
    await (await db()).insert('profil', {
      ...profil,
      'id': 1,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> buatLokasiTersimpan(Database db) async {
    await db.execute('ALTER TABLE film ADD COLUMN ulasanPublikId TEXT');
    await db.execute('''
      CREATE TABLE $tabelTersimpan (
        id INTEGER PRIMARY KEY,
        namaTempat TEXT NOT NULL,
        jenisTempat TEXT NOT NULL,
        address TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        osmType TEXT,
        osmId INTEGER
      )
    ''');
    const kolom =
        'namaTempat, jenisTempat, address, latitude, longitude, osmType, osmId';
    await db.execute('''
      INSERT INTO $tabelTersimpan ($kolom)
      SELECT DISTINCT $kolom FROM $tabelLokasi WHERE filmId IS NOT NULL
    ''');
  }

  Future<void> buatLokasi(Database db) => db.execute('''
    CREATE TABLE $tabelLokasi (
      id INTEGER PRIMARY KEY,
      filmId TEXT REFERENCES film(id) ON DELETE CASCADE,
      ulasanId TEXT UNIQUE,
      judulUlasan TEXT,
      namaTempat TEXT NOT NULL,
      jenisTempat TEXT NOT NULL,
      address TEXT NOT NULL,
      latitude REAL NOT NULL,
      longitude REAL NOT NULL,
      osmType TEXT,
      osmId INTEGER,
      CHECK ((filmId IS NULL) != (ulasanId IS NULL))
    )
  ''');

  Future<void> createTable(Database db, int version) => db.execute('''
    CREATE TABLE film (
      id TEXT PRIMARY KEY NOT NULL,
      judul TEXT NOT NULL,
      genre TEXT NOT NULL,
      rating REAL NOT NULL,
      tglTonton TEXT NOT NULL,
      catatan TEXT NOT NULL,
      posterPath TEXT
    )
  ''');

  Future<List<Film>> readItem() async {
    final rows = await (await db()).query('film', orderBy: 'rowid');
    return rows.map(Film.fromMap).toList();
  }

  Future<List<Lokasi>> lokasiFilm(String id) async {
    final rows = await (await db()).query(
      tabelLokasi,
      where: 'filmId = ?',
      whereArgs: [id],
      orderBy: 'id',
    );
    return rows.map(Lokasi.dari).toList();
  }

  Future<int> simpanFilm(
    Film film,
    List<Lokasi> lokasi, {
    required bool baru,
  }) async => (await db()).transaction((txn) async {
    final id = film.id;
    final hasil = baru
        ? await txn.insert('film', film.toMap())
        : await txn.update(
            'film',
            film.toMap(),
            where: 'id = ?',
            whereArgs: [id],
          );
    if (hasil == 0) return 0;
    if (!baru) {
      await txn.delete(tabelLokasi, where: 'filmId = ?', whereArgs: [id]);
    }
    for (final titik in lokasi) {
      await txn.insert(tabelLokasi, {...titik.kolom(), 'filmId': id});
    }
    return hasil;
  });

  Future<String?> idUlasanPublik(String id) async =>
      bacaIdUlasanPublik(await db(), id);

  Future<String?> bacaIdUlasanPublik(DatabaseExecutor db, String id) async {
    final rows = await db.query(
      'film',
      columns: ['ulasanPublikId'],
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.single['ulasanPublikId'] as String?;
  }

  Future<String> siapkanUlasanPublik(String id, String idBaru) async =>
      (await db()).transaction((txn) async {
        final lama = await bacaIdUlasanPublik(txn, id);
        if (lama != null) return lama;
        await txn.update(
          'film',
          {'ulasanPublikId': idBaru},
          where: 'id = ?',
          whereArgs: [id],
        );
        return idBaru;
      });

  Future<void> lupakanUlasanPublik(String id) async {
    await (await db()).update(
      'film',
      {'ulasanPublikId': null},
      where: 'ulasanPublikId = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateItem(Film film) async => (await db()).update(
    'film',
    film.toMap(),
    where: 'id = ?',
    whereArgs: [film.id],
  );

  Future<int> deleteItem(String id) async =>
      (await db()).delete('film', where: 'id = ?', whereArgs: [id]);
}
