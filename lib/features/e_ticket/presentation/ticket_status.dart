import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/presentation/status_pill.dart';

/// Segmen daftar tiket (redesign-02, Q22 grilling bagian-04): tiga tab —
/// siap masuk (`active`), sudah dipakai (`used`), dibatalkan
/// (`cancelled` + `refunded` digabung).
enum TicketSegment { ready, used, cancelled }

/// Pemetaan status tiket ke label terlokalisasi, varian pill, dan segmen
/// daftar — SATU titik pemetaan untuk seluruh layar modul e-tiket (daftar
/// & detail), mengikuti pola `history_status`. Status tak dikenal
/// (termasuk kosong) mendapat label lokal, bukan string mentah server.
///
/// Varian pill memakai warna ThemeExtension `AppSemanticColors`
/// (success/warning) dan role error/neutral: active→success (hijau, rujukan
/// web "TIKET AKTIF // SIAP MASUK"), used→warning, cancelled→error,
/// refunded & tak dikenal→neutral.
///
/// Status tak dikenal tidak punya pasangan di segmen terminal mana pun,
/// jadi jatuh ke segmen pertama ([TicketSegment.ready]) supaya tiketnya
/// tetap terlihat di tab awal dengan pill netral, bukan hilang dari semua
/// segmen. Status API yang terdokumentasikan hanya
/// active/used/cancelled/refunded, jadi cabang ini murni defensif terhadap
/// status masa depan.
typedef TicketStatusView = ({
  String label,
  StatusPillVariant pillVariant,
  TicketSegment segment,
});

TicketStatusView ticketStatusView(String status, AppLocalizations l10n) =>
    switch (status.toLowerCase()) {
      'active' => (
        label: l10n.ticketsStatusActive,
        pillVariant: StatusPillVariant.success,
        segment: TicketSegment.ready,
      ),
      'used' => (
        label: l10n.ticketsStatusUsed,
        pillVariant: StatusPillVariant.warning,
        segment: TicketSegment.used,
      ),
      'cancelled' => (
        label: l10n.ticketsStatusCancelled,
        pillVariant: StatusPillVariant.error,
        segment: TicketSegment.cancelled,
      ),
      'refunded' => (
        label: l10n.ticketsStatusRefunded,
        pillVariant: StatusPillVariant.neutral,
        segment: TicketSegment.cancelled,
      ),
      _ => (
        label: l10n.ticketsStatusUnknown,
        pillVariant: StatusPillVariant.neutral,
        segment: TicketSegment.ready,
      ),
    };

/// Label status tiket untuk layar yang hanya butuh teks (detail).
String ticketStatusLabel(String status, AppLocalizations l10n) =>
    ticketStatusView(status, l10n).label;
