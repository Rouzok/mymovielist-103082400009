import 'package:flutter/material.dart';

import '../models/film.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: tabAktif,
          children: [
            BerandaPage(daftarFilm: widget.daftarFilm),
            FilmListPage(daftarFilm: widget.daftarFilm),
            const ProfilPage(),
          ],
        ),
      ),
      floatingActionButton: tabAktif == 1
          ? const FloatingActionButton(
              tooltip: 'Tambah film',
              onPressed: null,
              child: Icon(Icons.add),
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
