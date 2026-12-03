import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/film.dart';

class DialogTambahFilm extends StatelessWidget {
  const DialogTambahFilm({super.key});

  @override
  Widget build(BuildContext context) {
    return FormFilm(
      tataLetak: (isian, aksi) => AlertDialog(
        title: const Text('Tambah Film'),
        scrollable: true,
        content: isian,
        actions: aksi,
      ),
    );
  }
}

class FormFilm extends StatefulWidget {
  const FormFilm({super.key, this.film, required this.tataLetak});

  final Film? film;
  final Widget Function(Widget isian, List<Widget> aksi) tataLetak;

  @override
  State<FormFilm> createState() => _FormFilmState();
}

class _FormFilmState extends State<FormFilm> {
  final kunciForm = GlobalKey<FormState>();
  late final pengendaliJudul = TextEditingController(text: widget.film?.judul);
  late final pengendaliCatatan = TextEditingController(
    text: widget.film?.catatan,
  );
  late final genre = (widget.film?.genre ?? FilmGenres.action).obs;
  late final rating = (widget.film?.rating ?? 5.0).obs;
  late final tanggalTonton =
      (widget.film?.tglTonton ?? DateUtils.dateOnly(DateTime.now())).obs;
  bool sedangMenutup = false;

  @override
  void dispose() {
    pengendaliJudul.dispose();
    pengendaliCatatan.dispose();
    super.dispose();
  }

  Future<void> pilihTanggal() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate: tanggalTonton.value,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Pilih tanggal tonton',
      cancelText: 'BATAL',
      confirmText: 'PILIH',
    );
    if (!mounted || tanggal == null) return;

    tanggalTonton.value = tanggal;
  }

  Future<void> tutupForm([Film? film]) async {
    if (sedangMenutup) return;
    sedangMenutup = true;
    if (Get.isSnackbarOpen) {
      await Get.closeCurrentSnackbar();
      // Beri waktu antrean GetX untuk melepas snackbar yang sudah ditutup.
      await Future<void>.delayed(Duration.zero);
    }
    if (!mounted) return;

    sedangMenutup = false;
    if (ModalRoute.of(context)?.isCurrent == true) {
      Get.back<Film>(result: film);
    }
  }

  void simpan() {
    if (!kunciForm.currentState!.validate()) {
      if (!Get.isSnackbarOpen) {
        Get.snackbar(
          'Judul tidak valid',
          'Judul minimal 2 karakter.',
          backgroundColor: Colors.red.shade800,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
      return;
    }
    final filmLama = widget.film;
    tutupForm(
      Film(
        id: filmLama?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        judul: pengendaliJudul.text.trim(),
        genre: genre.value,
        rating: rating.value,
        tglTonton: tanggalTonton.value,
        catatan: pengendaliCatatan.text.trim(),
        posterPath: filmLama?.posterPath,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Obx(bangunForm);

  Widget bangunForm() {
    final teksTanggal = MaterialLocalizations.of(context)
        .formatMediumDate(tanggalTonton.value);

    return widget.tataLetak(
      Form(
        key: kunciForm,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: pengendaliJudul,
              decoration: const InputDecoration(labelText: 'Judul'),
              textInputAction: TextInputAction.next,
              validator: (nilai) {
                if ((nilai?.trim().characters.length ?? 0) < 2) {
                  return 'Judul minimal 2 karakter.';
                }
                return null;
              },
            ),
            TextField(
              controller: pengendaliCatatan,
              decoration: const InputDecoration(labelText: 'Catatan'),
              maxLines: 3,
            ),
            DropdownButtonFormField<FilmGenres>(
              initialValue: genre.value,
              decoration: const InputDecoration(labelText: 'Genre'),
              items: [
                for (final pilihan in FilmGenres.values)
                  DropdownMenuItem(value: pilihan, child: Text(pilihan.label)),
              ],
              onChanged: (pilihan) {
                if (pilihan != null) genre.value = pilihan;
              },
            ),
            const SizedBox(height: 16),
            Text('Rating: ${rating.value.toStringAsFixed(1)}'),
            Slider(
              value: rating.value,
              max: 10,
              divisions: 20,
              label: rating.value.toStringAsFixed(1),
              onChanged: (nilai) => rating.value = nilai,
            ),
            OutlinedButton.icon(
              onPressed: pilihTanggal,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('Tanggal Tonton: $teksTanggal'),
            ),
          ],
        ),
      ),
      [
        TextButton(onPressed: () => tutupForm(), child: const Text('BATAL')),
        FilledButton(
          onPressed: simpan,
          child: Text(widget.film == null ? 'SIMPAN' : 'PERBARUI'),
        ),
      ],
    );
  }
}
