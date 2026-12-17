import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/presentation/status_pill.dart';

/// Pemetaan status order aktif ke label + varian pill — satu titik
/// pemetaan untuk modul ini (pola `history_status`, redesign-04).
/// Status tak dikenal (termasuk kosong) mendapat label terlokalisasi,
/// bukan string mentah server.
///
/// Varian pill memakai warna semantik `AppSemanticColors` lewat
/// `StatusPill`: lunas → success, menunggu bayar → warning,
/// tak dikenal → neutral.
class OrderActiveStatusPresentation {
  const OrderActiveStatusPresentation({
    required this.label,
    required this.icon,
    required this.pillVariant,
  });

  final String label;
  final IconData icon;
  final StatusPillVariant pillVariant;
}

OrderActiveStatusPresentation orderActiveStatusPresentation(
  String status,
  AppLocalizations l10n,
) {
  return switch (status.toLowerCase()) {
    'paid' => OrderActiveStatusPresentation(
      label: l10n.orderActiveStatusPaid,
      icon: Icons.check_circle,
      pillVariant: StatusPillVariant.success,
    ),
    'pending' => OrderActiveStatusPresentation(
      label: l10n.orderActiveStatusPending,
      icon: Icons.schedule,
      pillVariant: StatusPillVariant.warning,
    ),
    'expired' => OrderActiveStatusPresentation(
      label: l10n.orderActiveStatusExpired,
      icon: Icons.timer_off,
      pillVariant: StatusPillVariant.error,
    ),
    'refunded' => OrderActiveStatusPresentation(
      label: l10n.orderActiveStatusRefunded,
      icon: Icons.undo,
      pillVariant: StatusPillVariant.neutral,
    ),
    _ => OrderActiveStatusPresentation(
      label: l10n.orderActiveStatusUnknown,
      // Bukan jam "menunggu bayar" — status tak dikenal memakai ikon bantu,
      // mengikuti pola ikon unknown di modul lain.
      icon: Icons.help_outline,
      pillVariant: StatusPillVariant.neutral,
    ),
  };
}
