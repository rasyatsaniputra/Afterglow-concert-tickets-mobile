import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/network/api_client.dart';
import 'package:afterglow_mobile/core/network/providers.dart';
import 'package:afterglow_mobile/features/order_active/data/order_active_models.dart';
import 'package:afterglow_mobile/features/order_active/presentation/order_active_controller.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/memory_token_store.dart';
import '../../support/order_active_fixtures.dart';

ProviderContainer containerWith(
  FakeHttpAdapter adapter, {
  UrlLauncher? urlLauncher,
}) {
  final store = MemoryTokenStore();
  final container = ProviderContainer(
    overrides: [
      tokenStoreProvider.overrideWithValue(store),
      apiClientProvider.overrideWithValue(
        ApiClient(adapter: adapter, tokenStore: store),
      ),
      if (urlLauncher != null)
        orderActiveControllerProvider.overrideWith(
          () => OrderActiveController(urlLauncher: urlLauncher),
        ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('OrderActiveController lewat seam HTTP', () {
    test('load menampilkan order aktif + items & total', () async {
      final adapter = FakeHttpAdapter(200, activeOrderResponse());
      final container = containerWith(adapter);

      final notifier = container.read(orderActiveControllerProvider.notifier);
      await notifier.load();

      final state = container.read(orderActiveControllerProvider);
      expect(state, isA<ActiveOrderReady>());
      final ready = state as ActiveOrderReady;
      expect(ready.order.orderCode, 'ORD-20261128-A1B2C3D4');
      expect(ready.order.items.length, 2);
      expect(ready.isPending, isTrue);
    });

    test('load menghidrasi platform_fee, diskon, dan items dari detail pesanan', () async {
      // Ringkasan `/users/active-order` produksi tidak memuat platform_fee,
      // diskon_amount, maupun items — rincian harus diambil dari detail.
      final summary = activeOrderJson()
        ..remove('platform_fee')
        ..remove('diskon_amount')
        ..remove('items');
      final detail = orderDetailResponse()..['data'] = {
        ...(orderDetailResponse()['data'] as Map<String, Object?>),
        'platform_fee': '67500',
        'diskon_amount': '150000',
        'items': [
          {
            'category_id': 1,
            'qty': 1,
            'harga_per_tiket': '1500000',
            'subtotal': '1500000',
            'nama_kategori': 'VIP Front Row',
          },
        ],
      };
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(summary)),
        FakeResponse(200, detail),
      ]);
      final container = containerWith(adapter);

      await container.read(orderActiveControllerProvider.notifier).load();

      final state = container.read(orderActiveControllerProvider);
      expect(state, isA<ActiveOrderReady>());
      final ready = state as ActiveOrderReady;
      expect(ready.order.platformFee, 67500);
      expect(ready.order.discountAmount, 150000);
      expect(ready.order.items.single.resolvedPrice, 1500000);
    });

    test('load kosong bila tidak ada order aktif', () async {
      final adapter = FakeHttpAdapter(200, activeOrderNullResponse());
      final container = containerWith(adapter);

      await container.read(orderActiveControllerProvider.notifier).load();

      expect(container.read(orderActiveControllerProvider), isA<ActiveOrderEmpty>());
    });

    test('refresh sync-payment hingga paid', () async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(orderDetailJson(status: 'pending'))),
        FakeResponse(200, orderDetailResponse(status: 'pending')),
        FakeResponse(200, syncPaymentResponse(status: 'paid')),
        FakeResponse(200, receiptResponse()),
      ]);
      final container = containerWith(adapter);

      final notifier = container.read(orderActiveControllerProvider.notifier);
      await notifier.load();
      expect((container.read(orderActiveControllerProvider) as ActiveOrderReady).isPending, isTrue);

      await notifier.refresh();

      final state = container.read(orderActiveControllerProvider) as ActiveOrderReady;
      expect(state.isPaid, isTrue);
    });

    test('pay mock mengubah pending → paid', () async {
      final orderCode = 'ORD-20261128-A1B2C3D4';
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(activeOrderJson(status: 'pending', orderCode: orderCode))),
        FakeResponse(200, orderDetailResponse(orderCode: orderCode, status: 'pending')),
        FakeResponse(200, mockPayResponse(mockPayJson(orderCode: orderCode, status: 'paid'))),
        FakeResponse(200, orderDetailResponse(orderCode: orderCode, status: 'paid')),
        FakeResponse(200, receiptResponse(receiptJson(orderCode: orderCode))),
      ]);
      final container = containerWith(adapter);

      final notifier = container.read(orderActiveControllerProvider.notifier);
      await notifier.load();
      final paid = await notifier.pay();

      expect(paid, isTrue);
      final state = container.read(orderActiveControllerProvider) as ActiveOrderReady;
      expect(state.isPaid, isTrue);
      expect(adapter.requests.any((r) => r.url.contains('/mock-pay/')), isTrue);
    });

    test('cancel sebelum bayar → ActiveOrderCancelled', () async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse()),
        FakeResponse(200, orderDetailResponse()),
        FakeResponse(200, cancelResponse()),
      ]);
      final container = containerWith(adapter);

      final notifier = container.read(orderActiveControllerProvider.notifier);
      await notifier.load();
      final cancelled = await notifier.cancel();

      expect(cancelled, isTrue);
      expect(container.read(orderActiveControllerProvider), isA<ActiveOrderCancelled>());
    });

    test('loadReceipt menampilkan kuitansi setelah paid', () async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(activeOrderJson(status: 'paid'))),
        FakeResponse(200, orderDetailResponse(status: 'paid')),
        FakeResponse(200, receiptResponse()),
      ]);
      final container = containerWith(adapter);

      final notifier = container.read(orderActiveControllerProvider.notifier);
      await notifier.load();
      // load() otomatis mencoba receipt karena isPaid; tunggu microtasks
      await Future<void>.delayed(const Duration(milliseconds: 10));

      var state = container.read(orderActiveControllerProvider);
      if (state is ActiveOrderReady) {
        // Jika auto receipt belum selesai (async), panggil manual
        if (state.receipt == null) {
          await notifier.loadReceipt();
          state = container.read(orderActiveControllerProvider) as ActiveOrderReady;
        }
        expect(state.receipt, isNotNull);
        expect(state.receipt!.orderCode, 'ORD-20261128-A1B2C3D4');
      }
    });
  });

  group('Issue 01 — Xendit browser checkout', () {
    test('pay() dengan payment_url absolut memanggil launcher, bukan POST mock-pay', () async {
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
      final container = containerWith(adapter, urlLauncher: launcher);
      final notifier = container.read(orderActiveControllerProvider.notifier);

      await notifier.load();
      final paid = await notifier.pay();

      expect(paid, isTrue);
      expect(launchCalled, isTrue);
      expect(launchedUri?.toString(), xenditUrl);
      // Tidak ada POST ke /mock-pay/
      expect(adapter.requests.any((r) => r.url.contains('/mock-pay/')), isFalse);
    });

    test('pay() dengan payment_url relatif tetap menjalankan mock-pay', () async {
      var launcherCalled = false;
      Future<bool> trackingLauncher(Uri uri) async {
        launcherCalled = true;
        return true;
      }

      final orderCode = 'ORD-20261128-A1B2C3D4';
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(activeOrderJson(orderCode: orderCode, status: 'pending'))),
        FakeResponse(200, orderDetailResponse(orderCode: orderCode, status: 'pending')),
        FakeResponse(200, mockPayResponse(mockPayJson(orderCode: orderCode, status: 'paid'))),
        FakeResponse(200, orderDetailResponse(orderCode: orderCode, status: 'paid')),
        FakeResponse(200, receiptResponse(receiptJson(orderCode: orderCode))),
      ]);
      final container = containerWith(adapter, urlLauncher: trackingLauncher);
      final notifier = container.read(orderActiveControllerProvider.notifier);

      await notifier.load();
      final paid = await notifier.pay();

      expect(paid, isTrue);
      expect(launcherCalled, isFalse);
      expect(adapter.requests.any((r) => r.url.contains('/mock-pay/')), isTrue);
    });

    test('launcher gagal menghasilkan payError inline, status tidak berubah', () async {
      Future<bool> launcher(Uri uri) async => false;

      const xenditUrl = 'https://checkout.xendit.co/web/abc123';
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(activeOrderXenditJson(paymentUrl: xenditUrl))),
        FakeResponse(200, orderDetailResponse(paymentUrl: xenditUrl)),
      ]);
      final container = containerWith(adapter, urlLauncher: launcher);
      final notifier = container.read(orderActiveControllerProvider.notifier);

      await notifier.load();
      final result = await notifier.pay();

      expect(result, isFalse);
      final state =
          container.read(orderActiveControllerProvider) as ActiveOrderReady;
      expect(state.payError, isNotNull);
      expect(state.isPending, isTrue); // status tidak berubah
    });
  });

  group('Issue 02 — status expired dan refunded', () {
    test('refresh yang mengembalikan expired menampilkan isExpired, polling berhenti', () async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(activeOrderJson(status: 'pending'))),
        FakeResponse(200, orderDetailResponse(status: 'pending')),
        FakeResponse(200, syncPaymentResponse(status: 'expired')),
      ]);
      final container = containerWith(adapter);

      final notifier = container.read(orderActiveControllerProvider.notifier);
      await notifier.load();
      notifier.startPolling();

      await notifier.refresh();

      final state = container.read(orderActiveControllerProvider) as ActiveOrderReady;
      expect(state.isExpired, isTrue);
      expect(state.isPending, isFalse);
    });

    test('refresh yang mengembalikan refunded menampilkan isRefunded', () async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(activeOrderJson(status: 'pending'))),
        FakeResponse(200, orderDetailResponse(status: 'pending')),
        FakeResponse(200, syncPaymentResponse(status: 'refunded')),
      ]);
      final container = containerWith(adapter);

      final notifier = container.read(orderActiveControllerProvider.notifier);
      await notifier.load();

      await notifier.refresh();

      final state = container.read(orderActiveControllerProvider) as ActiveOrderReady;
      expect(state.isRefunded, isTrue);
      expect(state.isPending, isFalse);
    });

    test('status expired: isTerminal=true; isPending dan isPaid keduanya false', () async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(activeOrderJson(status: 'expired'))),
        FakeResponse(200, orderDetailResponse(status: 'expired')),
      ]);
      final container = containerWith(adapter);

      await container.read(orderActiveControllerProvider.notifier).load();

      final state = container.read(orderActiveControllerProvider) as ActiveOrderReady;
      expect(state.isExpired, isTrue);
      expect(state.isTerminal, isTrue);
      expect(state.isPending, isFalse);
      expect(state.isPaid, isFalse);
    });

    test('status refunded: isTerminal=true', () async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(activeOrderJson(status: 'refunded'))),
        FakeResponse(200, orderDetailResponse(status: 'refunded')),
      ]);
      final container = containerWith(adapter);

      await container.read(orderActiveControllerProvider.notifier).load();

      final state = container.read(orderActiveControllerProvider) as ActiveOrderReady;
      expect(state.isRefunded, isTrue);
      expect(state.isTerminal, isTrue);
    });

    test('status tak dikenal: isTerminal false, isPending false, label tetap terlokalisasi', () async {
      // Regresi: status baru dari backend tidak boleh mematikan polling
      // secara tak sengaja lewat isTerminal, dan tidak boleh menampilkan
      // string mentah server.
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(activeOrderJson(status: 'processing'))),
        FakeResponse(200, orderDetailResponse(status: 'processing')),
      ]);
      final container = containerWith(adapter);

      await container.read(orderActiveControllerProvider.notifier).load();

      final state = container.read(orderActiveControllerProvider) as ActiveOrderReady;
      expect(state.isExpired, isFalse);
      expect(state.isRefunded, isFalse);
      expect(state.isTerminal, isFalse);
      expect(state.isPending, isFalse);
    });
  });

  group('Regresi sync Xendit — bentuk respons backend nyata', () {
    test('refresh dengan data.order menghasilkan status + nominal utuh', () async {
      // Bug lapangan: sync-payment backend mengembalikan
      // {sync_status, invoice_status, order: {...}} — parsing data level atas
      // menghasilkan status '' ("Status tidak diketahui") dan nominal Rp 0.
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(activeOrderJson(status: 'pending'))),
        FakeResponse(200, orderDetailResponse(status: 'pending')),
        FakeResponse(200, syncPaymentResponse(status: 'paid')),
      ]);
      final container = containerWith(adapter);

      final notifier = container.read(orderActiveControllerProvider.notifier);
      await notifier.load();

      await notifier.refresh();

      final state = container.read(orderActiveControllerProvider) as ActiveOrderReady;
      expect(state.isPaid, isTrue);
      expect(state.order.status, 'paid');
      expect(state.order.finalAmount, 1417500);
      expect(state.order.totalAmount, 1500000);
      expect(state.order.platformFee, 67500);
      expect(state.order.items, isNotEmpty);
      expect(state.syncing, isFalse);
    });

    test('refresh yang overlap hanya menjalankan satu sync-payment', () async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(activeOrderJson(status: 'pending'))),
        FakeResponse(200, orderDetailResponse(status: 'pending')),
        FakeResponse(200, syncPaymentResponse(status: 'paid')),
      ]);
      final container = containerWith(adapter);

      final notifier = container.read(orderActiveControllerProvider.notifier);
      await notifier.load();

      final first = notifier.refresh();
      final second = notifier.refresh();
      await first;
      await second;

      expect(
        adapter.requests.where((r) => r.url.contains('/sync-payment')),
        hasLength(1),
      );
    });

    test('resumeRefresh hanya sinkron bila order masih pending', () async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse(activeOrderJson(status: 'paid'))),
        FakeResponse(200, orderDetailResponse(status: 'paid')),
        FakeResponse(200, receiptResponse()),
      ]);
      final container = containerWith(adapter);

      final notifier = container.read(orderActiveControllerProvider.notifier);
      await notifier.load();

      await notifier.resumeRefresh();

      expect(
        adapter.requests.where((r) => r.url.contains('/sync-payment')),
        isEmpty,
      );
    });
  });
}
