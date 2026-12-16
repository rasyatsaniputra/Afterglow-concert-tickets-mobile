import 'package:flutter/material.dart';

/// Label eyebrow mono letterspaced di atas judul (redesign-01): teks selalu
/// huruf kapital, gaya dari role `labelSmall` tema (JetBrains Mono — lihat
/// `app_theme.dart`), warna bawaan Muted Gray sesuai aturan kontras
/// referensi web.
class EyebrowLabel extends StatelessWidget {
  const EyebrowLabel(this.text, {this.color, this.textAlign, super.key});

  final String text;

  /// Warna teks; default `onSurfaceVariant` tema.
  final Color? color;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      text.toUpperCase(),
      textAlign: textAlign,
      style: theme.textTheme.labelSmall?.copyWith(
        color: color ?? theme.colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.8,
      ),
    );
  }
}
