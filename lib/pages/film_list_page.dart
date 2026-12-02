import 'package:flutter/material.dart';

import '../models/film.dart';

class FilmListPage extends StatefulWidget {
  const FilmListPage({super.key, required this.daftarFilm});

  final List<Film> daftarFilm;

  @override
  State<FilmListPage> createState() => _FilmListPageState();
}

class _FilmListPageState extends State<FilmListPage> {
  FilmGenres? genreAktif;

  @override
  Widget build(BuildContext context) {
    final filmTampil = widget.daftarFilm
        .where((film) => genreAktif == null || film.genre == genreAktif)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Daftar Film',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              for (final genre in <FilmGenres?>[null, ...FilmGenres.values])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(genre?.label ?? 'Semua'),
                    selected: genreAktif == genre,
                    onSelected: (_) => setState(() => genreAktif = genre),
                  ),
                ),
            ],
          ),
        ),
        if (filmTampil.isEmpty)
          const Expanded(child: Center(child: Text('Belum ada film.')))
        else
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 88),
              itemCount: filmTampil.length,
              itemBuilder: (context, indeks) {
                final film = filmTampil[indeks];
                return ListTile(
                  leading: const Icon(Icons.movie_outlined),
                  title: Text(film.judul),
                  subtitle: Text(film.genre.label),
                  trailing: Text(film.rating.toStringAsFixed(1)),
                );
              },
            ),
          ),
      ],
    );
  }
}
