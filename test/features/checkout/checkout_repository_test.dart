import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/network/api_client.dart';
import 'package:afterglow_mobile/core/network/api_exception.dart';
import 'package:afterglow_mobile/features/checkout/data/checkout_models.dart';
import 'package:afterglow_mobile/features/checkout/data/checkout_repository.dart';

import '../../support/checkout_fixtures.dart';
import '../../support/fake_http_adapter.dart';

/// Test kontrak data checkout (tiket 09) di atas seam HTTP:
/// `POST /vouchers/validate` untuk pratinjau potongan, dan
/// `POST /orders/checkout` untuk membuat pesanan.
void main() {
  group('CheckoutRepository — POST /vouchers/validate', () {
    test('memetakan pratinjau potongan voucher yang valid', () async {
      final adapter = FakeHttpAdapter(200, voucherValidateResponse());
      final repository = CheckoutRepository(
        client: ApiClient(adapter: adapter),
      );

      final voucher = await repository.validateVoucher(
        code: 'SOUNDTIXUKK',
        eventId: '1',
        subtotal: 1500000,
      );

      expect(voucher.voucherId, '7');
      expect(voucher.code, 'SOUNDTIXUKK');
      expect(voucher.discountAmount, 150000);
      expect(voucher.platformFee, 67500);
      expect(voucher.netTicketAmount, 1350000);
      expect(voucher.finalAmount, 1417500);

      // Isi body mengikuti kontrak backend: kode + event + subtotal.
      final request = adapter.requests.single;
      expect(Uri.parse(request.url).path, '/vouchers/validate');
      expect(request.body, {
        'kode_voucher': 'SOUNDTIXUKK',
        'event_id': '1',
        'subtotal': 1500000,
      });
    });

    test('voucher ditolak membawa alasan dari backend', () async {
      final adapter = FakeHttpAdapter(400, {
        'success': false,
        'error_code': 'ERROR',
        'message': 'Minimum transaksi untuk voucher ini adalah Rp 1.000.000',
      });
      final repository = CheckoutRepository(
        client: ApiClient(adapter: adapter),
      );

      await expectLater(
        repository.validateVoucher(
          code: 'HEMAT10',
          eventId: '1',
          subtotal: 350000,
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.kind, 'kind', ApiExceptionKind.request)
              .having(
                (e) => e.serverMessage,
                'serverMessage',
                'Minimum transaksi untuk voucher ini adalah Rp 1.000.000',
              ),
        ),
      );
    });
  });

  group('CheckoutRepository — POST /orders/checkout', () {
    test('membuat pesanan dan mengembalikan kode order + total', () async {
      final adapter = FakeHttpAdapter(200, checkoutOrderResponse());
      final repository = CheckoutRepository(
        client: ApiClient(adapter: adapter),
      );

      final order = await repository.checkout(
        eventId: '1',
        items: const [
          CheckoutItem(categoryId: '1', qty: 1),
        ],
        voucherCode: 'SOUNDTIXUKK',
      );

      expect(order.orderCode, 'ORD-20261128-A1B2C3D4');
      expect(order.totalAmount, 1500000);
      expect(order.discountAmount, 150000);
      expect(order.platformFee, 67500);
      expect(order.finalAmount, 1417500);
      expect(order.status, 'pending');
      expect(order.paymentUrl, '/payments/mock-pay/ORD-20261128-A1B2C3D4');
      expect(
        order.paymentExpiresAt,
        DateTime.parse('2026-11-28T10:15:00.000Z'),
      );

      // Isi body mengikuti kontrak backend: event, item per kategori,
      // kode voucher opsional, dan kunci idempotensi.
      final request = adapter.requests.single;
      expect(Uri.parse(request.url).path, '/orders/checkout');
      expect((request.body as Map)['event_id'], '1');
      expect((request.body as Map)['items'], [
        {'category_id': '1', 'qty': 1},
      ]);
      expect((request.body as Map)['voucher_code'], 'SOUNDTIXUKK');
      expect((request.body as Map)['idempotency_key'], isNotEmpty);
    });

    test('tanpa voucher: field voucher_code tidak dikirim', () async {
      final adapter = FakeHttpAdapter(200, checkoutOrderResponse());
      final repository = CheckoutRepository(
        client: ApiClient(adapter: adapter),
      );

      await repository.checkout(
        eventId: '1',
        items: const [CheckoutItem(categoryId: '2', qty: 2)],
      );

      expect((adapter.requests.single.body as Map)['voucher_code'], isNull);
    });

    test('kuota habis: error membawa alasan dari backend', () async {
      final adapter = FakeHttpAdapter(409, {
        'success': false,
        'error_code': 'ERROR',
        'message':
            'Kuota tiket kategori "VIP Front Row" tidak mencukupi. '
            'Sisa tiket tersedia: 0',
      });
      final repository = CheckoutRepository(
        client: ApiClient(adapter: adapter),
      );

      await expectLater(
        repository.checkout(
          eventId: '1',
          items: const [CheckoutItem(categoryId: '1', qty: 1)],
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.kind, 'kind', ApiExceptionKind.request)
              .having(
                (e) => e.serverMessage,
                'serverMessage',
                contains('Sisa tiket tersedia: 0'),
              ),
        ),
      );
    });
  });

  group('CheckoutRepository — respons menyimpang (temuan audit 06)', () {
    test('respons tanpa order_code dilaporkan sebagai kegagalan server',
        () async {
      final order = checkoutOrderJson()..remove('order_code');
      final adapter = FakeHttpAdapter(200, checkoutOrderResponse(order));
      final repository = CheckoutRepository(
        client: ApiClient(adapter: adapter),
      );

      await expectLater(
        repository.checkout(
          eventId: '1',
          items: const [CheckoutItem(categoryId: '1', qty: 1)],
        ),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiExceptionKind.server,
          ),
        ),
      );
    });

    test("respons order_code kosong ('') juga gagal, bukan sukses kosong",
        () async {
      final adapter = FakeHttpAdapter(
        200,
        checkoutOrderResponse(checkoutOrderJson(orderCode: '')),
      );
      final repository = CheckoutRepository(
        client: ApiClient(adapter: adapter),
      );

      await expectLater(
        repository.checkout(
          eventId: '1',
          items: const [CheckoutItem(categoryId: '1', qty: 1)],
        ),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiExceptionKind.server,
          ),
        ),
      );
    });

    test('respons nominal lengkap dipetakan apa adanya', () async {
      final adapter = FakeHttpAdapter(200, checkoutOrderResponse());
      final repository = CheckoutRepository(
        client: ApiClient(adapter: adapter),
      );

      final order = await repository.checkout(
        eventId: '1',
        items: const [CheckoutItem(categoryId: '1', qty: 1)],
      );

      expect(order.orderCode, 'ORD-20261128-A1B2C3D4');
      expect(order.totalAmount, 1500000);
      expect(order.discountAmount, 150000);
      expect(order.platformFee, 67500);
      expect(order.finalAmount, 1417500);
    });

    test('nominal yang tidak dikirim tetap tak diketahui, bukan Rp0',
        () async {
      final order = checkoutOrderJson()
        ..remove('diskon_amount')
        ..remove('final_amount');
      final adapter = FakeHttpAdapter(200, checkoutOrderResponse(order));
      final repository = CheckoutRepository(
        client: ApiClient(adapter: adapter),
      );

      final result = await repository.checkout(
        eventId: '1',
        items: const [CheckoutItem(categoryId: '1', qty: 1)],
      );

      expect(result.orderCode, 'ORD-20261128-A1B2C3D4');
      expect(result.totalAmount, 1500000);
      expect(result.discountAmount, isNull);
      expect(result.finalAmount, isNull);
    });
  });
}
