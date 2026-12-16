import 'package:flutter/material.dart';

import '../config/app_config.dart';

/// Poster event dengan placeholder gradien saat URL kosong/gagal dimuat.
/// Dipakai kartu katalog (tiket 06), halaman detail event (tiket 07), dan
/// kartu pass daftar tiket (redesign-02) — komponen lintas-fitur, karena
/// itu tinggal di `core/presentation`.
class EventPoster extends StatelessWidget {
  const EventPoster({required this.posterUrl, this.iconSize = 36, super.key});

  final String? posterUrl;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final placeholder = _PosterPlaceholder(iconSize: iconSize);
    final url = posterUrl?.trim();
    if (url == null || url.isEmpty) return placeholder;

    return Image.network(
      AppConfig.mediaUrl(url),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => placeholder,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : placeholder,
    );
  }
}

class _PosterPlaceholder extends StatelessWidget {
  const _PosterPlaceholder({required this.iconSize});

  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primaryContainer,
            theme.colorScheme.secondaryContainer,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.music_note,
          size: iconSize,
          color: theme.colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}
