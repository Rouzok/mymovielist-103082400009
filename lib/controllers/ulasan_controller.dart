import 'lokasi_controller.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/ulasan.dart';
import '../utils/film_helper.dart';

typedef FeedUlasan = ({List<Ulasan> ulasan, bool terverifikasi});

class UlasanController {
  late final app =
      kDebugMode && const bool.fromEnvironment('FIRESTORE_EMULATOR')
      ? Firebase.app('emulator')
      : Firebase.app();
  late final koleksi = FirebaseFirestore.instanceFor(app: app)
      .collection('ulasan');
  late final auth = FirebaseAuth.instanceFor(app: app);
  Future<User>? _masuk;

  Future<User> pengguna() async {
    final aktif = auth.currentUser;
    if (aktif != null) return aktif;
    return _masuk ??= auth
        .signInAnonymously()
        .then((hasil) => hasil.user!)
        .whenComplete(() => _masuk = null);
  }

  Stream<String?> pantauUid() async* {
    yield* auth.authStateChanges().map((user) => user?.uid);
  }

  Stream<FeedUlasan> pantau() async* {
    await pengguna();
    yield* koleksi
        .orderBy('createdAt', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map(
          (snapshot) => (
            ulasan: snapshot.docs
                .map((doc) => Ulasan.fromMap(doc.id, doc.data()))
                .toList(),
            terverifikasi:
                !snapshot.metadata.isFromCache &&
                !snapshot.metadata.hasPendingWrites,
          ),
        );
  }

  Future<Ulasan?> bacaPublik(String id) async {
    final user = await pengguna();
    final doc = await koleksi
        .doc(id)
        .get(const GetOptions(source: Source.server));
    if (!doc.exists) return null;
    _wajibPemilik(doc, user);
    return Ulasan.fromMap(id, doc.data()!);
  }

  Future<void> bagikanFilm(String filmId, Ulasan data) async {
    final id = await FilmHelper().siapkanUlasanPublik(filmId, koleksi.doc().id);
    final user = await pengguna();
    final doc = koleksi.doc(id);
    await koleksi.firestore.runTransaction((txn) async {
      final lama = await txn.get(doc);
      if (lama.exists) {
        _wajibPemilik(lama, user);
        txn.update(doc, _perubahan(data));
      } else {
        txn.set(doc, {
          ...data.toMap(),
          'ownerId': user.uid,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    });
  }

  Map<String, Object> _perubahan(Ulasan data) => {
    'genre': FieldValue.delete(),
    'jenisTempat': FieldValue.delete(),
    'bioskopPublik': FieldValue.delete(),
    ...data.toMap(),
  };

  void _wajibPemilik(DocumentSnapshot<Map<String, dynamic>> doc, User user) {
    if (doc.data()?['ownerId'] != user.uid ||
        auth.currentUser?.uid != user.uid) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
    }
  }

  Future<void> simpan(Ulasan data) async {
    final user = await pengguna();
    final doc = koleksi.doc(data.id);
    if (data.id == null) {
      await doc.set({
        ...data.toMap(),
        'ownerId': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      await koleksi.firestore.runTransaction((txn) async {
        final lama = await txn.get(doc);
        _wajibPemilik(lama, user);
        txn.update(doc, _perubahan(data));
      });
    }
    await LokasiController().ulasan(
      doc.id,
      data.judul,
      data.lokasi,
      data.jenis,
    );
  }

  Future<void> hapus(String id) async {
    final user = await pengguna();
    final doc = koleksi.doc(id);
    await koleksi.firestore.runTransaction((txn) async {
      final lama = await txn.get(doc);
      if (!lama.exists) return;
      _wajibPemilik(lama, user);
      txn.delete(doc);
    });
    await FilmHelper().lupakanUlasanPublik(id);
    await LokasiController().ulasan(id, '', null, 'none');
  }
}
