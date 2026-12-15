import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_theme.dart';

/// Pemetaan status order aktif ke label + aksen — satu titik pemetaan untuk
/// modul ini (pola `history_status`). Status tak dikenal (termasuk kosong)
/// mendapat label terlokalisasi, bukan string mentah server.
class OrderActiveStatusPresentation {
  const OrderActiveStatusPresentation({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;
}

OrderActiveStatusPresentation orderActiveStatusPresentation(
  String status,
  AppLocalizations l10n,
  ThemeData theme,
) {
  final semantic = theme.extension<AppSemanticColors>()!;
  return switch (status.toLowerCase()) {
    // Lunas beraksen success, menunggu bayar warning, lainnya netral
    // metadata — token semantic branding-03.
    'paid' => OrderActiveStatusPresentation(
      label: l10n.orderActiveStatusPaid,
      icon: Icons.check_circle,
      color: semantic.success,
    ),
    'pending' => OrderActiveStatusPresentation(
      label: l10n.orderActiveStatusPending,
      icon: Icons.schedule,
      color: semantic.warning,
    ),
    _ => OrderActiveStatusPresentation(
      label: l10n.orderActiveStatusUnknown,
      // Bukan jam "menunggu bayar" — status tak dikenal memakai ikon bantu,
      // mengikuti pola ikon unknown di modul lain.
      icon: Icons.help_outline,
      color: theme.colorScheme.onSurfaceVariant,
    ),
  };
}
