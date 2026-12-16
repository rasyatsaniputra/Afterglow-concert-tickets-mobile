import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/theme/app_theme.dart';
import 'package:afterglow_mobile/features/order_active/presentation/order_active_controller.dart';
import 'package:afterglow_mobile/features/order_active/presentation/payment_countdown.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/order_active_fixtures.dart';
import '../../support/test_app.dart';

/// Countdown pembayaran order aktif (redesign-04, Q24): format murni,
/// ambang darurat <5 menit, dan widget yang tick per detik di atas jam
/// palsu (`package:clock` dikendalikan zona fake_async pada test widget).
void main() {
  group('formatPaymentRemaining', () {
    test('nol dan negatif dijepit ke 00:00', () {
      expect(formatPaymentRemaining(Duration.zero), '00:00');
      expect(
        formatPaymentRemaining(const Duration(seconds: -90)),
        '00:00',
      );
    });

    test('MM:SS dua digit per komponen', () {
      expect(
        formatPaymentRemaining(const Duration(minutes: 15)),
        '15:00',
      );
      expect(
        formatPaymentRemaining(const Duration(minutes: 4, seconds: 3)),
        '04:03',
      );
      expect(formatPaymentRemaining(const Duration(seconds: 59)), '00:59');
    });

    test('sub-detik dipotong ke bawah', () {
      expect(
        formatPaymentRemaining(
          const Duration(minutes: 4, seconds: 3, milliseconds: 900),
        ),
        '04:03',
      );
    });

    test('mencapai satu jam menjadi HH:MM:SS', () {
      expect(
        formatPaymentRemaining(const Duration(minutes: 65)),
        '01:05:00',
      );
      expect(
        formatPaymentRemaining(
          const Duration(hours: 1, minutes: 2, seconds: 3),
        ),
        '01:02:03',
      );
    });
  });

  group('paymentRemaining & paymentCountdownIsUrgent', () {
    final now = DateTime.utc(2026, 11, 28, 10);

    test('sisa dihitung dari tenggat absolut', () {
      expect(
        paymentRemaining(now.add(const Duration(minutes: 15)), now),
        const Duration(minutes: 15),
      );
      expect(
        paymentRemaining(now.subtract(const Duration(minutes: 1)), now),
        Duration.zero,
      );
    });

    test('darurat di bawah 5 menit; tepat 5:00 belum', () {
      expect(
        paymentCountdownIsUrgent(const Duration(minutes: 4, seconds: 59)),
        isTrue,
      );
      expect(
        paymentCountdownIsUrgent(const Duration(minutes: 5)),
        isFalse,
      );
      expect(paymentCountdownIsUrgent(Duration.zero), isTrue);
      expect(
        paymentCountdownIsUrgent(const Duration(minutes: 15)),
        isFalse,
      );
    });
  });

  Future<void> pumpCountdown(
    WidgetTester tester, {
    required DateTime expiresAt,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(
        body: PaymentCountdown(
          key: const Key('orderActiveCountdown'),
          expiresAt: expiresAt,
          label: 'Sisa waktu bayar',
        ),
      ),
    ),
  );

  Color countdownColor(WidgetTester tester) =>
      tester
          .widget<Text>(find.byKey(const Key('orderActiveCountdownText')))
          .style!
          .color!;

  testWidgets('fake clock: tick per detik mengurangi angka', (tester) async {
    await pumpCountdown(
      tester,
      expiresAt: clock.now().add(const Duration(minutes: 4, seconds: 3)),
    );
    await tester.pump();

    expect(find.text('04:03'), findsOneWidget);
    // Di bawah 5 menit: merah error (Q24).
    expect(countdownColor(tester), AppTheme.dark.colorScheme.error);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('04:02'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('04:00'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('fake clock: warning lalu merah saat melewati 5 menit', (
    tester,
  ) async {
    await pumpCountdown(
      tester,
      expiresAt: clock.now().add(
        const Duration(minutes: 5, seconds: 30),
      ),
    );
    await tester.pump();

    expect(find.text('05:30'), findsOneWidget);
    expect(
      countdownColor(tester),
      AppSemanticColors.dark.warning,
    );

    await tester.pump(const Duration(seconds: 31));
    expect(find.text('04:59'), findsOneWidget);
    expect(countdownColor(tester), AppTheme.dark.colorScheme.error);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('tenggat sudah lewat: 00:00 dan tidak tick', (tester) async {
    await pumpCountdown(
      tester,
      expiresAt: clock.now().subtract(const Duration(minutes: 1)),
    );
    await tester.pump();

    expect(find.text('00:00'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    expect(find.text('00:00'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'layar order aktif: countdown dari payment_expires_at berkurang '
    'per detik (fake clock)',
    (tester) async {
      // Tenggat relatif terhadap jam palsu zona test — nilai persis di
      // piston awal bergantung waktu fake yang ter-elapse saat settle,
      // jadi asersi membandingkan penurunan antar dua bacaan.
      final expiresAt = clock
          .now()
          .add(const Duration(minutes: 4, seconds: 3))
          .toUtc()
          .toIso8601String();
      final adapter = FakeHttpAdapter(
        200,
        activeOrderResponse(activeOrderJson(paymentExpiresAt: expiresAt)),
      );

      final container = await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: '/order-aktif',
      );

      int toSeconds(String mmss) {
        final parts = mmss.split(':').map(int.parse).toList();
        return parts[0] * 60 + parts[1];
      }

      String readCountdown() => tester
          .widget<Text>(find.byKey(const Key('orderActiveCountdownText')))
          .data!;

      final before = toSeconds(readCountdown());
      expect(before, inInclusiveRange(241, 243));

      await tester.pump(const Duration(seconds: 2));
      final after = toSeconds(readCountdown());
      // Tick recomputes from absolute deadline — turun 2–3 detik
      // (pembulatan ke bawah sub-detik saat settle pertama).
      expect(before - after, inInclusiveRange(2, 3));

      container.read(orderActiveControllerProvider.notifier).stopPolling();
    },
  );
}
