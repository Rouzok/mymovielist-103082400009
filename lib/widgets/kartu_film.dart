import 'package:flutter/material.dart';

import '../models/film.dart';

class KartuFilm extends StatelessWidget {
  const KartuFilm({
    super.key,
    required this.film,
    required this.onKetuk,
    required this.onTekanLama,
    required this.onKetukGanda,
  });

  final Film film;
  final VoidCallback onKetuk;
  final VoidCallback onTekanLama;
  final VoidCallback onKetukGanda;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onKetuk,
      onLongPress: onTekanLama,
      onDoubleTap: onKetukGanda,
      child: ListTile(
        leading: const Icon(Icons.movie_outlined),
        title: Text(film.judul),
        subtitle: Text(film.genre.label),
        trailing: Text(film.rating.toStringAsFixed(1)),
      ),
    );
  }
}
