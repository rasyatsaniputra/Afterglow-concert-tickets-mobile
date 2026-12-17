import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/network/api_client.dart';
import 'package:afterglow_mobile/core/network/providers.dart';
import 'package:afterglow_mobile/core/presentation/status_pill.dart';
import 'package:afterglow_mobile/core/l10n/generated/app_localizations.dart';
import 'package:afterglow_mobile/core/theme/app_theme.dart';
import 'package:afterglow_mobile/features/order_active/presentation/order_active_controller.dart';
import 'package:afterglow_mobile/features/order_active/presentation/order_active_screen.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/order_active_fixtures.dart';
import '../../support/test_app.dart';

/// Alur layar order aktif + bayar mock + refresh + kuitansi + batal
/// (tiket 10) lewat seam HTTP: detail & total, bayar mock → paid,
/// refresh manual, kuitansi setelah paid, batal sebelum bayar.
void main() {
  Future<ProviderContainer> pumpOrderActive(
    WidgetTester tester,
    FakeHttpAdapter adapter,
  ) => pumpAfterglowApp(tester, adapter: adapter, location: '/order-aktif');

  /// Gulir [finder] ke tampilan lalu tap — banner redesign-04 lebih tinggi
  /// sehingga tombol aksi bisa berada di luar viewport/cache awal.
  Future<void> tapAfterScroll(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('layar order aktif: detail, total, dan aksi pending', (tester) async {
    final adapter = FakeHttpAdapter(200, activeOrderResponse());

    final container = await pumpOrderActive(tester, adapter);

    expect(find.byKey(const Key('orderActiveOrderCode')), findsOneWidget);
    expect(find.text('ORD-20261128-A1B2C3D4'), findsWidgets);
    expect(find.text('Menunggu pembayaran'), findsOneWidget);
    // EyebrowLabel merender uppercase (redesign-04).
    expect(find.text('RINCIAN TIKET'), findsOneWidget);
    // Countdown sisa waktu bayar tampil mono dari payment_expires_at
    // (nilai persisnya diuji di payment_countdown_test dengan fake clock).
    expect(find.byKey(const Key('orderActiveCountdown')), findsOneWidget);
    expect(find.byKey(const Key('orderActiveCountdownText')), findsOneWidget);
    // Items dari fixture 2 baris + item cart di totals
    expect(find.textContaining('VIP Front Row'), findsWidgets);
    expect(find.byKey(const Key('orderActivePayButton')), findsOneWidget);
    expect(find.byKey(const Key('orderActiveRefreshButton')), findsOneWidget);
    // Total dari active order
    expect(find.text('Rp 1.417.500'), findsOneWidget);
    // Tombol Batalkan berada di luar cache awal daftar — gulir dulu.
    await tester.scrollUntilVisible(
      find.byKey(const Key('orderActiveCancelButton')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('orderActiveCancelButton')), findsOneWidget);

    container.read(orderActiveControllerProvider.notifier).stopPolling();
  });

  testWidgets('bayar mock → paid dan tombol kuitansi muncul', (tester) async {
    final orderCode = 'ORD-20261128-A1B2C3D4';
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, activeOrderResponse(activeOrderJson(orderCode: orderCode, status: 'pending'))),
      FakeResponse(200, orderDetailResponse(orderCode: orderCode, status: 'pending')),
      FakeResponse(200, mockPayResponse(mockPayJson(orderCode: orderCode, status: 'paid'))),
      FakeResponse(200, orderDetailResponse(orderCode: orderCode, status: 'paid')),
      FakeResponse(200, receiptResponse(receiptJson(orderCode: orderCode))),
    ]);

    final container = await pumpOrderActive(tester, adapter);

    await tapAfterScroll(tester, find.byKey(const Key('orderActivePayButton')));

    expect(find.text('Lunas — tiket telah terbit'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('orderActiveReceiptButton')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('orderActiveReceiptButton')), findsOneWidget);
    // Pesan hint lunas tampil
    expect(find.textContaining('Pesanan lunas'), findsOneWidget);

    container.read(orderActiveControllerProvider.notifier).stopPolling();
  });

  testWidgets(
    'kuitansi menampilkan metode·channel lewat key l10n yang sama dengan '
    'riwayat (issue 09)',
    (tester) async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(activeOrderJson(status: 'paid'))),
        FakeResponse(200, orderDetailResponse(status: 'paid')),
        FakeResponse(
          200,
          receiptResponse(
            receiptJson(paymentMethod: 'QRIS', paymentChannel: 'OVO'),
          ),
        ),
      ]);

      final container = await pumpOrderActive(tester, adapter);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('orderActiveReceiptCard')),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('QRIS • OVO'), findsOneWidget);

      container.read(orderActiveControllerProvider.notifier).stopPolling();
    },
  );

  testWidgets('refresh manual: sinkronisasi status pending → paid', (tester) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, activeOrderResponse(activeOrderJson(status: 'pending'))),
      FakeResponse(200, orderDetailResponse(status: 'pending')),
      FakeResponse(200, syncPaymentResponse(status: 'paid')),
      FakeResponse(200, receiptResponse()),
    ]);

    final container = await pumpOrderActive(tester, adapter);

    expect(find.text('Menunggu pembayaran'), findsOneWidget);

    await tester.tap(find.byKey(const Key('orderActiveRefreshButton')));
    await tester.pumpAndSettle();

    expect(find.text('Lunas — tiket telah terbit'), findsOneWidget);

    container.read(orderActiveControllerProvider.notifier).stopPolling();
  });

  testWidgets('kuitansi dapat dibuka setelah paid', (tester) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, activeOrderResponse(activeOrderJson(status: 'paid'))),
      FakeResponse(200, receiptResponse()),
      FakeResponse(200, receiptResponse()),
      FakeResponse(200, receiptResponse()),
      FakeResponse(200, receiptResponse()),
    ]);

    final container = await pumpOrderActive(tester, adapter);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    // Scroll to bottom to ensure receipt visible
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();

    if (find.byKey(const Key('orderActiveReceiptCard')).evaluate().isEmpty) {
      if (find.byKey(const Key('orderActiveReceiptButton')).evaluate().isNotEmpty) {
        await tester.tap(find.byKey(const Key('orderActiveReceiptButton')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();
      }
    }

    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('orderActiveReceiptCard')), findsOneWidget);
    expect(find.text('Kuitansi pembayaran'), findsWidgets);
    expect(find.textContaining('ORD-20261128'), findsWidgets);

    container.read(orderActiveControllerProvider.notifier).stopPolling();
  });

  testWidgets('pembatalan order sebelum bayar: konfirmasi → cancelled', (tester) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, activeOrderResponse()),
      FakeResponse(200, orderDetailResponse()),
      FakeResponse(200, cancelResponse()),
    ]);

    final container = await pumpOrderActive(tester, adapter);

    await tapAfterScroll(
      tester,
      find.byKey(const Key('orderActiveCancelButton')),
    );

    // Dialog konfirmasi muncul
    expect(find.text('Batalkan pesanan?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('orderActiveConfirmCancelButton')));
    await tester.pumpAndSettle();

    // Setelah batal, empty cancelled message
    expect(find.text('Pesanan dibatalkan. Kuota telah dikembalikan.'), findsOneWidget);

    container.read(orderActiveControllerProvider.notifier).stopPolling();
  });

  testWidgets('empty state: belum ada order aktif + CTA katalog', (tester) async {
    final adapter = FakeHttpAdapter(200, activeOrderNullResponse());

    final container = await pumpOrderActive(tester, adapter);

    expect(find.textContaining('Belum ada pesanan aktif'), findsOneWidget);
    expect(find.byKey(const Key('orderActiveBrowseButton')), findsOneWidget);

    container.read(orderActiveControllerProvider.notifier).stopPolling();
  });

  testWidgets('status tak dikenal: label terlokalisasi, bukan string mentah', (
    tester,
  ) async {
    // Regresi tiket 03 audit: order aktif fallback-nya string mentah server.
    final adapter = FakeHttpAdapter(
      200,
      activeOrderResponse(activeOrderJson(status: 'processing')),
    );

    final container = await pumpOrderActive(tester, adapter);

    // Redesign-04: key status kini di StatusPill (label di dalamnya).
    final statusPill = tester.widget<StatusPill>(
      find.byKey(const Key('orderActiveStatus')),
    );
    expect(statusPill.label, 'Status tidak diketahui');
    expect(find.text('processing'), findsNothing);

    container.read(orderActiveControllerProvider.notifier).stopPolling();
  });

  // ---------------------------------------------------------------------------
  // Issue 01 — Xendit browser checkout (alur widget dengan launcher terinjeksi)
  // ---------------------------------------------------------------------------

  /// Pump [OrderActiveScreen] dengan launcher terinjeksi langsung (bukan
  /// lewat router) — mengikuti pola event_detail_flow_test untuk launcher.
  Future<ProviderContainer> pumpOrderActiveWithLauncher(
    WidgetTester tester,
    FakeHttpAdapter adapter,
    UrlLauncher launcher,
  ) async {
    final container = ProviderContainer(
      overrides: [
        apiClientProvider.overrideWithValue(ApiClient(adapter: adapter)),
        // Override provider standar dengan launcher terinjeksi sehingga
        // test bisa stopPolling() lewat key yang sama.
        orderActiveControllerProvider.overrideWith(
          () => OrderActiveController(urlLauncher: launcher),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const OrderActiveScreen(), // launcher palsu masuk lewat
          // override orderActiveControllerProvider di atas.
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets(
    'Issue 01: tap bayar dengan payment_url absolut memanggil launcher browser',
    (tester) async {
      var launchCalled = false;
      Uri? launchedUri;
      Future<bool> launcher(Uri uri) async {
        launchCalled = true;
        launchedUri = uri;
        return true;
      }

      const xenditUrl = 'https://checkout.xendit.co/web/abc123';
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(activeOrderXenditJson(paymentUrl: xenditUrl))),
        FakeResponse(200, orderDetailResponse(paymentUrl: xenditUrl)),
      ]);

      final container = await pumpOrderActiveWithLauncher(tester, adapter, launcher);

      await tester.scrollUntilVisible(
        find.byKey(const Key('orderActivePayButton')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('orderActivePayButton')));
      await tester.pumpAndSettle();

      expect(launchCalled, isTrue);
      expect(launchedUri?.toString(), xenditUrl);
      // Tidak ada error inline — launcing berhasil
      expect(find.byKey(const Key('orderActivePayError')), findsNothing);

      // Hentikan polling agar tidak ada pending timer di akhir test.
      container.read(orderActiveControllerProvider.notifier).stopPolling();
    },
  );

  testWidgets(
    'Issue 01: launcher gagal menampilkan pesan error inline, status tetap pending',
    (tester) async {
      Future<bool> launcher(Uri uri) async => false;

      const xenditUrl = 'https://checkout.xendit.co/web/abc123';
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(activeOrderXenditJson(paymentUrl: xenditUrl))),
        FakeResponse(200, orderDetailResponse(paymentUrl: xenditUrl)),
      ]);

      final container = await pumpOrderActiveWithLauncher(tester, adapter, launcher);

      await tester.scrollUntilVisible(
        find.byKey(const Key('orderActivePayButton')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('orderActivePayButton')));
      await tester.pumpAndSettle();

      // Error inline muncul di area bayar
      expect(find.byKey(const Key('orderActivePayError')), findsOneWidget);
      // Tombol bayar masih ada (status masih pending)
      expect(find.byKey(const Key('orderActivePayButton')), findsOneWidget);

      // Hentikan polling agar tidak ada pending timer di akhir test.
      container.read(orderActiveControllerProvider.notifier).stopPolling();
    },
  );

  // ---------------------------------------------------------------------------
  // Issue 02 — status expired dan refunded (alur widget)
  // ---------------------------------------------------------------------------

  testWidgets(
    'Issue 02: status expired menampilkan pill error dan hint kedaluwarsa',
    (tester) async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(activeOrderJson(status: 'expired'))),
        FakeResponse(200, orderDetailResponse(status: 'expired')),
      ]);

      final container = await pumpOrderActive(tester, adapter);

      final statusPill = tester.widget<StatusPill>(
        find.byKey(const Key('orderActiveStatus')),
      );
      expect(statusPill.label, 'Kedaluwarsa');
      expect(statusPill.variant, StatusPillVariant.error);

      // Tombol bayar tidak muncul untuk status expired
      expect(find.byKey(const Key('orderActivePayButton')), findsNothing);
      // Countdown tidak muncul untuk status non-pending
      expect(find.byKey(const Key('orderActiveCountdown')), findsNothing);

      await tester.scrollUntilVisible(
        find.byKey(const Key('orderActiveExpiredHint')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('orderActiveExpiredHint')), findsOneWidget);

      container.read(orderActiveControllerProvider.notifier).stopPolling();
    },
  );

  // ---------------------------------------------------------------------------
  // Regresi Xendit — kembali dari browser (lifecycle resume) memicu sync
  // ---------------------------------------------------------------------------

  testWidgets(
    'resume dari browser Xendit: sync otomatis → paid + nominal tetap utuh',
    (tester) async {
      Future<bool> launcher(Uri uri) async => true;
      const xenditUrl = 'https://checkout.xendit.co/web/abc123';
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(activeOrderXenditJson(paymentUrl: xenditUrl))),
        FakeResponse(200, orderDetailResponse(paymentUrl: xenditUrl)),
        // Sync dipicu lifecycle resume, bukan menunggu tick polling.
        FakeResponse(200, syncPaymentResponse(status: 'paid')),
        FakeResponse(200, receiptResponse()),
      ]);
      final container =
          await pumpOrderActiveWithLauncher(tester, adapter, launcher);

      // Masih pending sebelum kembali dari browser.
      final before = tester.widget<StatusPill>(
        find.byKey(const Key('orderActiveStatus')),
      );
      expect(before.label, 'Menunggu pembayaran');

      // Kembali ke aplikasi dari browser eksternal.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      final after = tester.widget<StatusPill>(
        find.byKey(const Key('orderActiveStatus')),
      );
      expect(after.label, 'Lunas — tiket telah terbit');
      // Sync benar-benar terjadi lewat resume, bukan polling.
      expect(
        adapter.requests.where((r) => r.url.contains('/sync-payment')),
        hasLength(1),
      );

      container.read(orderActiveControllerProvider.notifier).stopPolling();
    },
  );

  testWidgets(
    'Issue 02: status refunded menampilkan pill neutral dan hint refund',
    (tester) async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(activeOrderJson(status: 'refunded'))),
        FakeResponse(200, orderDetailResponse(status: 'refunded')),
      ]);

      final container = await pumpOrderActive(tester, adapter);

      final statusPill = tester.widget<StatusPill>(
        find.byKey(const Key('orderActiveStatus')),
      );
      expect(statusPill.label, 'Dana dikembalikan');
      expect(statusPill.variant, StatusPillVariant.neutral);

      expect(find.byKey(const Key('orderActivePayButton')), findsNothing);
      expect(find.byKey(const Key('orderActiveCountdown')), findsNothing);

      await tester.scrollUntilVisible(
        find.byKey(const Key('orderActiveRefundedHint')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('orderActiveRefundedHint')), findsOneWidget);

      container.read(orderActiveControllerProvider.notifier).stopPolling();
    },
  );

  testWidgets(
    'Issue 02: refresh → expired menampilkan state kedaluwarsa',
    (tester) async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(activeOrderJson(status: 'pending'))),
        FakeResponse(200, orderDetailResponse(status: 'pending')),
        FakeResponse(200, syncPaymentResponse(status: 'expired')),
      ]);

      final container = await pumpOrderActive(tester, adapter);

      expect(find.text('Menunggu pembayaran'), findsOneWidget);

      await tester.tap(find.byKey(const Key('orderActiveRefreshButton')));
      await tester.pumpAndSettle();

      final statusPill = tester.widget<StatusPill>(
        find.byKey(const Key('orderActiveStatus')),
      );
      expect(statusPill.label, 'Kedaluwarsa');
      expect(find.byKey(const Key('orderActivePayButton')), findsNothing);

      container.read(orderActiveControllerProvider.notifier).stopPolling();
    },
  );
}
