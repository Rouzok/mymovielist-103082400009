import 'package:flutter/material.dart';

import '../controllers/lokasi_controller.dart';
import '../models/lokasi.dart';
import 'peta_page.dart';

class LokasiPage extends StatefulWidget {
  const LokasiPage({super.key})
    : memilih = false,
      hanyaBioskop = false,
      simpanBaru = true;

  const LokasiPage._pilih({
    required this.hanyaBioskop,
    required this.simpanBaru,
  }) : memilih = true;

  final bool memilih;
  final bool hanyaBioskop;
  final bool simpanBaru;

  static Future<Lokasi?> pilih(
    BuildContext context, {
    bool hanyaBioskop = false,
    bool simpanBaru = true,
  }) => Navigator.push<Lokasi>(
    context,
    MaterialPageRoute(
      builder: (_) =>
          LokasiPage._pilih(hanyaBioskop: hanyaBioskop, simpanBaru: simpanBaru),
    ),
  );

  @override
  State<LokasiPage> createState() => _LokasiState();
}

class _LokasiState extends State<LokasiPage> {
  final db = LokasiController();
  Future<List<({int id, Lokasi lokasi})>>? daftar;
  bool sibuk = false;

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
    final lokasi = await bukaPeta(
      context,
      awal: awal,
      hanyaBioskop: widget.hanyaBioskop,
    );
    if (mounted && lokasi != null) {
      if (widget.simpanBaru) {
        await ubah(() => db.simpan(lokasi, id: id), pilihan: lokasi);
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
          widget.hanyaBioskop
              ? 'Pilih Bioskop'
              : widget.memilih
              ? 'Pilih Lokasi Tersimpan'
              : 'Lokasi Menonton',
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: sibuk ? null : () => buka(),
        icon: const Icon(Icons.add),
        label: Text(widget.hanyaBioskop ? 'Tambah bioskop' : 'Tambah lokasi'),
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
          final lokasi = snapshot.requireData
              .where((row) => !widget.hanyaBioskop || row.lokasi.osm != null)
              .toList();
          if (lokasi.isEmpty) {
            return Center(
              child: Text(
                widget.hanyaBioskop
                    ? 'Belum ada bioskop tersimpan.'
                    : 'Belum ada lokasi tersimpan.',
              ),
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
