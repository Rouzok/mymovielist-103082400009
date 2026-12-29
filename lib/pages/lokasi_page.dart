import 'package:flutter/material.dart';

import '../controllers/lokasi_controller.dart';
import '../models/lokasi.dart';
import 'peta_page.dart';

class LokasiPage extends StatefulWidget {
  const LokasiPage({super.key})
    : memilih = false,
      simpanBaru = true;

  const LokasiPage._pilih({required this.simpanBaru}) : memilih = true;

  final bool memilih;
  final bool simpanBaru;

  static Future<Lokasi?> pilih(
    BuildContext context, {
    bool simpanBaru = true,
  }) => Navigator.push<Lokasi>(
    context,
    MaterialPageRoute(
      builder: (_) => LokasiPage._pilih(simpanBaru: simpanBaru),
    ),
  );

  @override
  State<LokasiPage> createState() => _LokasiState();
}

class _LokasiState extends State<LokasiPage> {
  final db = LokasiController();
  Future<List<({int id, Lokasi lokasi})>>? daftar;
  bool sibuk = false;
  Lokasi? belumTersimpan;

  Future<void> ubah(Future<void> Function() aksi, {Lokasi? pilihan}) async {
    setState(() => sibuk = true);
    try {
      await aksi();
      if (!mounted) return;
      if (widget.memilih && pilihan != null) {
        Navigator.pop(context, pilihan);
      } else {
        muat();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyimpan perubahan lokasi.')),
        );
      }
    } finally {
      if (mounted) setState(() => sibuk = false);
    }
  }

  void muat() {
    setState(() => daftar = null);
  }

  Future<void> buka({int? id, Lokasi? awal}) async {
    final lokasi = belumTersimpan ?? await bukaPeta(context, awal: awal);
    if (mounted && lokasi != null) {
      if (widget.simpanBaru) {
        if (widget.memilih) belumTersimpan = lokasi;
        await ubah(() async {
          await db.simpan(lokasi, id: id);
          belumTersimpan = null;
        }, pilihan: lokasi);
      } else {
        Navigator.pop(context, lokasi);
      }
    }
  }

  Future<void> hapus(int id, Lokasi lokasi) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hapus lokasi ${lokasi.nama}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (mounted && ok == true) await ubah(() => db.hapus(id));
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !sibuk,
    child: Scaffold(
      appBar: AppBar(
        title: Text(
          widget.memilih
              ? 'Pilih Lokasi Tersimpan'
              : 'Lokasi Menonton',
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: sibuk ? null : () => buka(),
        icon: const Icon(Icons.add),
        label: Text(belumTersimpan == null ? 'Tambah lokasi' : 'Coba simpan lagi'),
      ),
      body: FutureBuilder(
        future: daftar ??= db.tersimpan(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: muat,
                child: const Text('Gagal memuat lokasi. Coba lagi'),
              ),
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final lokasi = snapshot.requireData;
          if (lokasi.isEmpty) {
            return const Center(
              child: Text('Belum ada lokasi tersimpan.'),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 90),
            itemCount: lokasi.length,
            itemBuilder: (context, i) {
              final row = lokasi[i];
              final titik = row.lokasi;
              return Card(
                child: ListTile(
                  title: Text(titik.nama),
                  subtitle: Text(titik.alamat),
                  onTap: sibuk
                      ? null
                      : widget.memilih
                      ? () => Navigator.pop(context, titik)
                      : () => bukaPeta(context, awal: titik, baca: true),
                  trailing: widget.memilih
                      ? const Icon(Icons.chevron_right)
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit lokasi',
                              onPressed: sibuk
                                  ? null
                                  : () => buka(id: row.id, awal: titik),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Hapus lokasi',
                              onPressed: sibuk
                                  ? null
                                  : () => hapus(row.id, titik),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                ),
              );
            },
          );
        },
      ),
    ),
  );
}
