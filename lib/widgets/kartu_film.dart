import 'package:flutter/material.dart';

class KartuFilm extends StatelessWidget {
  const KartuFilm({
    super.key,
    required this.judul,
    required this.rating,
    required this.catatan,
    required this.milikSaya,
    this.genre,
    this.pengulas,
    this.tempat,
    this.statusPublikasi,
    this.adaSalinanPublik = false,
    this.menu,
    this.onKetuk,
    this.lihatPeta,
  });

  final String judul, catatan;
  final double rating;
  final bool milikSaya, adaSalinanPublik;
  final String? genre, pengulas, tempat, statusPublikasi;
  final Widget? menu;
  final VoidCallback? onKetuk, lihatPeta;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;
    final keterangan = tema.textTheme.labelMedium?.copyWith(
      color: warna.onSurfaceVariant,
    );
    final skor = rating.toStringAsFixed(1);

    return Card.outlined(
      margin: const EdgeInsets.only(bottom: 12),
      color: warna.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: warna.outlineVariant),
      ),
      child: InkWell(
        onTap: onKetuk,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          judul,
                          style: tema.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Semantics(
                              label: 'Rating $skor dari 10',
                              excludeSemantics: true,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: warna.surfaceContainerHigh,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  child: Text.rich(
                                    TextSpan(
                                      children: [
                                        const WidgetSpan(
                                          alignment:
                                              PlaceholderAlignment.middle,
                                          child: Icon(
                                            Icons.star_rounded,
                                            size: 14,
                                          ),
                                        ),
                                        TextSpan(text: ' $skor/10'),
                                      ],
                                    ),
                                    style: tema.textTheme.labelMedium,
                                  ),
                                ),
                              ),
                            ),
                            if (genre case final nilai?)
                              Text(nilai, style: keterangan),
                            if (pengulas case final nama?)
                              Text(nama, style: keterangan),
                          ],
                        ),
                      ],
                    ),
                  ),
                  ?menu,
                ],
              ),
              if (catatan.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 14),
                  padding: const EdgeInsetsDirectional.only(start: 12),
                  decoration: BoxDecoration(
                    border: BorderDirectional(
                      start: BorderSide(color: warna.outlineVariant, width: 2),
                    ),
                  ),
                  child: Text(catatan, style: tema.textTheme.bodyMedium),
                ),
              if (milikSaya || tempat != null || statusPublikasi != null) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (milikSaya) Text('Ulasan Anda', style: keterangan),
                    if (adaSalinanPublik)
                      Tooltip(
                        message: 'Salinan publik tersedia',
                        child: Icon(
                          Icons.link_rounded,
                          color: warna.onSurfaceVariant,
                          size: 18,
                        ),
                      ),
                    if (statusPublikasi case final status?)
                      Text(status, style: keterangan),
                    if (tempat case final lokasi?)
                      Text(lokasi, style: keterangan),
                  ],
                ),
              ],
              if (lihatPeta case final buka?)
                TextButton.icon(
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('Lihat bioskop di peta'),
                  onPressed: buka,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
