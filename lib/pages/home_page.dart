import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../widgets/dialog_tambah_film.dart';
import 'beranda_page.dart';
import 'film_list_page.dart';
import 'profil_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.daftarFilm = const <Film>[]});

  final List<Film> daftarFilm;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tabAktif = 0;
  late final filmController = FilmController(widget.daftarFilm);

  void showAddBar() {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Mau tambah film?'),
          action: SnackBarAction(label: 'TAMBAH', onPressed: bukaDialogTambah),
        ),
      );
  }

  Future<void> bukaDialogTambah() async {
    final film = await showDialog<Film>(
      context: context,
      builder: (_) => const DialogTambahFilm(),
    );
    if (!mounted || film == null) return;

    setState(() => filmController.tambahFilm(film));
    Get.snackbar(
      'Berhasil',
      'Film berhasil ditambahkan.',
      backgroundColor: Colors.green.shade800,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  Widget build(BuildContext context) {
    final daftarFilm = filmController.daftarFilm;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: tabAktif,
          children: [
            BerandaPage(daftarFilm: daftarFilm),
            FilmListPage(
              daftarFilm: daftarFilm,
              onPerbaruiFilm: (film) =>
                  setState(() => filmController.updateFilm(film)),
              onHapusFilm: (id) => setState(() => filmController.hapusFilm(id)),
            ),
            const ProfilPage(),
          ],
        ),
      ),
      floatingActionButton: tabAktif == 1
          ? FloatingActionButton(
              tooltip: 'Tambah film',
              onPressed: showAddBar,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabAktif,
        onDestinationSelected: (indeks) {
          FocusManager.instance.primaryFocus?.unfocus();
          setState(() => tabAktif = indeks);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_movies_outlined),
            label: 'Daftar Film',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
