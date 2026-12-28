import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'beranda_page.dart';
import 'film_edit_page.dart';
import 'film_list_page.dart';
import 'profil_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final tabAktif = 0.obs;

  @override
  Widget build(BuildContext context) => Obx(bangunHalaman);

  Widget bangunHalaman() {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: tabAktif.value,
          children: [BerandaPage(), const FilmListPage(), const ProfilPage()],
        ),
      ),
      floatingActionButton: tabAktif.value == 1
          ? FloatingActionButton(
              tooltip: 'Tambah Review',
              onPressed: () => FilmEditPage.buka(context),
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
            label: 'Review Film',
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
