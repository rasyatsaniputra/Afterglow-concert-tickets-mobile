import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/presentation/status_pill.dart';
import '../data/history_models.dart';

/// Tampilan status order yang dipakai bersama kartu daftar dan detail agar
/// pemetaan status tidak diduplikasi di dua layar. Varian pill (redesign-03)
/// memakai warna semantik `AppSemanticColors` lewat `StatusPill`: lunas →
/// success, menunggu bayar → warning, batal/kedaluwarsa → error,
/// dana kembali & tak dikenal → neutral.
class HistoryStatusPresentation {
  const HistoryStatusPresentation({
    required this.label,
    required this.icon,
    required this.pillVariant,
  });

  final String label;
  final IconData icon;
  final StatusPillVariant pillVariant;
}

HistoryStatusPresentation historyStatusPresentation(
  String status,
  AppLocalizations l10n,
) {
  return switch (status.toLowerCase()) {
    'paid' => HistoryStatusPresentation(
      label: l10n.historyStatusPaid,
      icon: Icons.check_circle,
      pillVariant: StatusPillVariant.success,
    ),
    'pending' => HistoryStatusPresentation(
      label: l10n.historyStatusPending,
      icon: Icons.schedule,
      pillVariant: StatusPillVariant.warning,
    ),
    'cancelled' => HistoryStatusPresentation(
      label: l10n.historyStatusCancelled,
      icon: Icons.cancel_outlined,
      pillVariant: StatusPillVariant.error,
    ),
    'expired' => HistoryStatusPresentation(
      label: l10n.historyStatusExpired,
      icon: Icons.timer_off_outlined,
      pillVariant: StatusPillVariant.error,
    ),
    'refunded' => HistoryStatusPresentation(
      label: l10n.historyStatusRefunded,
      icon: Icons.account_balance_wallet_outlined,
      pillVariant: StatusPillVariant.neutral,
    ),
    _ => HistoryStatusPresentation(
      label: l10n.historyStatusUnknown,
      icon: Icons.receipt_long_outlined,
      pillVariant: StatusPillVariant.neutral,
    ),
  };
}

/// Tampilan badge refund: menunggu diproses (warning) vs selesai (success)
/// sengaja dibedakan jelas lewat varian pill ThemeExtension (issue 14,
/// redesign-03).
class RefundStatusPresentation {
  const RefundStatusPresentation({
    required this.label,
    required this.icon,
    required this.pillVariant,
  });

  final String label;
  final IconData icon;
  final StatusPillVariant pillVariant;
}

RefundStatusPresentation refundStatusPresentation(
  RefundStage stage,
  AppLocalizations l10n,
) {
  return switch (stage) {
    RefundStage.pending => RefundStatusPresentation(
      label: l10n.refundStatusPending,
      icon: Icons.hourglass_top,
      pillVariant: StatusPillVariant.warning,
    ),
    RefundStage.completed => RefundStatusPresentation(
      label: l10n.refundStatusCompleted,
      icon: Icons.check_circle,
      pillVariant: StatusPillVariant.success,
    ),
    RefundStage.unknown => RefundStatusPresentation(
      label: l10n.refundStatusUnknown,
      icon: Icons.help_outline,
      pillVariant: StatusPillVariant.neutral,
    ),
  };
}
