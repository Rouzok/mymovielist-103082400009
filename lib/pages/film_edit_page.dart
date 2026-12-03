import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../widgets/dialog_tambah_film.dart';

class FilmEditPage extends StatelessWidget {
  const FilmEditPage({super.key, required this.idFilm});

  final String idFilm;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Film')),
      body: SafeArea(
        child: Obx(() {
          final film = c.daftarFilm.firstWhereOrNull(
            (film) => film.id == idFilm,
          );
          if (film == null) {
            return const Center(child: Text('Film tidak ditemukan.'));
          }
          return FormFilm(
            film: film,
            tataLetak: (isian, aksi) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                isian,
                const SizedBox(height: 16),
                OverflowBar(
                  alignment: MainAxisAlignment.end,
                  spacing: 8,
                  children: aksi,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
