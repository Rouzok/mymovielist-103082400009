import 'package:flutter_test/flutter_test.dart';
import 'package:my_movie_list/controllers/http_controller.dart';
import 'package:my_movie_list/models/rekomendasi.dart';

void main() {
  final api = HttpController();
  test(
    'CRUD MockAPI dengan satu data sementara',
    () async {
      final judul = 'Langit Senja ${DateTime.now().microsecondsSinceEpoch}';
      final awal = await api.ambilSemua();
      expect(awal.any((item) => item.judul == judul), isFalse);
      await api.tambah(
        Rekomendasi(
          judul: judul,
          genre: 'Drama',
          rating: 8.5,
          sinopsis: 'Kisah dua sahabat.',
          tahunRilis: 2025,
          alasan: 'Mengharukan',
        ),
      );
      final baru = (await api.ambilSemua()).singleWhere(
        (item) => item.judul == judul,
      );
      expect(awal.any((item) => item.id == baru.id), isFalse);
      try {
        expect(baru.rating, 8.5);
        await api.ubah(
          Rekomendasi.fromJson({...baru.toJson(), 'id': baru.id, 'rating': 9}),
        );
        expect(
          (await api.ambilSemua())
              .singleWhere((item) => item.id == baru.id)
              .rating,
          9,
        );
      } finally {
        await api.hapus(baru.id!);
      }
      expect(
        (await api.ambilSemua()).map((item) => item.id),
        unorderedEquals(awal.map((item) => item.id)),
      );
    },
    skip: !const bool.fromEnvironment('LIVE_MOCKAPI'),
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
