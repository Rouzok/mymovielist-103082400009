import 'package:flutter/material.dart';

import '../controllers/http_controller.dart';
import '../models/rekomendasi.dart';
import '../widgets/form_rekomendasi.dart';

class RekomendasiPage extends StatefulWidget {
  const RekomendasiPage({super.key}) : ringkas = false;
  const RekomendasiPage.ringkas({super.key}) : ringkas = true;
  final bool ringkas;

  @override
  State<RekomendasiPage> createState() => _RekomendasiPageState();
}

class _RekomendasiPageState extends State<RekomendasiPage> {
  final api = HttpController();
  late Future<List<Rekomendasi>> daftar = api.ambilSemua();
  int halaman = 0;
  bool menghapus = false;

  void muat() {
    setState(() {
      daftar = api.ambilSemua();
    });
  }

  Future<void> bukaForm([Rekomendasi? data]) async {
    final tersimpan = await showDialog<bool>(
      context: context,
      builder: (_) => FormRekomendasi(
        data: data,
        simpan: data == null ? api.tambah : api.ubah,
      ),
    );
    if (mounted && tersimpan == true) muat();
  }

  Future<void> hapus(Rekomendasi data) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hapus rekomendasi ${data.judul}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('BATAL'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('HAPUS'),
          ),
        ],
      ),
    );
    if (!mounted || setuju != true) return;
    setState(() => menghapus = true);
    try {
      await api.hapus(data.id!);
      if (mounted) muat();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menghapus rekomendasi.')),
        );
      }
    } finally {
      if (mounted) setState(() => menghapus = false);
    }
  }

  Future<void> semua() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => const RekomendasiPage()),
    );
    if (mounted) muat();
  }

  void detail(Rekomendasi item) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${item.judul} (${item.tahunRilis})',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text('${item.genre} · ★ ${item.rating}/10'),
              const SizedBox(height: 16),
              Text(item.sinopsis),
              const SizedBox(height: 12),
              Text('Alasan: ${item.alasan}'),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
                    onPressed: () {
                      Navigator.pop(sheet);
                      bukaForm(item);
                    },
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Hapus'),
                    onPressed: () {
                      Navigator.pop(sheet);
                      hapus(item);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget kartu(Rekomendasi item) {
    final tema = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.all(4),
      child: InkWell(
        onTap: () => detail(item),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.star_rounded,
                    size: 18,
                    color: tema.colorScheme.primary,
                  ),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(
                      '${item.rating}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.labelLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                item.judul,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: tema.textTheme.titleSmall,
              ),
              const Spacer(),
              Text(
                item.genre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tema.textTheme.bodySmall,
              ),
              Text(
                '${item.tahunRilis}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tema.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tinggi = 56 + MediaQuery.textScalerOf(context).scale(100);
    if (widget.ringkas) {
      return Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 24),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Rekomendasi Film',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  TextButton(
                    onPressed: semua,
                    child: const Text('Lihat Semua'),
                  ),
                ],
              ),
            ),
            SizedBox(height: tinggi, child: isi(tinggi)),
          ],
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rekomendasi Film'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: menghapus ? null : muat,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah rekomendasi',
        onPressed: menghapus ? null : () => bukaForm(),
        child: const Icon(Icons.add),
      ),
      body: isi(tinggi),
    );
  }

  Widget isi(double tinggi) => FutureBuilder<List<Rekomendasi>>(
    future: daftar,
    builder: (context, snapshot) {
      if (menghapus || snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Gagal memuat rekomendasi.'),
              TextButton(onPressed: muat, child: const Text('Coba lagi')),
            ],
          ),
        );
      }
      final items = snapshot.requireData;
      if (items.isEmpty) {
        return const Center(child: Text('Belum ada rekomendasi.'));
      }
      if (widget.ringkas) {
        return ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: items.length,
          itemBuilder: (_, i) => SizedBox(width: 150, child: kartu(items[i])),
        );
      }
      final jumlah = (items.length / 9).ceil();
      final aktif = halaman.clamp(0, jumlah - 1);
      final bagian = items.skip(aktif * 9).take(9).toList();
      return ListView(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 96),
        children: [
          for (int i = 0; i < bagian.length; i += 3)
            SizedBox(
              height: tinggi,
              child: Row(
                children: [
                  for (int j = i; j < i + 3; j++)
                    Expanded(
                      child: j < bagian.length
                          ? kartu(bagian[j])
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
          if (jumlah > 1)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: 'Sebelumnya',
                  onPressed: aktif == 0
                      ? null
                      : () => setState(() => halaman = aktif - 1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Text('${aktif + 1} / $jumlah'),
                IconButton(
                  tooltip: 'Berikutnya',
                  onPressed: aktif + 1 == jumlah
                      ? null
                      : () => setState(() => halaman = aktif + 1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
        ],
      );
    },
  );
}
