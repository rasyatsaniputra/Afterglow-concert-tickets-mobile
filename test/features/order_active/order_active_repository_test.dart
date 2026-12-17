import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/network/api_client.dart';
import 'package:afterglow_mobile/core/network/api_exception.dart';
import 'package:afterglow_mobile/features/order_active/data/order_active_models.dart';
import 'package:afterglow_mobile/features/order_active/data/order_active_repository.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/order_active_fixtures.dart';

void main() {
  group('OrderActiveRepository lewat seam HTTP', () {
    test('fetchActiveOrder parsing order aktif + items', () async {
      final adapter = FakeHttpAdapter(200, activeOrderResponse());
      final repo = OrderActiveRepository(client: ApiClient(adapter: adapter));

      final order = await repo.fetchActiveOrder();

      expect(order, isNotNull);
      expect(order!.orderCode, 'ORD-20261128-A1B2C3D4');
      expect(order.finalAmount, 1417500);
      expect(order.items.length, 2);
      expect(order.isPending, isTrue);
      expect(order.resolvedEventName, contains('Soundtix'));
    });

    test('fetchActiveOrder null bila tidak ada pesanan pending', () async {
      final adapter = FakeHttpAdapter(200, activeOrderNullResponse());
      final repo = OrderActiveRepository(client: ApiClient(adapter: adapter));

      final order = await repo.fetchActiveOrder();

      expect(order, isNull);
    });

    test('mockPay mengubah status menjadi paid', () async {
      final adapter = FakeHttpAdapter(200, mockPayResponse());
      final repo = OrderActiveRepository(client: ApiClient(adapter: adapter));

      final result = await repo.mockPay('ORD-20261128-A1B2C3D4');

      expect(result.status, 'paid');
      expect(result.orderCode, 'ORD-20261128-A1B2C3D4');
      final req = adapter.requests.single;
      expect(req.url, contains('/payments/mock-pay/ORD-20261128-A1B2C3D4'));
      expect(req.method, 'POST');
    });

    test('syncPayment menghidrasi order dari data.order (bentuk backend nyata)', () async {
      final adapter = FakeHttpAdapter(
        200,
        syncPaymentResponse(status: 'paid'),
      );
      final repo = OrderActiveRepository(client: ApiClient(adapter: adapter));

      final order = await repo.syncPayment('ORD-20261128-A1B2C3D4');

      // Bug lama: data level atas diparse langsung → status '' dan nominal 0.
      expect(order.isPaid, isTrue);
      expect(order.orderCode, 'ORD-20261128-A1B2C3D4');
      expect(order.finalAmount, 1417500);
      expect(order.totalAmount, 1500000);
      expect(order.platformFee, 67500);
      expect(order.items, isNotEmpty);
      expect(adapter.requests.single.url, contains('/sync-payment'));
    });

    test('syncPayment menerima bentuk order langsung (payload dev/mock)', () async {
      final adapter = FakeHttpAdapter(
        200,
        activeOrderResponse(activeOrderJson(status: 'expired')),
      );
      final repo = OrderActiveRepository(client: ApiClient(adapter: adapter));

      final order = await repo.syncPayment('ORD-20261128-A1B2C3D4');

      expect(order.isExpired, isTrue);
      expect(order.finalAmount, 1417500);
    });

    test('fetchReceipt dari payments/receipt lalu fallback orders/receipt', () async {
      // Sukses pada endpoint pertama
      var adapter = FakeHttpAdapter(200, receiptResponse());
      var repo = OrderActiveRepository(client: ApiClient(adapter: adapter));
      var receipt = await repo.fetchReceipt('ORD-20261128-A1B2C3D4');
      expect(receipt.orderCode, 'ORD-20261128-A1B2C3D4');
      expect(receipt.finalAmount, 1417500);

      // 404 pada payments, sukses pada orders/receipt
      adapter = FakeHttpAdapter.queue([
        FakeResponse(404, {'success': false, 'message': 'Not found'}),
        FakeResponse(200, receiptResponse()),
      ]);
      repo = OrderActiveRepository(client: ApiClient(adapter: adapter));
      receipt = await repo.fetchReceipt('ORD-20261128-A1B2C3D4');
      expect(receipt.orderCode, 'ORD-20261128-A1B2C3D4');
      expect(adapter.requests.length, 2);
      expect(adapter.requests[0].url, contains('/payments/receipt/'));
      expect(adapter.requests[1].url, contains('/orders/') );
    });

    test(
      'fetchReceipt meratakan nested pricing/payment/event dari backend nyata',
      () async {
        final adapter = FakeHttpAdapter(
          200,
          receiptResponse(const {
            'order_code': 'ORD-AG26-JAZZ01',
            'status': 'paid',
            'event': {
              'id': 13,
              'nama_event': 'Velvet Voices: Jazz & Soul Night',
            },
            'items': [
              {
                'category_id': 24,
                'nama_kategori': 'Orchestra Gold',
                'qty': 2,
                'harga_per_tiket': '1350000',
                'subtotal': '2700000',
              },
            ],
            'pricing': {
              'total_amount': 2700000,
              'diskon_amount': 0,
              'platform_fee': 135000,
              'final_amount': 2835000,
            },
            'payment': {
              'payment_method': 'bank_transfer',
              'channel': 'BCA_VA',
              'payment_status': 'paid',
              'paid_at': '2026-12-14T04:05:41.263Z',
            },
          }),
        );
        final repo = OrderActiveRepository(client: ApiClient(adapter: adapter));

        final receipt = await repo.fetchReceipt('ORD-AG26-JAZZ01');

        expect(receipt.totalAmount, 2700000);
        expect(receipt.finalAmount, 2835000);
        expect(receipt.paymentMethod, 'bank_transfer');
        expect(receipt.paymentChannel, 'BCA_VA');
        expect(receipt.paidAt, isNotNull);
        expect(receipt.resolvedEventName, 'Velvet Voices: Jazz & Soul Night');
        expect(receipt.items.single.resolvedPrice, 1350000);
        expect(receipt.items.single.resolvedSubtotal, 2700000);
      },
    );

    test('cancelOrder mengirim POST cancel', () async {
      final adapter = FakeHttpAdapter(200, cancelResponse());
      final repo = OrderActiveRepository(client: ApiClient(adapter: adapter));

      await repo.cancelOrder('ORD-20261128-A1B2C3D4');

      final req = adapter.requests.single;
      expect(req.url, contains('/cancel'));
      expect(req.method, 'POST');
    });
  });

  group('Guard order_code kosong (temuan audit 06)', () {
    test('active-order tanpa kode: null tanpa request detail', () async {
      final adapter = FakeHttpAdapter(
        200,
        activeOrderResponse(activeOrderJson(orderCode: '')),
      );
      final repo = OrderActiveRepository(client: ApiClient(adapter: adapter));

      final order = await repo.fetchActiveOrder();

      expect(order, isNull);
      // Hanya /users/active-order — tidak ada /orders/ dengan segmen kosong.
      expect(adapter.requests, hasLength(1));
      expect(Uri.parse(adapter.requests.single.url).path, '/users/active-order');
    });

    test('fetchOrderDetail dengan kode kosong ditolak sebelum request',
        () async {
      final adapter = FakeHttpAdapter(200, orderDetailResponse());
      final repo = OrderActiveRepository(client: ApiClient(adapter: adapter));

      await expectLater(
        repo.fetchOrderDetail(''),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiExceptionKind.server,
          ),
        ),
      );
      expect(adapter.requests, isEmpty);
    });

    test('cancelOrder dengan kode kosong ditolak sebelum request', () async {
      final adapter = FakeHttpAdapter(200, cancelResponse());
      final repo = OrderActiveRepository(client: ApiClient(adapter: adapter));

      await expectLater(
        repo.cancelOrder('  '),
        throwsA(isA<ApiException>()),
      );
      expect(adapter.requests, isEmpty);
    });

    test('mockPay, syncPayment, dan fetchReceipt menolak kode kosong',
        () async {
      final adapter = FakeHttpAdapter(200, mockPayResponse());
      final repo = OrderActiveRepository(client: ApiClient(adapter: adapter));

      await expectLater(repo.mockPay(''), throwsA(isA<ApiException>()));
      await expectLater(repo.syncPayment(''), throwsA(isA<ApiException>()));
      await expectLater(repo.fetchReceipt(''), throwsA(isA<ApiException>()));
      expect(adapter.requests, isEmpty);
    });
  });
}
