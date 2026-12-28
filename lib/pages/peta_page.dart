import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../controllers/lokasi_controller.dart';
import '../models/lokasi.dart';
import '../utils/peta.dart';

Future<Lokasi?> bukaPeta(
  BuildContext context, {
  Lokasi? awal,
  bool baca = false,
  bool hanyaBioskop = false,
}) async {
  try {
    final semua = baca
        ? <Lokasi>[]
        : [
            for (final row in await LokasiController().tersimpan())
              if (!hanyaBioskop || row.lokasi.osm != null) row.lokasi,
          ];
    if (!context.mounted) return null;
    return await Navigator.push<Lokasi>(
      context,
      MaterialPageRoute(
        builder: (_) => PetaPage(semua, awal, baca, hanyaBioskop: hanyaBioskop),
      ),
    );
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Gagal membuka lokasi.')));
    }
    return null;
  }
}

class PetaPage extends StatefulWidget {
  const PetaPage(
    this.semua,
    this.awal,
    this.baca, {
    super.key,
    this.hanyaBioskop = false,
  });
  final List<Lokasi> semua;
  final Lokasi? awal;
  final bool baca;
  final bool hanyaBioskop;
  @override
  State<PetaPage> createState() => _PetaState();
}

class _PetaState extends State<PetaPage> {
  final map = MapController();
  final nama = TextEditingController(), alamat = TextEditingController();
  late Lokasi? pilihan = widget.awal;
  List<Lokasi> hasil = [];
  bool sibuk = false;
  String? pesan;
  @override
  void initState() {
    super.initState();
    nama.text = pilihan?.nama ?? '';
    alamat.text = pilihan?.alamat ?? '';
  }

  @override
  void dispose() {
    nama.dispose();
    alamat.dispose();
    map.dispose();
    super.dispose();
  }

  Future<void> proses(Future<void> Function() aksi) async {
    if (sibuk) return;
    FocusScope.of(context).unfocus();
    setState(() {
      sibuk = true;
      pesan = null;
    });
    try {
      await aksi();
    } catch (e) {
      pesan = e is String
          ? e
          : 'Layanan peta gagal. Coba lagi atau isi alamat manual.';
    } finally {
      if (mounted) setState(() => sibuk = false);
    }
  }

  void pilih(Lokasi l) => proses(() async {
    pilihan = l;
    hasil = [];
    nama.text = l.nama;
    alamat.text = l.alamat;
    map.move(l.titik, 16);
    if (l.alamat.isEmpty) {
      final teks = await Peta.alamat(l.titik);
      if (mounted) alamat.text = teks;
    }
  });
  void cari(Future<List<Lokasi>> Function() get) => proses(() async {
    hasil = [];
    pilihan = null;
    hasil = await get();
    if (hasil.isEmpty) {
      pesan = 'Lokasi tidak ditemukan.';
    } else if (mounted) {
      map.move(hasil.first.titik, 13);
    }
  });
  Marker pin(Lokasi l, Color warna) => Marker(
    point: l.titik,
    width: 44,
    height: 44,
    child: IconButton(
      tooltip: l.nama,
      onPressed: widget.baca ? null : () => pilih(l),
      icon: Icon(Icons.location_on, color: warna, size: 30),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final l = pilihan;
    return Scaffold(
      appBar: AppBar(title: Text(widget.baca ? 'Lokasi' : 'Pilih Lokasi')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            if (!widget.baca) ...[
              TextField(
                enabled: !sibuk,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  labelText: widget.hanyaBioskop
                      ? 'Cari bioskop'
                      : 'Cari bioskop atau alamat',
                  prefixIcon: const Icon(Icons.search),
                ),
                onSubmitted: (q) {
                  if (q.trim().isNotEmpty) {
                    cari(() async {
                      final lokasi = await Peta.cari(q.trim());
                      return widget.hanyaBioskop
                          ? lokasi.where((l) => l.osm != null).toList()
                          : lokasi;
                    });
                  }
                },
              ),
              Wrap(
                children: [
                  TextButton.icon(
                    onPressed: sibuk ? null : () => cari(Peta.dekat),
                    icon: const Icon(Icons.my_location),
                    label: const Text('Bioskop Terdekat'),
                  ),
                  if (widget.semua.isNotEmpty)
                    TextButton(
                      onPressed: () => cari(() async => widget.semua),
                      child: const Text('Tersimpan'),
                    ),
                ],
              ),
            ],
            SizedBox(
              height: 300,
              child: FlutterMap(
                mapController: map,
                options: MapOptions(
                  initialCenter:
                      l?.titik ??
                      widget.semua.firstOrNull?.titik ??
                      const LatLng(-6.9175, 107.6191),
                  initialZoom: l == null ? 13 : 16,
                  onTap: widget.baca || widget.hanyaBioskop
                      ? null
                      : (_, p) =>
                            pilih(Lokasi('', '', p.latitude, p.longitude)),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.my_movie_list',
                    tileBuilder: (context, tile, image) => image.loadError
                        ? const ColoredBox(
                            color: Colors.black12,
                            child: Center(child: Text('Peta tidak tersedia')),
                          )
                        : tile,
                  ),
                  MarkerLayer(
                    markers: [
                      for (final a in widget.semua) pin(a, Colors.indigo),
                      for (final a in hasil) pin(a, Colors.teal),
                      if (l != null) pin(l, Colors.red),
                    ],
                  ),
                  const Align(
                    alignment: Alignment.bottomRight,
                    child: ColoredBox(
                      color: Colors.white,
                      child: Text(
                        '© OpenStreetMap contributors',
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (sibuk) const LinearProgressIndicator(),
            if (pesan != null) Text(pesan!),
            for (final a in hasil)
              ListTile(
                title: Text(a.nama),
                subtitle: Text(a.alamat),
                onTap: () => pilih(a),
              ),
            if (l != null) ...[
              Text('${l.lat}, ${l.lon}'),
              TextField(
                controller: nama,
                readOnly: widget.baca || l.osm != null,
                decoration: const InputDecoration(labelText: 'Nama tempat'),
              ),
              TextField(
                controller: alamat,
                readOnly: widget.baca || sibuk,
                maxLines: null,
                decoration: const InputDecoration(labelText: 'Alamat'),
              ),
              if (!widget.baca)
                FilledButton(
                  onPressed: sibuk
                      ? null
                      : () {
                          if (nama.text.trim().isEmpty ||
                              alamat.text.trim().isEmpty) {
                            setState(() => pesan = 'Isi nama dan alamat.');
                            return;
                          }
                          Navigator.pop(
                            context,
                            Lokasi(
                              nama.text.trim(),
                              alamat.text.trim(),
                              l.lat,
                              l.lon,
                              osm: l.osm,
                            ),
                          );
                        },
                  child: const Text('Simpan Lokasi'),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
