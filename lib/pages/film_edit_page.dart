import 'package:flutter/material.dart';

import '../models/film.dart';
import '../widgets/dialog_tambah_film.dart';

class FilmEditPage extends StatelessWidget {
  const FilmEditPage({super.key, required this.film});

  final Film film;

  @override
  Widget build(BuildContext context) {
    return FormFilm(
      film: film,
      tataLetak: (isian, aksi) => Scaffold(
        appBar: AppBar(title: const Text('Edit Film')),
        body: SafeArea(
          child: ListView(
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
        ),
      ),
    );
  }
}
