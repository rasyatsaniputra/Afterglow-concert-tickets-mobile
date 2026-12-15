import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/l10n/locale_provider.dart';

import '../../support/eticket_fixtures.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

/// Alur layar e-tiket (tiket 11 + 12) lewat seam HTTP:
/// daftar tiket, detail + QR, fullscreen QR, transfer owner (sukses & gagal).
void main() {
  testWidgets('daftar tiket: tampil event, kode, dan status aktif', (tester) async {
    final adapter = FakeHttpAdapter(200, ticketListResponse());

    await pumpAfterglowApp(tester, adapter: adapter, location: '/tickets');

    expect(find.text('Tiket saya'), findsOneWidget);
    expect(find.byKey(const Key('ticketCode_TKT-0123456789ABCDEF01234567')), findsOneWidget);
    expect(find.text('Soundtix Fest 2026: The Grand Stage'), findsWidgets);
    expect(find.text('Aktif'), findsWidgets);
  });

  testWidgets('daftar tiket kosong: pesan + CTA katalog', (tester) async {
    final adapter = FakeHttpAdapter(200, ticketListEmptyResponse());

    await pumpAfterglowApp(tester, adapter: adapter, location: '/tickets');

    expect(find.text('Belum ada tiket'), findsOneWidget);
    expect(find.byKey(const Key('ticketsExploreButton')), findsOneWidget);
  });

  testWidgets('detail tiket: info lengkap + QR tampil', (tester) async {
    final adapter = FakeHttpAdapter(200, ticketDetailResponse());

    await pumpAfterglowApp(
      tester,
      adapter: adapter,
      location: '/tickets/detail/TKT-0123456789ABCDEF01234567',
    );

    expect(find.text('Detail tiket'), findsOneWidget);
    expect(find.byKey(const Key('ticketDetailQr')), findsOneWidget);
    expect(find.text('VIP Front Row'), findsOneWidget);
    // Kartu tiket mockup lebih tinggi — kode tiket di bawahnya, scroll dulu.
    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ticketDetailCode')), findsOneWidget);
    expect(find.text('TKT-0123456789ABCDEF01234567'), findsWidgets);
    // Scroll to reveal owner and payload that are lower in ListView
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ticketDetailOwner')), findsOneWidget);
    expect(find.text('Budi Santoso'), findsWidgets);
    // QR payload visible (for debugging)
    expect(find.byKey(const Key('ticketDetailQrPayload')), findsOneWidget);
    expect(find.textContaining('1a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d'), findsWidgets);
  });

  testWidgets('detail tiket: QR dapat diperbesar fullscreen', (tester) async {
    final adapter = FakeHttpAdapter(200, ticketDetailResponse());

    await pumpAfterglowApp(
      tester,
      adapter: adapter,
      location: '/tickets/detail/TKT-0123456789ABCDEF01234567',
    );

    await tester.tap(find.byKey(const Key('ticketDetailExpandQrButton')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ticketDetailQrFullscreen')), findsOneWidget);
    expect(find.text('QR tiket'), findsOneWidget);
  });

  testWidgets('transfer tiket: form → sukses memperbarui pemegang', (tester) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, ticketDetailResponse()),
      FakeResponse(200, ticketTransferResponse(newOwner: 'Ahmad Dahlan')),
      FakeResponse(200, ticketDetailResponse(eticketDetailJson(ownerName: 'Ahmad Dahlan'))),
    ]);

    await pumpAfterglowApp(
      tester,
      adapter: adapter,
      location: '/tickets/detail/TKT-0123456789ABCDEF01234567',
    );

    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ticketDetailTransferButton')));
    await tester.pumpAndSettle();

    expect(find.text('Ubah nama pemegang tiket'), findsOneWidget);
    expect(find.byKey(const Key('ticketTransferNameField')), findsOneWidget);

    // Clear existing and type new name
    await tester.enterText(find.byKey(const Key('ticketTransferNameField')), 'Ahmad Dahlan');
    await tester.pump();

    await tester.tap(find.byKey(const Key('ticketTransferSubmitButton')));
    await tester.pumpAndSettle();

    // After success, new owner visible and snackbar
    expect(find.text('Ahmad Dahlan'), findsWidgets);
    expect(find.text('Pemegang tiket diperbarui.'), findsOneWidget);
  });

  testWidgets('transfer tiket: error target tidak valid → pesan jelas', (tester) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, ticketDetailResponse()),
      FakeResponse(
        400,
        ticketErrorResponse('Nama pemegang tidak valid', code: 'INVALID_OWNER'),
      ),
    ]);

    await pumpAfterglowApp(
      tester,
      adapter: adapter,
      location: '/tickets/detail/TKT-0123456789ABCDEF01234567',
    );

    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ticketDetailTransferButton')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('ticketTransferNameField')), 'Ahmad Dahlan');
    await tester.pump();

    await tester.tap(find.byKey(const Key('ticketTransferSubmitButton')));
    await tester.pumpAndSettle();

    // Error message from server visible
    expect(find.text('Nama pemegang tidak valid'), findsOneWidget);
  });

  testWidgets('daftar tiket: tap kartu → navigasi ke detail', (tester) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, ticketListResponse()),
      FakeResponse(200, ticketDetailResponse()),
    ]);

    await pumpAfterglowApp(tester, adapter: adapter, location: '/tickets');

    // Tap first ticket card (find card text)
    await tester.tap(find.text('Soundtix Fest 2026: The Grand Stage').first);
    await tester.pumpAndSettle();

    expect(find.text('Detail tiket'), findsOneWidget);
    expect(find.byKey(const Key('ticketDetailQr')), findsOneWidget);
  });

  group('Status tiket terlokalisasi konsisten (tiket 03 audit)', () {
    testWidgets('daftar: used & cancelled pakai label lokal, tanpa string mentah', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(
        200,
        ticketListResponse([
          eticketSummaryJson(ticketCode: 'TKT-USED', status: 'used'),
          eticketSummaryJson(ticketCode: 'TKT-CANCEL', status: 'cancelled'),
        ]),
      );

      await pumpAfterglowApp(tester, adapter: adapter, location: '/tickets');

      expect(find.text('Sudah dipakai'), findsOneWidget);
      expect(find.text('Dibatalkan'), findsOneWidget);
      expect(find.textContaining('used'), findsNothing);
      expect(find.textContaining('cancelled'), findsNothing);
    });

    testWidgets('daftar: status tak dikenal memakai label lokal, bukan raw', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(
        200,
        ticketListResponse([
          eticketSummaryJson(ticketCode: 'TKT-WEIRD', status: 'checked_in'),
        ]),
      );

      await pumpAfterglowApp(tester, adapter: adapter, location: '/tickets');

      expect(find.text('Status tidak diketahui'), findsOneWidget);
      expect(find.textContaining('checked_in'), findsNothing);
    });

    testWidgets('detail tiket used: pesan khusus + status label lokal', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(
        200,
        ticketDetailResponse(eticketDetailJson(status: 'used')),
      );

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: '/tickets/detail/TKT-0123456789ABCDEF01234567',
      );

      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();

      expect(find.text('Sudah dipakai'), findsWidgets);
      // Pesan khusus "sudah dipakai", bukan hint umum transfer nonaktif.
      expect(
        find.byKey(const Key('ticketDetailInactiveHint')),
        findsOneWidget,
      );
      expect(
        find.text('Tiket ini sudah terpakai sehingga tidak dapat dialihkan.'),
        findsOneWidget,
      );
      expect(
        find.text('Tiket yang sudah dipakai/dibatalkan tidak dapat dialihkan.'),
        findsNothing,
      );
      expect(
        tester
            .widget<OutlinedButton>(
              find.byKey(const Key('ticketDetailTransferButton')),
            )
            .onPressed,
        isNull,
      );
    });

    testWidgets('detail tiket cancelled: hint umum, label lokal', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(
        200,
        ticketDetailResponse(eticketDetailJson(status: 'cancelled')),
      );

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: '/tickets/detail/TKT-0123456789ABCDEF01234567',
      );

      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();

      expect(find.text('Dibatalkan'), findsWidgets);
      expect(
        find.text('Tiket yang sudah dipakai/dibatalkan tidak dapat dialihkan.'),
        findsOneWidget,
      );
      expect(
        find.text('Tiket ini sudah terpakai sehingga tidak dapat dialihkan.'),
        findsNothing,
      );
    });

    testWidgets('detail tiket used dalam English: pesan ikut terjemahan', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(
        200,
        ticketDetailResponse(eticketDetailJson(status: 'used')),
      );

      final container = await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: '/tickets/detail/TKT-0123456789ABCDEF01234567',
      );

      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      await container.read(localeControllerProvider.notifier).setLocale(
        const Locale('en'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Used'), findsWidgets);
      expect(
        find.text(
          'This ticket has already been used, so it cannot be transferred.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('detail tiket status tak dikenal: label lokal, bukan raw', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(
        200,
        ticketDetailResponse(eticketDetailJson(status: 'checked_in')),
      );

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: '/tickets/detail/TKT-0123456789ABCDEF01234567',
      );

      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();

      expect(find.text('Status tidak diketahui'), findsWidgets);
      expect(find.textContaining('checked_in'), findsNothing);
    });

    testWidgets('cancelled & status tak dikenal dalam English (daftar)', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(
        200,
        ticketListResponse([
          eticketSummaryJson(ticketCode: 'TKT-CANCEL', status: 'cancelled'),
          eticketSummaryJson(ticketCode: 'TKT-WEIRD', status: 'checked_in'),
        ]),
      );

      final container = await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: '/tickets',
      );
      await container
          .read(localeControllerProvider.notifier)
          .setLocale(const Locale('en'));
      await tester.pumpAndSettle();

      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.text('Unknown status'), findsOneWidget);
      expect(find.text('Dibatalkan'), findsNothing);
      expect(find.text('Status tidak diketahui'), findsNothing);
    });

    testWidgets('detail cancelled & tak dikenal dalam English', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(
        200,
        ticketDetailResponse(eticketDetailJson(status: 'cancelled')),
      );

      final container = await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: '/tickets/detail/TKT-0123456789ABCDEF01234567',
      );
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      await container
          .read(localeControllerProvider.notifier)
          .setLocale(const Locale('en'));
      await tester.pumpAndSettle();

      expect(find.text('Cancelled'), findsWidgets);
      expect(
        find.text('Used or cancelled tickets cannot be transferred.'),
        findsOneWidget,
      );
      expect(
        find.text('Tiket yang sudah dipakai/dibatalkan tidak dapat dialihkan.'),
        findsNothing,
      );
    });
  });
}
