import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Varian warna pil status (redesign-01). Pasangan latar/teks selalu dari
/// role tema atau warna semantik `AppSemanticColors`, bukan hex literal.
enum StatusPillVariant { primary, secondary, success, warning, error, neutral }

/// Pil label kecil untuk status/badge (genre, ketersediaan, status order)
/// di seluruh layar. Bentuk sama dengan badge katalog yang sudah ada;
/// varian menentukan pasangan warnanya.
class StatusPill extends StatelessWidget {
  const StatusPill({
    required this.label,
    this.variant = StatusPillVariant.neutral,
    this.icon,
    super.key,
  });

  final String label;
  final StatusPillVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<AppSemanticColors>()!;
    final success = semantic.success;
    final warning = semantic.warning;

    final (background, foreground) = switch (variant) {
      StatusPillVariant.primary => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      StatusPillVariant.secondary => (scheme.secondary, scheme.onSecondary),
      StatusPillVariant.success => (success.withValues(alpha: 0.16), success),
      StatusPillVariant.warning => (warning.withValues(alpha: 0.18), warning),
      StatusPillVariant.error => (
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
      StatusPillVariant.neutral => (
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
