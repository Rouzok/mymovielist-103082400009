import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../controllers/ulasan_controller.dart';
import '../models/film.dart';
import '../models/lokasi.dart';
import '../models/ulasan.dart';
import '../utils/peta.dart';
import '../widgets/form_ulasan.dart';
import '../widgets/kartu_film.dart';
import 'film_detail_page.dart';
import 'film_edit_page.dart';
import 'peta_page.dart';

class FilmListPage extends StatefulWidget {
  const FilmListPage({super.key});

  @override
  State<FilmListPage> createState() => _FilmListPageState();
}

class _FilmListPageState extends State<FilmListPage> {
  final controller = Get.find<FilmController>();
  late var feed = controller.ulasan.pantau();
  late final sesi = controller.ulasan.pantauUid();
  bool milikSaya = false;
  bool cari = false;
  bool sibuk = false;
  String kueri = '';
  String genre = '';

  void pesan(String isi) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isi)));

  Future<void> kelola(Future<void> Function() aksi, String gagal) async {
    if (sibuk) return;
    setState(() => sibuk = true);
    try {
      await aksi();
    } catch (_) {
      if (mounted) pesan(gagal);
    } finally {
      if (mounted) setState(() => sibuk = false);
    }
  }

  Future<void> bagikan(Film film, Ulasan? ulasan) async {
    final lokasi = await controller.lokasiFilm(film.id);
    if (!mounted) return;
    final berhasil = await bukaBagikanUlasan(
      context,
      film,
      lokasi,
      sebelumnya: ulasan,
    );
    if (mounted && berhasil) pesan('Review dibagikan ke publik.');
  }

  Future<void> konfirmasi({
    Film? film,
    Ulasan? publik,
    bool tarik = false,
  }) async {
    final judul = film?.judul ?? publik!.judul;
    final setuju = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tarik ? 'Tarik ulasan publik?' : 'Hapus review $judul?'),
        content: tarik
            ? const Text('Review pribadi tetap tersimpan di perangkat.')
            : film?.ulasanPublikId != null
            ? const Text('Salinan publik yang tertaut juga akan ditarik.')
            : null,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tarik ? 'Tarik dari Publik' : 'Hapus'),
          ),
        ],
      ),
    );
    if (!mounted || setuju != true) return;
    if (film != null && !tarik) {
      if (!await controller.hapusFilm(film.id)) return;
    } else {
      await controller.tarikUlasan(publik!.id!);
    }
    if (mounted) pesan(tarik ? 'Ulasan publik ditarik.' : 'Review dihapus.');
  }

  Future<void> lihatBioskop(Referensi referensi) async {
    final lokasi = await Peta.publik(referensi);
    if (mounted) await bukaPeta(context, awal: lokasi, baca: true);
  }

  Widget menu(Film? film, Ulasan? publik, String? uid, bool terverifikasi) {
    final milikPublik = publik?.milik(uid) ?? false;
    return PopupMenuButton<VoidCallback>(
      tooltip: 'Kelola review',
      enabled: !sibuk,
      onSelected: (aksi) => aksi(),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: () => kelola(() async {
            if (film != null) {
              await FilmEditPage.buka(context, film);
            } else {
              await showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                enableDrag: false,
                isDismissible: false,
                builder: (_) =>
                    FormUlasan(data: publik, simpan: controller.ulasan.simpan),
              );
            }
          }, 'Gagal membuka editor review.'),
          child: const Text('Edit'),
        ),
        if (film != null &&
            film.catatan.isNotEmpty &&
            (publik == null || milikPublik))
          PopupMenuItem(
            value: () =>
                kelola(() => bagikan(film, publik), 'Gagal membuka pratinjau.'),
            child: Text(
              publik != null
                  ? 'Perbarui Ulasan Publik'
                  : film.ulasanPublikId == null
                  ? 'Bagikan ke Publik'
                  : 'Tinjau Publikasi',
            ),
          ),
        if (film != null && milikPublik && terverifikasi)
          PopupMenuItem(
            value: () => kelola(
              () => konfirmasi(film: film, publik: publik, tarik: true),
              'Gagal menarik ulasan publik. Coba lagi.',
            ),
            child: const Text('Tarik dari Publik'),
          ),
        PopupMenuItem(
          value: () => kelola(
            () => konfirmasi(film: film, publik: publik),
            'Gagal menghapus review. Coba lagi.',
          ),
          child: const Text('Hapus'),
        ),
      ],
    );
  }

  bool cocok(String judul, FilmGenres? kategori, [String nama = '']) =>
      (genre.isEmpty || genre == kategori?.name) &&
      (judul.toLowerCase().contains(kueri) ||
          nama.toLowerCase().contains(kueri));

  Widget daftar(AsyncSnapshot<FeedUlasan> snapshot, String? uid) {
    final publik = snapshot.data?.ulasan ?? [];
    final terverifikasi =
        !snapshot.hasError && (snapshot.data?.terverifikasi ?? false);
    final film = controller.daftarFilm;
    final tautan = {
      for (final item in film)
        if (item.ulasanPublikId != null) item.ulasanPublikId: item,
    };
    final menurutId = {for (final item in publik) item.id: item};
    final kartu = <Widget>[];
    for (final item in film) {
      final salinan = menurutId[item.ulasanPublikId];
      if ((!milikSaya && salinan != null) ||
          !cocok(item.judul, item.genre, salinan?.namaPengulas ?? '')) {
        continue;
      }
      kartu.add(
        KartuFilm(
          key: ValueKey(item.id),
          judul: item.judul,
          rating: item.rating,
          genre: item.genre.label,
          catatan: item.catatan,
          milikSaya: true,
          adaSalinanPublik: terverifikasi && salinan != null,
          statusPublikasi: item.ulasanPublikId == null
              ? null
              : !terverifikasi
              ? 'Status publik belum terverifikasi'
              : salinan == null
              ? 'Belum dipublikasikan'
              : null,
          pengulas: salinan?.namaPengulas,
          menu: menu(item, salinan, uid, terverifikasi),
          onKetuk: () => Get.to<void>(() => FilmDetailPage(idFilm: item.id)),
        ),
      );
    }
    for (final item in publik) {
      final lokal = tautan[item.id];
      final milik = item.milik(uid);
      if ((milikSaya && (!milik || lokal != null)) ||
          !cocok(item.judul, item.genre, item.namaPengulas)) {
        continue;
      }
      final bioskop = item.jenis == 'bioskop' ? item.publik : null;
      kartu.add(
        KartuFilm(
          key: ValueKey(item.id),
          judul: item.judul,
          rating: item.rating,
          genre: item.genre?.label,
          catatan: item.ulasan,
          pengulas: item.namaPengulas,
          milikSaya: milik,
          tempat: switch (item.jenis) {
            'rumah' => 'Ditonton di Rumah',
            'bioskop' => 'Ditonton di Bioskop',
            'lainnya' => 'Ditonton di Tempat Lain',
            _ => null,
          },
          menu: milik ? menu(lokal, item, uid, terverifikasi) : null,
          onKetuk: () => Get.to<void>(
            () => milik && lokal != null
                ? FilmDetailPage(idFilm: lokal.id)
                : DetailUlasanPublik(
                    ulasan: item,
                    uid: controller.ulasan.pantauUid(),
                    simpan: controller.ulasan.simpan,
                  ),
          ),
          lihatPeta: bioskop == null
              ? null
              : () => kelola(
                  () => lihatBioskop(bioskop),
                  'Bioskop tidak tersedia.',
                ),
        ),
      );
    }
    return Column(
      children: [
        if (snapshot.hasError) ...[
          TextButton(
            onPressed: () => setState(() => feed = controller.ulasan.pantau()),
            child: const Text('Feed publik tidak tersedia. Coba Lagi'),
          ),
          if (snapshot.error case FirebaseException(:final code))
            Text(code, style: Theme.of(context).textTheme.bodySmall),
        ] else if (snapshot.connectionState == ConnectionState.waiting)
          const LinearProgressIndicator(semanticsLabel: 'Memuat feed publik')
        else if (!terverifikasi)
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text('Feed publik belum terverifikasi.'),
          ),
        Expanded(
          child: kartu.isEmpty
              ? const Center(child: Text('Belum ada review yang cocok.'))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: kartu,
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 8, 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Review Film',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            IconButton(
              tooltip: cari ? 'Tutup pencarian' : 'Cari review',
              icon: Icon(cari ? Icons.close : Icons.search),
              onPressed: () => setState(() {
                cari = !cari;
                if (!cari) kueri = '';
              }),
            ),
            PopupMenuButton<String>(
              tooltip: 'Filter genre',
              icon: Icon(genre.isEmpty ? Icons.filter_list : Icons.filter_alt),
              onSelected: (pilihan) => setState(() => genre = pilihan),
              itemBuilder: (_) => [
                for (final pilihan in [null, ...FilmGenres.values])
                  CheckedPopupMenuItem(
                    value: pilihan?.name ?? '',
                    checked: (pilihan?.name ?? '') == genre,
                    child: Text(pilihan?.label ?? 'Semua'),
                  ),
              ],
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Wrap(
            spacing: 8,
            children: [
              for (final (pribadi, label) in [
                (false, 'Semua'),
                (true, 'Milik Saya'),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: milikSaya == pribadi,
                  color: const WidgetStatePropertyAll(Colors.transparent),
                  showCheckmark: false,
                  side: milikSaya == pribadi
                      ? BorderSide(color: Theme.of(context).colorScheme.outline)
                      : BorderSide.none,
                  labelStyle: TextStyle(
                    fontWeight: milikSaya == pribadi
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                  onSelected: (_) => setState(() => milikSaya = pribadi),
                ),
            ],
          ),
        ),
      ),
      if (cari)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: TextField(
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Cari judul atau pengulas',
            ),
            onChanged: (teks) =>
                setState(() => kueri = teks.trim().toLowerCase()),
          ),
        ),
      Expanded(
        child: StreamBuilder<FeedUlasan>(
          stream: feed,
          builder: (_, snapshot) => StreamBuilder<String?>(
            stream: sesi,
            builder: (_, auth) => Obx(() => daftar(snapshot, auth.data)),
          ),
        ),
      ),
    ],
  );
}
