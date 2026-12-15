import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/network/api_client.dart';
import 'package:afterglow_mobile/core/network/providers.dart';
import 'package:afterglow_mobile/features/order_active/data/order_active_models.dart';
import 'package:afterglow_mobile/features/order_active/presentation/order_active_controller.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/memory_token_store.dart';
import '../../support/order_active_fixtures.dart';

ProviderContainer containerWith(FakeHttpAdapter adapter) {
  final store = MemoryTokenStore();
  final container = ProviderContainer(
    overrides: [
      tokenStoreProvider.overrideWithValue(store),
      apiClientProvider.overrideWithValue(
        ApiClient(adapter: adapter, tokenStore: store),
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
}
