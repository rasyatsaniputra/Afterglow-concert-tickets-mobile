import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';

/// Pemetaan status tiket ke label terlokalisasi + aksen badge — SATU titik
/// pemetaan untuk seluruh layar modul e-tiket (daftar & detail), mengikuti
/// pola `history_status`. Status tak dikenal (termasuk kosong) mendapat
/// label lokal, bukan string mentah server, sama seperti modul riwayat.
enum TicketStatusTone {
  /// Aksen utama (tiket aktif).
  accent,

  /// Aksen error (tiket dibatalkan).
  error,

  /// Netral (dipakai/dikembalikan/tak dikenal).
  neutral,
}

/// View status tiket; `label` selalu aman ditampilkan pada kedua bahasa.
typedef TicketStatusView = ({String label, TicketStatusTone tone});

TicketStatusView ticketStatusView(String status, AppLocalizations l10n) =>
    switch (status.toLowerCase()) {
      'active' => (label: l10n.ticketsStatusActive, tone: TicketStatusTone.accent),
      'used' => (label: l10n.ticketsStatusUsed, tone: TicketStatusTone.neutral),
      'cancelled' => (
        label: l10n.ticketsStatusCancelled,
        tone: TicketStatusTone.error,
      ),
      'refunded' => (
        label: l10n.ticketsStatusRefunded,
        tone: TicketStatusTone.neutral,
      ),
      _ => (
        label: l10n.ticketsStatusUnknown,
        tone: TicketStatusTone.neutral,
      ),
    };

/// Label status tiket untuk layar yang hanya butuh teks (detail).
String ticketStatusLabel(String status, AppLocalizations l10n) =>
    ticketStatusView(status, l10n).label;

/// Warna aksen badge status; null berarti netral (ikut outline default layar).
Color? ticketStatusColor(TicketStatusTone tone, ThemeData theme) =>
    switch (tone) {
      TicketStatusTone.accent => theme.colorScheme.primary,
      TicketStatusTone.error => theme.colorScheme.error,
      TicketStatusTone.neutral => null,
    };
