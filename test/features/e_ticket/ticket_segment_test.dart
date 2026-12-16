import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/l10n/generated/app_localizations.dart';
import 'package:afterglow_mobile/core/presentation/status_pill.dart';
import 'package:afterglow_mobile/features/e_ticket/presentation/ticket_status.dart';

/// Pemetaan status mentah API → segmen TabBar daftar tiket (redesign-02,
/// Q22) sekaligus varian pill, dari satu titik pemetaan `ticketStatusView`.
void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  TicketStatusView view(String status) => ticketStatusView(status, l10n);

  group('ticketStatusView: segmen', () {
    test('active masuk Siap Masuk', () {
      expect(view('active').segment, TicketSegment.ready);
    });

    test('used masuk segmen Sudah Dipakai', () {
      expect(view('used').segment, TicketSegment.used);
    });

    test('cancelled dan refunded digabung ke Dibatalkan', () {
      expect(view('cancelled').segment, TicketSegment.cancelled);
      expect(view('refunded').segment, TicketSegment.cancelled);
    });

    test('tidak peka huruf besar/kecil', () {
      expect(view('ACTIVE').segment, TicketSegment.ready);
      expect(view('Used').segment, TicketSegment.used);
      expect(view('CANCELLED').segment, TicketSegment.cancelled);
      expect(view('Refunded').segment, TicketSegment.cancelled);
    });

    test('status tak dikenal/kosong jatuh ke segmen pertama (defensif)', () {
      expect(view('checked_in').segment, TicketSegment.ready);
      expect(view('').segment, TicketSegment.ready);
    });
  });

  group('ticketStatusView: varian pill', () {
    test('active success, used warning, cancelled error, sisanya neutral', () {
      expect(view('active').pillVariant, StatusPillVariant.success);
      expect(view('used').pillVariant, StatusPillVariant.warning);
      expect(view('cancelled').pillVariant, StatusPillVariant.error);
      expect(view('refunded').pillVariant, StatusPillVariant.neutral);
      expect(view('checked_in').pillVariant, StatusPillVariant.neutral);
    });

    test('label tak dikenal lokal, bukan string mentah', () {
      expect(view('checked_in').label, l10n.ticketsStatusUnknown);
      expect(view('').label, l10n.ticketsStatusUnknown);
    });
  });
}
