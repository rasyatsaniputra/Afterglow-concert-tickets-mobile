import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/presentation/gradient_cta.dart';

import '../../support/catalog_fixtures.dart';
import '../../support/checkout_fixtures.dart';
import '../../support/eticket_fixtures.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

/// Alur halaman checkout (tiket 09) lewat seam HTTP: pilih jumlah tiket
/// per kategori, validasi voucher (valid → potongan tampil; ditolak →
/// alasan tampil), checkout → layar ringkasan kode order, serta state
/// error kuota/server. Navigasi diuji lewat router penuh.
void main() {
  Future<void> pumpCheckout(
    WidgetTester tester,
    FakeHttpAdapter adapter, {
    String eventId = '1',
  }) => pumpAfterglowApp(tester, adapter: adapter, location: '/checkout/$eventId');

  Future<void> scrollTo(WidgetTester tester, Finder finder) =>
      tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).first,
      );

  testWidgets('memuat kategori tiket dengan stepper jumlah dan harga', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter(200, eventDetailResponse());

    await pumpCheckout(tester, adapter);

    // Redesign-04: judul display uppercase di kepala layar.
    expect(find.text('SOUNDTIX FEST 2026: THE GRAND STAGE'), findsOneWidget);
    expect(find.byKey(const Key('checkoutCategory_1')), findsOneWidget);
    expect(find.byKey(const Key('checkoutCategory_2')), findsOneWidget);
    // Nilai jumlah awal 0 dan tombol naik tersedia.
    expect(find.byKey(const Key('checkoutQtyValue_1')), findsOneWidget);
    expect(find.text('0'), findsNWidgets(2));
    // Ringkasan kosong: tombol checkout terkunci + petunjuk pilih tiket.
    expect(find.text('Pilih tiket terlebih dulu.'), findsOneWidget);
    expect(
      find.byKey(const Key('checkoutPlaceOrderButton')),
      findsOneWidget,
    );
    final button = tester.widget<GradientCta>(
      find.byKey(const Key('checkoutPlaceOrderButton')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('pilih jumlah tiket: subtotal, biaya, dan total tampil', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter(200, eventDetailResponse());
    await pumpCheckout(tester, adapter);

    await tester.tap(find.byKey(const Key('checkoutQtyPlus_1')));
    await tester.pumpAndSettle();
    // VIP 1.500.000 × 1 → biaya 5% = 75.000 → total 1.575.000.
    expect(find.text('Rp 1.500.000'), findsWidgets);
    // EyebrowLabel merender uppercase (redesign-04).
    await scrollTo(tester, find.text('RINGKASAN PESANAN'));
    expect(find.text('Subtotal'), findsOneWidget);
    expect(find.text('Rp 1.500.000'), findsWidgets);
    expect(find.text('Rp 75.000'), findsOneWidget);
    // Redesign-04: total juga menonjol di bar bawah sebelum CTA.
    expect(find.text('Rp 1.575.000'), findsWidgets);

    // Tombol checkout aktif.
    final button = tester.widget<GradientCta>(
      find.byKey(const Key('checkoutPlaceOrderButton')),
    );
    expect(button.onPressed, isNotNull);
  });

  testWidgets('stepper mentok di batas kuota kategori', (tester) async {
    final adapter = FakeHttpAdapter(
      200,
      eventDetailResponse(
        eventDetailJson(
          categories: [
            ticketCategoryJson(id: 1, quotaAvailable: 1, maxPerTransaction: 4),
          ],
        ),
      ),
    );
    await pumpCheckout(tester, adapter);

    await tester.tap(find.byKey(const Key('checkoutQtyPlus_1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('checkoutQtyValue_1')), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    // Mentok: tombol naik nonaktif karena kuota 1.
    final plus = tester.widget<IconButton>(
      find.byKey(const Key('checkoutQtyPlus_1')),
    );
    expect(plus.onPressed, isNull);
  });

  testWidgets('kategori habis: stepper diganti penanda habis', (tester) async {
    final adapter = FakeHttpAdapter(
      200,
      eventDetailResponse(
        eventDetailJson(
          categories: [
            ticketCategoryJson(id: 1, name: 'Regular', quotaAvailable: 0),
          ],
        ),
      ),
    );
    await pumpCheckout(tester, adapter);

    expect(find.text('Habis'), findsOneWidget);
    expect(find.byKey(const Key('checkoutQtyMinus_1')), findsNothing);
    expect(find.byKey(const Key('checkoutQtyPlus_1')), findsNothing);
  });

  testWidgets('voucher valid: potongan tampil dan total menyesuaikan', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, eventDetailResponse()),
      FakeResponse(200, voucherValidateResponse()),
    ]);
    await pumpCheckout(tester, adapter);
    await tester.tap(find.byKey(const Key('checkoutQtyPlus_1')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('checkoutVoucherField')),
      'SOUNDTIXUKK',
    );
    await tester.pump();
    // Header redesign-04 lebih tinggi: tombol Terapkan digulir ke tampilan
    // dulu supaya tap tidak meleset ke viewport yang terpotong.
    await tester.ensureVisible(
      find.byKey(const Key('checkoutVoucherApplyButton')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('checkoutVoucherApplyButton')));
    await tester.pumpAndSettle();

    expect(find.text('Voucher SOUNDTIXUKK diterapkan'), findsOneWidget);
    await scrollTo(tester, find.text('Potongan voucher'));
    expect(find.text('− Rp 150.000'), findsOneWidget);
    // Total: 1.500.000 − 150.000 + 67.500 = 1.417.500. Redesign-04: total
    // tampil di kartu ringkasan DAN menonjol di bar bawah sebelum CTA.
    expect(find.text('Rp 1.417.500'), findsWidgets);
    expect(find.byKey(const Key('checkoutBottomTotal')), findsOneWidget);
    // Kode dikirim ke endpoint validasi.
    final request = adapter.requests.last;
    expect(Uri.parse(request.url).path, '/vouchers/validate');
    expect((request.body as Map)['kode_voucher'], 'SOUNDTIXUKK');
  });

  testWidgets('voucher ditolak: alasan dari backend tampil', (tester) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, eventDetailResponse()),
      FakeResponse(400, {
        'success': false,
        'message': 'Voucher sudah kedaluwarsa atau belum dapat digunakan!',
      }),
    ]);
    await pumpCheckout(tester, adapter);
    await tester.tap(find.byKey(const Key('checkoutQtyPlus_1')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('checkoutVoucherField')),
      'LAPSED',
    );
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(const Key('checkoutVoucherApplyButton')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('checkoutVoucherApplyButton')));
    await tester.pumpAndSettle();

    expect(
      find.text('Voucher sudah kedaluwarsa atau belum dapat digunakan!'),
      findsOneWidget,
    );
    expect(find.text('Voucher LAPSED diterapkan'), findsNothing);
  });

  testWidgets('checkout sukses: layar ringkasan menampilkan kode order', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, eventDetailResponse()),
      FakeResponse(200, checkoutOrderResponse()),
    ]);
    await pumpCheckout(tester, adapter);
    await tester.tap(find.byKey(const Key('checkoutQtyPlus_1')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('checkoutPlaceOrderButton')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('checkoutSuccessOrderCode')), findsOneWidget);
    expect(find.text('ORD-20261128-A1B2C3D4'), findsOneWidget);
    expect(find.text('Menunggu pembayaran'), findsOneWidget);
    // Ringkasan dari respons server: total yang harus dibayar.
    expect(find.text('Total bayar'), findsOneWidget);
    expect(find.text('Rp 1.417.500'), findsOneWidget);
    // Tombol ke order aktif (tiket 10) dan kembali ke katalog tersedia.
    await tester.scrollUntilVisible(
      find.byKey(const Key('checkoutSuccessOrderActiveButton')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.byKey(const Key('checkoutSuccessOrderActiveButton')),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('checkoutSuccessBackButton')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('checkoutSuccessBackButton')), findsOneWidget);
    // Redesign-04: CTA sekunder "Lihat Tiket" ke daftar tiket tersedia.
    await tester.scrollUntilVisible(
      find.byKey(const Key('checkoutSuccessViewTicketButton')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.byKey(const Key('checkoutSuccessViewTicketButton')),
      findsOneWidget,
    );
    expect(find.text('Lihat Tiket'), findsOneWidget);

    final request = adapter.requests.last;
    expect(Uri.parse(request.url).path, '/orders/checkout');
    expect((request.body as Map)['items'], [
      {'category_id': '1', 'qty': 1},
    ]);
  });

  testWidgets('sukses: CTA Lihat Tiket membuka daftar tiket', (tester) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, eventDetailResponse()),
      FakeResponse(200, checkoutOrderResponse()),
      FakeResponse(200, ticketListResponse()),
    ]);
    await pumpCheckout(tester, adapter);
    await tester.tap(find.byKey(const Key('checkoutQtyPlus_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('checkoutPlaceOrderButton')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('checkoutSuccessOrderCode')), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('checkoutSuccessViewTicketButton')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('checkoutSuccessViewTicketButton')));
    await tester.pumpAndSettle();

    // Sampai di tab Tiket (daftar, bukan detail — kode tiket terbit
    // setelah lunas): TabBar 3 segmen redesign-02 dan kartu tiket tampil.
    expect(find.byKey(const Key('ticketsTabBar')), findsOneWidget);
    expect(
      find.byKey(const Key('ticketCode_TKT-0123456789ABCDEF01234567')),
      findsOneWidget,
    );
    final request = adapter.requests.last;
    expect(Uri.parse(request.url).path, '/tickets/');
  });

  testWidgets('checkout respons tanpa kode order: gagal server, bukan sukses',
      (tester) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, eventDetailResponse()),
      FakeResponse(
        200,
        checkoutOrderResponse(checkoutOrderJson()..remove('order_code')),
      ),
    ]);
    await pumpCheckout(tester, adapter);
    await tester.tap(find.byKey(const Key('checkoutQtyPlus_1')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('checkoutPlaceOrderButton')));
    await tester.pumpAndSettle();

    // Kegagalan server tampil dengan pesan yang ada — bukan layar sukses
    // dengan kode kosong (temuan audit 06).
    await scrollTo(
      tester,
      find.text('Server sedang bermasalah. Coba lagi nanti.'),
    );
    expect(
      find.text('Server sedang bermasalah. Coba lagi nanti.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('checkoutSuccessOrderCode')), findsNothing);
  });

  testWidgets('checkout gagal kuota: alasan tampil, tetap di halaman', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, eventDetailResponse()),
      FakeResponse(409, {
        'success': false,
        'message': 'Kuota tiket kategori "VIP Front Row" tidak mencukupi. '
            'Sisa tiket tersedia: 0',
      }),
    ]);
    await pumpCheckout(tester, adapter);
    await tester.tap(find.byKey(const Key('checkoutQtyPlus_1')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('checkoutPlaceOrderButton')));
    await tester.pumpAndSettle();

    await scrollTo(tester, find.textContaining('Sisa tiket tersedia: 0'));
    expect(find.textContaining('Sisa tiket tersedia: 0'), findsOneWidget);
    // Tetap di halaman checkout.
    expect(find.byKey(const Key('checkoutPlaceOrderButton')), findsOneWidget);
    expect(
      find.byKey(const Key('checkoutSuccessOrderCode')),
      findsNothing,
    );
  });

  testWidgets('checkout gagal server: pesan jelas', (tester) async {
    final adapter = FakeHttpAdapter.queue([
      FakeResponse(200, eventDetailResponse()),
      FakeResponse(500, {'success': false}),
    ]);
    await pumpCheckout(tester, adapter);
    await tester.tap(find.byKey(const Key('checkoutQtyPlus_1')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('checkoutPlaceOrderButton')));
    await tester.pumpAndSettle();

    await scrollTo(tester, find.text('Server sedang bermasalah. Coba lagi nanti.'));
    expect(
      find.text('Server sedang bermasalah. Coba lagi nanti.'),
      findsOneWidget,
    );
  });
}
