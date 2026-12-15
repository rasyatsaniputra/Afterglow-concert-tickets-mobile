import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/network/api_client.dart';
import 'package:afterglow_mobile/core/network/api_exception.dart';
import 'package:afterglow_mobile/core/network/providers.dart';
import 'package:afterglow_mobile/features/checkout/presentation/checkout_controller.dart';

import '../../support/catalog_fixtures.dart';
import '../../support/checkout_fixtures.dart';
import '../../support/fake_http_adapter.dart';

/// Test provider checkout (tiket 09) lewat seam HTTP: pilih jumlah tiket
/// per kategori dengan validasi kuota, validasi voucher, dan checkout.
void main() {
  ProviderContainer containerFor(FakeHttpAdapter adapter) {
    final container = ProviderContainer(
      overrides: [
        apiClientProvider.overrideWithValue(ApiClient(adapter: adapter)),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  CheckoutController controllerOf(ProviderContainer container, String id) =>
      container.read(checkoutControllerProvider(id).notifier);

  test('memuat detail event untuk sumber kategori tiket', () async {
    final adapter = FakeHttpAdapter(200, eventDetailResponse());
    final container = containerFor(adapter);
    final controller = controllerOf(container, '1');

    await controller.load();

    final state = container.read(checkoutControllerProvider('1'));
    expect(state, isA<CheckoutReady>());
    expect((state as CheckoutReady).detail.categories, hasLength(2));
    expect(adapter.requests.map((r) => Uri.parse(r.url).path).toList(), [
      '/events/1',
    ]);
  });

  test('qty dibatasi kuota tersedia dan maksimum per transaksi', () async {
    final adapter = FakeHttpAdapter(
      200,
      eventDetailResponse(
        eventDetailJson(
          categories: [
            ticketCategoryJson(quotaAvailable: 3, maxPerTransaction: 2),
          ],
        ),
      ),
    );
    final container = containerFor(adapter);
    final controller = controllerOf(container, '1');
    await controller.load();

    // Kena batas maksimum per transaksi (2) sebelum kuota (3).
    // Bertahap: naik-turun dalam batas.
    expect(controller.increment('1'), 1);
    expect(controller.increment('1'), 2);
    expect(controller.increment('1'), 2); // mentok di 2 (maxPerTransaction)
    expect(controller.decrement('1'), 1);
    expect(controller.decrement('1'), 0);
    expect(controller.decrement('1'), 0); // tidak negatif
  });

  test('subtotal mengikuti pilihan tiket per kategori', () async {
    final adapter = FakeHttpAdapter(200, eventDetailResponse());
    final container = containerFor(adapter);
    final controller = controllerOf(container, '1');
    await controller.load();

    expect(controller.subtotal, 0);
    controller.increment('1'); // VIP 1.500.000 × 1
    expect(controller.subtotal, 1500000);
    controller.increment('2'); // Regular 350.000 × 1
    expect(controller.subtotal, 1850000);
    expect(
      (container.read(checkoutControllerProvider('1')) as CheckoutReady)
          .totals
          .finalAmount,
      1850000 + (1850000 * 0.05).round(),
    );
  });

  test('voucher valid: potongan tampil, total menyesuaikan', () async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, eventDetailResponse()),
      FakeResponse(200, voucherValidateResponse()),
    ]);
    final container = containerFor(adapter);
    final controller = controllerOf(container, '1');
    await controller.load();
    controller.increment('1'); // subtotal 1.500.000

    await controller.applyVoucher('soundtixukk');

    final state = container.read(checkoutControllerProvider('1'));
    final ready = state as CheckoutReady;
    expect(ready.voucher?.code, 'SOUNDTIXUKK');
    expect(ready.voucher?.discountAmount, 150000);
    expect(ready.totals.subtotal, 1500000);
    expect(ready.totals.discount, 150000);
    expect(ready.totals.finalAmount, 1417500);

    // Kode dikirim sesuai kontrak backend.
    final request = adapter.requests.last;
    expect(Uri.parse(request.url).path, '/vouchers/validate');
    expect((request.body as Map)['kode_voucher'], 'soundtixukk');
  });

  test('voucher ditolak: state menampilkan alasan dari backend', () async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, eventDetailResponse()),
      FakeResponse(400, {
        'success': false,
        'message': 'Voucher sudah kedaluwarsa atau belum dapat digunakan!',
      }),
    ]);
    final container = containerFor(adapter);
    final controller = controllerOf(container, '1');
    await controller.load();
    controller.increment('1');

    await controller.applyVoucher('LAPSEdit');

    final state = container.read(checkoutControllerProvider('1'));
    expect(state, isA<CheckoutReady>());
    final ready = state as CheckoutReady;
    expect(ready.voucher, isNull);
    expect(
      ready.voucherError?.serverMessage,
      'Voucher sudah kedaluwarsa atau belum dapat digunakan!',
    );
  });

  test('voucher gagal jaringan: jenis error tanpa alasan server', () async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, eventDetailResponse()),
      FakeResponse(-1, <String, Object?>{}),
    ]);
    final container = containerFor(adapter);
    final controller = controllerOf(container, '1');
    await controller.load();
    controller.increment('1');

    await controller.applyVoucher('SOUNDTIXUKK');

    final ready =
        container.read(checkoutControllerProvider('1')) as CheckoutReady;
    expect(ready.voucher, isNull);
    expect(ready.voucherError?.kind, ApiExceptionKind.network);
    expect(ready.voucherError?.serverMessage, isNull);
  });

  test('menghapus voucher: potongan hilang, total kembali penuh', () async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, eventDetailResponse()),
      FakeResponse(200, voucherValidateResponse()),
    ]);
    final container = containerFor(adapter);
    final controller = controllerOf(container, '1');
    await controller.load();
    controller.increment('1');
    await controller.applyVoucher('SOUNDTIXUKK');

    controller.removeVoucher();

    final ready =
        container.read(checkoutControllerProvider('1')) as CheckoutReady;
    expect(ready.voucher, isNull);
    expect(ready.voucherError, isNull);
    expect(ready.totals.discount, 0);
    expect(ready.totals.finalAmount, 1575000);
  });

  test('ubah jumlah dengan voucher terpasang: pratinjau divalidasi ulang',
      () async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, eventDetailResponse()),
      FakeResponse(200, voucherValidateResponse()),
      // Subtotal baru 3.000.000 (2 tiket VIP): potongan 20% = 600.000,
      // biaya 5% dari 2.400.000 = 120.000, total 2.520.000.
      FakeResponse(
        200,
        voucherValidateResponse(
          voucherValidateJson(
            diskonAmount: 600000,
            platformFee: 120000,
            netTicketAmount: 2400000,
            finalAmount: 2520000,
          ),
        ),
      ),
    ]);
    final container = containerFor(adapter);
    final controller = controllerOf(container, '1');
    await controller.load();
    controller.increment('1');
    await controller.applyVoucher('SOUNDTIXUKK');

    controller.increment('1'); // qty 2 → subtotal berubah
    // Rantai validasi ulang berjalan di latar; beri giliran event loop.
    await Future<void>.delayed(const Duration(milliseconds: 10));

    final ready =
        container.read(checkoutControllerProvider('1')) as CheckoutReady;
    expect(ready.voucher?.discountAmount, 600000);
    expect(ready.totals.subtotal, 3000000);
    expect(ready.totals.finalAmount, 2520000);
    // Validasi ulang dikirim dengan subtotal terbaru.
    expect(Uri.parse(adapter.requests.last.url).path, '/vouchers/validate');
    expect((adapter.requests.last.body as Map)['subtotal'], 3000000);
  });

  test('voucher tak lagi berlaku untuk subtotal baru: lepas dengan alasan',
      () async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, eventDetailResponse()),
      FakeResponse(200, voucherValidateResponse()),
      FakeResponse(400, {
        'success': false,
        'message': 'Minimum transaksi untuk voucher ini adalah Rp 1.000.000',
      }),
    ]);
    final container = containerFor(adapter);
    final controller = controllerOf(container, '1');
    await controller.load();
    controller.increment('1');
    await controller.applyVoucher('SOUNDTIXUKK');

    controller.decrement('1'); // subtotal 0 → voucher tak memenuhi minimum
    await Future<void>.delayed(const Duration(milliseconds: 10));

    final ready =
        container.read(checkoutControllerProvider('1')) as CheckoutReady;
    expect(ready.voucher, isNull);
    expect(
      ready.voucherError?.serverMessage,
      'Minimum transaksi untuk voucher ini adalah Rp 1.000.000',
    );
  });

  test('checkout tanpa memilih tiket ditolak sebelum memanggil server',
      () async {
    final adapter = FakeHttpAdapter(200, eventDetailResponse());
    final container = containerFor(adapter);
    final controller = controllerOf(container, '1');
    await controller.load();

    final order = await controller.submit();

    expect(order, isNull);
    expect(container.read(checkoutControllerProvider('1')),
        isA<CheckoutReady>());
    // Tidak ada panggilan checkout ke server.
    expect(adapter.requests, hasLength(1));
  });

  test('checkout sukses: kode order tersimpan di state', () async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, eventDetailResponse()),
      FakeResponse(200, checkoutOrderResponse()),
    ]);
    final container = containerFor(adapter);
    final controller = controllerOf(container, '1');
    await controller.load();
    controller.increment('1');

    final order = await controller.submit();

    expect(order?.orderCode, 'ORD-20261128-A1B2C3D4');
    final ready =
        container.read(checkoutControllerProvider('1')) as CheckoutReady;
    expect(ready.completedOrder?.orderCode, 'ORD-20261128-A1B2C3D4');
    expect(Uri.parse(adapter.requests.last.url).path, '/orders/checkout');
  });

  test('checkout gagal kuota: state menampilkan alasan dari backend',
      () async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, eventDetailResponse()),
      FakeResponse(409, {
        'success': false,
        'message': 'Kuota tiket kategori "VIP Front Row" tidak mencukupi. '
            'Sisa tiket tersedia: 0',
      }),
    ]);
    final container = containerFor(adapter);
    final controller = controllerOf(container, '1');
    await controller.load();
    controller.increment('1');

    final order = await controller.submit();

    expect(order, isNull);
    final ready =
        container.read(checkoutControllerProvider('1')) as CheckoutReady;
    expect(ready.submitError?.serverMessage, contains('Sisa tiket tersedia: 0'));
    expect(ready.submitting, isFalse);
  });

  test('checkout gagal server: jenis error tanpa alasan server', () async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, eventDetailResponse()),
      FakeResponse(500, {'success': false}),
    ]);
    final container = containerFor(adapter);
    final controller = controllerOf(container, '1');
    await controller.load();
    controller.increment('1');

    final order = await controller.submit();

    expect(order, isNull);
    final ready =
        container.read(checkoutControllerProvider('1')) as CheckoutReady;
    expect(ready.submitError?.kind, ApiExceptionKind.server);
    expect(ready.submitError?.serverMessage, isNull);
  });

  test('checkout respons tanpa kode order: gagal server, bukan pesanan',
      () async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, eventDetailResponse()),
      FakeResponse(
        200,
        checkoutOrderResponse(checkoutOrderJson()..remove('order_code')),
      ),
    ]);
    final container = containerFor(adapter);
    final controller = controllerOf(container, '1');
    await controller.load();
    controller.increment('1');

    final order = await controller.submit();

    expect(order, isNull);
    final ready =
        container.read(checkoutControllerProvider('1')) as CheckoutReady;
    expect(ready.submitError?.kind, ApiExceptionKind.server);
    expect(ready.completedOrder, isNull);
  });

  test('muat ulang mengembalikan pilihan ke awal', () async {
    final adapter = FakeHttpAdapter(200, eventDetailResponse());
    final container = containerFor(adapter);
    final controller = controllerOf(container, '1');
    await controller.load();
    controller.increment('1');

    await controller.load();

    final ready =
        container.read(checkoutControllerProvider('1')) as CheckoutReady;
    expect(ready.quantities.values.every((q) => q == 0), isTrue);
    expect(controller.subtotal, 0);
  });
}
