import 'package:flutter/material.dart';

import '../models/film.dart';

class ChipFilter extends StatelessWidget {
  const ChipFilter({
    super.key,
    required this.genre,
    required this.aktif,
    required this.onPilih,
  });

  final FilmGenres? genre;
  final bool aktif;
  final VoidCallback onPilih;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(genre?.label ?? 'Semua'),
      selected: aktif,
      onSelected: (_) => onPilih(),
    );
  }
}
