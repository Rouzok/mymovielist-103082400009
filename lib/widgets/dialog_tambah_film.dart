import 'package:flutter/material.dart';

import '../models/film.dart';

class DialogTambahFilm extends StatefulWidget {
  const DialogTambahFilm({super.key});

  @override
  State<DialogTambahFilm> createState() => _DialogTambahFilmState();
}

class _DialogTambahFilmState extends State<DialogTambahFilm> {
  final kunciForm = GlobalKey<FormState>();
  final pengendaliJudul = TextEditingController();
  final pengendaliCatatan = TextEditingController();
  FilmGenres genre = FilmGenres.action;
  double rating = 5.0;
  DateTime tanggalTonton = DateUtils.dateOnly(DateTime.now());

  @override
  void dispose() {
    pengendaliJudul.dispose();
    pengendaliCatatan.dispose();
    super.dispose();
  }

  Future<void> pilihTanggal() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate: tanggalTonton,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Pilih tanggal tonton',
      cancelText: 'BATAL',
      confirmText: 'PILIH',
    );
    if (!mounted || tanggal == null) return;

    setState(() => tanggalTonton = tanggal);
  }

  void simpan() {
    if (!kunciForm.currentState!.validate()) return;

    Navigator.of(context).pop(
      Film(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        judul: pengendaliJudul.text.trim(),
        genre: genre,
        rating: rating,
        tglTonton: tanggalTonton,
        catatan: pengendaliCatatan.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teksTanggal = MaterialLocalizations.of(context)
        .formatMediumDate(tanggalTonton);

    return AlertDialog(
      title: const Text('Tambah Film'),
      scrollable: true,
      content: Form(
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
              initialValue: genre,
              decoration: const InputDecoration(labelText: 'Genre'),
              items: [
                for (final pilihan in FilmGenres.values)
                  DropdownMenuItem(value: pilihan, child: Text(pilihan.label)),
              ],
              onChanged: (pilihan) {
                if (pilihan != null) setState(() => genre = pilihan);
              },
            ),
            const SizedBox(height: 16),
            Text('Rating: ${rating.toStringAsFixed(1)}'),
            Slider(
              value: rating,
              max: 10,
              divisions: 20,
              label: rating.toStringAsFixed(1),
              onChanged: (nilai) => setState(() => rating = nilai),
            ),
            OutlinedButton.icon(
              onPressed: pilihTanggal,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('Tanggal Tonton: $teksTanggal'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('BATAL'),
        ),
        FilledButton(onPressed: simpan, child: const Text('SIMPAN')),
      ],
    );
  }
}
