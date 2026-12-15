import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/features/order_active/presentation/order_active_controller.dart';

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

  testWidgets('layar order aktif: detail, total, dan aksi pending', (tester) async {
    final adapter = FakeHttpAdapter(200, activeOrderResponse());

    final container = await pumpOrderActive(tester, adapter);

    expect(find.byKey(const Key('orderActiveOrderCode')), findsOneWidget);
    expect(find.text('ORD-20261128-A1B2C3D4'), findsWidgets);
    expect(find.text('Menunggu pembayaran'), findsOneWidget);
    expect(find.text('Rincian tiket'), findsOneWidget);
    // Items dari fixture 2 baris + item cart di totals
    expect(find.textContaining('VIP Front Row'), findsWidgets);
    expect(find.byKey(const Key('orderActivePayButton')), findsOneWidget);
    expect(find.byKey(const Key('orderActiveCancelButton')), findsOneWidget);
    expect(find.byKey(const Key('orderActiveRefreshButton')), findsOneWidget);
    // Total dari active order
    expect(find.text('Rp 1.417.500'), findsOneWidget);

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

    await tester.tap(find.byKey(const Key('orderActivePayButton')));
    await tester.pumpAndSettle();

    expect(find.text('Lunas — tiket telah terbit'), findsOneWidget);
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

    await tester.tap(find.byKey(const Key('orderActiveCancelButton')));
    await tester.pumpAndSettle();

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

    final statusText = tester.widget<Text>(
      find.byKey(const Key('orderActiveStatus')),
    );
    expect(statusText.data, 'Status tidak diketahui');
    expect(find.text('processing'), findsNothing);

    container.read(orderActiveControllerProvider.notifier).stopPolling();
  });
}
