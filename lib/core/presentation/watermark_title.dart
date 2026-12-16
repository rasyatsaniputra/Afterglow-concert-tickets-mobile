import 'package:flutter/material.dart';

/// Judul watermark dekoratif gaya web ("TOUR 2026") di belakang judul
/// layar (redesign-01). Murni dekorasi: `excludeSemantics`, bukan teks UI
/// sehingga tidak lewat ARB. `FittedBox` + `ClipRect` memastikan ia tidak
/// pernah melebar melewati bounds induknya.
class WatermarkTitle extends StatelessWidget {
  const WatermarkTitle(
    this.text, {
    this.fontSize = 56,
    this.opacity = 0.08,
    super.key,
  });

  final String text;
  final double fontSize;

  /// Opasitas tinta `onSurface` untuk teks hantu.
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ExcludeSemantics(
      child: ClipRect(
        child: FittedBox(
          fit: BoxFit.contain,
          alignment: Alignment.centerRight,
          child: Text(
            text,
            maxLines: 1,
            softWrap: false,
            style: theme.textTheme.displayLarge?.copyWith(
              fontSize: fontSize,
              color: theme.colorScheme.onSurface.withValues(alpha: opacity),
            ),
          ),
        ),
      ),
    );
  }
}
