import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../widgets/dialog_tambah_film.dart';
import 'beranda_page.dart';
import 'film_list_page.dart';
import 'profil_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final tabAktif = 0.obs;
  final c = Get.find<FilmController>();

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
    if (Get.isSnackbarOpen) await Get.closeCurrentSnackbar();
    if (!mounted) return;

    final film = await Get.dialog<Film>(const DialogTambahFilm());
    if (!mounted || film == null) return;

    c.tambahFilm(film);
    Get.snackbar(
      'Berhasil',
      'Film berhasil ditambahkan.',
      backgroundColor: Colors.green.shade800,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  Widget build(BuildContext context) => Obx(bangunHalaman);

  Widget bangunHalaman() {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: tabAktif.value,
          children: const [BerandaPage(), FilmListPage(), ProfilPage()],
        ),
      ),
      floatingActionButton: tabAktif.value == 1
          ? FloatingActionButton(
              tooltip: 'Tambah film',
              onPressed: showAddBar,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabAktif.value,
        onDestinationSelected: (indeks) {
          FocusManager.instance.primaryFocus?.unfocus();
          tabAktif.value = indeks;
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
