import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/film.dart';
import '../widgets/dialog_tambah_film.dart';

class FilmEditPage extends StatelessWidget {
  const FilmEditPage({super.key, this.film});

  final Film? film;

  static Future<bool> buka(BuildContext context, [Film? film]) async {
    if (Get.isSnackbarOpen) await Get.closeCurrentSnackbar();
    if (!context.mounted) return false;
    final hasil = await showModalBottomSheet<Film>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      enableDrag: false,
      isDismissible: false,
      builder: (_) => FilmEditPage(film: film),
    );
    if (hasil == null || !context.mounted) return false;
    if (film != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perubahan review disimpan.')),
      );
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: FormFilm(
          film: film,
          tataLetak: (isian, aksi) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                film == null ? 'Tambah Review' : 'Edit Review',
                style: Theme.of(context).textTheme.titleLarge,
              ),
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
