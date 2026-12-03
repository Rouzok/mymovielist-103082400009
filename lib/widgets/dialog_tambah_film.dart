import 'package:flutter/material.dart';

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
  late FilmGenres genre = widget.film?.genre ?? FilmGenres.action;
  late double rating = widget.film?.rating ?? 5.0;
  late DateTime tanggalTonton =
      widget.film?.tglTonton ?? DateUtils.dateOnly(DateTime.now());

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

    final filmLama = widget.film;
    Navigator.of(context).pop(
      Film(
        id: filmLama?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        judul: pengendaliJudul.text.trim(),
        genre: genre,
        rating: rating,
        tglTonton: tanggalTonton,
        catatan: pengendaliCatatan.text.trim(),
        posterPath: filmLama?.posterPath,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teksTanggal = MaterialLocalizations.of(context)
        .formatMediumDate(tanggalTonton);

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
      [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('BATAL'),
        ),
        FilledButton(
          onPressed: simpan,
          child: Text(widget.film == null ? 'SIMPAN' : 'PERBARUI'),
        ),
      ],
    );
  }
}
