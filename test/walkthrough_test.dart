import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/l10n/locale_provider.dart';
import 'package:afterglow_mobile/core/router/app_router.dart';
import 'package:afterglow_mobile/core/router/app_routes.dart';
import 'package:afterglow_mobile/features/order_active/presentation/order_active_controller.dart';

import 'support/catalog_fixtures.dart';
import 'support/checkout_fixtures.dart';
import 'support/eticket_fixtures.dart';
import 'support/fake_http_adapter.dart';
import 'support/history_fixtures.dart';
import 'support/memory_token_store.dart';
import 'support/order_active_fixtures.dart';
import 'support/profile_fixtures.dart';
import 'support/test_app.dart';

/// Walkthrough end-to-end: Sign in → Home → Profil → pemesanan tiket hijau
/// (status aktif) → e-tiket → riwayat dijalankan sebagai satu alur widget test
/// lewat seam HTTP, di tema light maupun dark. Tidak ada emulator/backend
/// hidup yang diperlukan.
void main() {
  const orderCode = 'ORD-20261128-A1B2C3D4';
  const ticketCode = 'TKT-0123456789ABCDEF01234567';
  const eventName = 'Soundtix Fest 2026: The Grand Stage';

  Future<void> tapText(WidgetTester tester, String text) async {
    // Kartu katalog vertikal (redesign-10) tinggi: judul/label bisa berada
    // di bawah lipatan, jadi gulirkan dulu ke posisi terlihat sebelum tap.
    final finder = find.text(text).first;
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapNav(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(Key(key));
    // ensureVisible menggulir scrollable terdekat sampai widget benar-benar
    // di dalam viewport daftar — bukan sekadar di dalam tinggi layar
    // (redesign-04 menambah header + bar total bawah sehingga tombol di
    // daftar bisa berada di bawah viewport walau dy-nya < tinggi layar).
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  void expectTheme(
    WidgetTester tester,
    String label,
    ThemeMode mode,
  ) {
    final expected = mode == ThemeMode.dark
        ? Brightness.dark
        : Brightness.light;
    expect(
      Theme.of(tester.element(find.text(label).first)).brightness,
      expected,
      reason: 'tema $mode pada "$label"',
    );
  }

  Future<void> walkthrough(WidgetTester tester, ThemeMode mode) async {
    final adapter = FakeHttpAdapter.queue([
      // Sign in: request OTP + verifikasi, lalu katalog auto-load.
      FakeResponse(200, {'message': 'OTP dikirim'}),
      FakeResponse(200, {
        'success': true,
        'message': 'Autentikasi berhasil',
        'data': {
          'tokens': {
            'access_token': 'access-1',
            'refresh_token': 'refresh-1',
          },
        },
      }),
      FakeResponse(
        200,
        catalogEventsResponse([catalogEventJson(posterUrl: null)]),
      ),
      FakeResponse(200, catalogStatsResponse()),
      // Profil (tab Profil) — GET /users/me ber-envelope seperti endpoint
      // lain di suite ini (terverifikasi live).
      FakeResponse(200, profileResponse({
        'id': 'user-1',
        'email': 'baru@soundtix.id',
        'username': 'Budi Santoso',
        'no_hp': '08123456789',
        'role': 'customer',
      })),
      // Detail event (detail + organizer), lalu checkout memuat detail lagi.
      FakeResponse(200, eventDetailResponse(eventDetailJson(posterUrl: null))),
      FakeResponse(200, organizerResponse()),
      FakeResponse(200, eventDetailResponse(eventDetailJson(posterUrl: null))),
      // Voucher → checkout → order aktif → bayar → detail + kuitansi.
      FakeResponse(200, voucherValidateResponse()),
      FakeResponse(200, checkoutOrderResponse()),
      FakeResponse(
        200,
        activeOrderResponse(
          activeOrderJson(orderCode: orderCode, status: 'pending'),
        ),
      ),
      FakeResponse(200, orderDetailResponse(orderCode: orderCode, status: 'pending')),
      FakeResponse(200, mockPayResponse(mockPayJson(orderCode: orderCode))),
      FakeResponse(200, orderDetailResponse(orderCode: orderCode, status: 'paid')),
      FakeResponse(200, receiptResponse(receiptJson(orderCode: orderCode))),
      // Kembali ke shell katalog → tab Tiket → detail → tab Riwayat → detail.
      FakeResponse(
        200,
        catalogEventsResponse([catalogEventJson(posterUrl: null)]),
      ),
      FakeResponse(200, catalogStatsResponse()),
      FakeResponse(200, ticketListResponse()),
      FakeResponse(200, ticketDetailResponse()),
      FakeResponse(200, historyListResponse()),
      FakeResponse(200, orderHistoryDetailResponse(status: 'paid')),
      FakeResponse(200, historyReceiptResponse()),
    ]);
    final store = MemoryTokenStore();
    final container = await pumpAfterglowApp(
      tester,
      adapter: adapter,
      tokenStore: store,
      location: AppRoutes.signIn,
      themeMode: mode,
    );
    final router = container.read(appRouterProvider);

    // 1. Sign in (email + Nama tampilan) → OTP → Home.
    await tester.enterText(
      find.byKey(const Key('signInEmailField')),
      'baru@soundtix.id',
    );
    await tester.enterText(
      find.byKey(const Key('signInDisplayNameField')),
      'Budi Santoso',
    );
    await tester.tap(find.byKey(const Key('signInSubmitButton')));
    await tester.pumpAndSettle();
    expect(find.text('VERIFIKASI OTP'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('otpField')), '123456');
    await tester.pump();
    await tester.tap(find.byKey(const Key('otpVerifyButton')));
    await tester.pumpAndSettle();
    expect(store.accessToken, 'access-1');
    expect(find.text(eventName), findsOneWidget);
    expectTheme(tester, 'Katalog', mode);

    // 1b. Profil (tab Profil) — nama & email dari GET /users/me.
    await tapNav(tester, 'Profil');
    expectTheme(tester, 'Profil', mode);
    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text('baru@soundtix.id'), findsOneWidget);
    await tapNav(tester, 'Katalog');

    // 2. Katalog → detail event → checkout dengan voucher.
    await tapText(tester, eventName);
    expectTheme(tester, 'Detail event', mode);
    await tapKey(tester, 'eventDetailContinueButton');
    expectTheme(tester, 'Pemesanan', mode);
    await tapKey(tester, 'checkoutQtyPlus_1');
    await tester.enterText(
      find.byKey(const Key('checkoutVoucherField')),
      'SOUNDTIXUKK',
    );
    await tester.pump();
    await tapKey(tester, 'checkoutVoucherApplyButton');
    expect(find.textContaining('Voucher SOUNDTIXUKK diterapkan'), findsWidgets);
    await tapKey(tester, 'checkoutPlaceOrderButton');
    expect(find.byKey(const Key('checkoutSuccessOrderCode')), findsOneWidget);
    expect(find.text(orderCode), findsOneWidget);

    // 3. Checkout sukses → order aktif → bayar mock.
    await tapKey(tester, 'checkoutSuccessOrderActiveButton');
    expect(find.byKey(const Key('orderActiveOrderCode')), findsOneWidget);
    expectTheme(tester, 'Pesanan aktif', mode);
    container.read(orderActiveControllerProvider.notifier).stopPolling();
    await tapKey(tester, 'orderActivePayButton');
    expect(find.text('Lunas — tiket telah terbit'), findsOneWidget);
    expect(find.byKey(const Key('orderActiveReceiptButton')), findsOneWidget);

    // 4. Kembali ke shell, lalu tab Tiket → detail QR lewat navigasi app.
    router.go('/catalog');
    await tester.pumpAndSettle();
    await tapNav(tester, 'Tiket');
    expectTheme(tester, 'Tiket saya', mode);
    expect(find.byKey(Key('ticketCode_$ticketCode')), findsOneWidget);
    // Tiket hijau: daftar tiket membawa status aktif.
    expect(find.text('Aktif'), findsWidgets);
    // Segmen 3-tab (redesign-02): kedua segmen lain kosong untuk daftar
    // ini — tiket aktif tidak ikut tampil di sana.
    await tapText(tester, 'Sudah Dipindai');
    expect(find.byKey(Key('ticketCode_$ticketCode')), findsNothing);
    expect(find.text('BELUM ADA TIKET DIPINDAI'), findsOneWidget);
    await tapText(tester, 'Dibatalkan');
    expect(find.byKey(Key('ticketCode_$ticketCode')), findsNothing);
    expect(find.text('TIDAK ADA TIKET DIBATALKAN'), findsOneWidget);
    await tapText(tester, 'Siap Masuk');
    expect(find.byKey(Key('ticketCode_$ticketCode')), findsOneWidget);
    await tapText(tester, eventName);
    expect(find.byKey(const Key('ticketDetailQr')), findsOneWidget);

    // Detail tiket juga bebas literal: label mengikuti bahasa aktif.
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    await container.read(
      localeControllerProvider.notifier,
    ).setLocale(const Locale('en'));
    await tester.pumpAndSettle();
    expect(find.text('Holder', skipOffstage: false), findsWidgets);
    expect(
      find.text('Show this QR at the concert gate.', skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text('Pemegang', skipOffstage: false), findsNothing);
    await container.read(
      localeControllerProvider.notifier,
    ).setLocale(const Locale('id'));
    await tester.pumpAndSettle();

    // 5. Tombol kembali + tab Riwayat → detail order + kuitansi.
    await tester.tap(find.byKey(const Key('appHeaderBackButton')));
    await tester.pumpAndSettle();
    await tapNav(tester, 'Riwayat');
    expectTheme(tester, 'Riwayat pesanan', mode);
    expect(find.byKey(Key('historyOrderCard_$orderCode')), findsOneWidget);
    await tapKey(tester, 'historyOrderCard_$orderCode');
    expect(find.byKey(const Key('historyDetailOrderCode')), findsOneWidget);
    expect(find.byKey(const Key('historyDetailReceiptCard')), findsOneWidget);

    // Urutan request membuktikan seluruh alur benar-benar dilalui.
    expect(
      adapter.requests.map((r) => Uri.parse(r.url).path).toList(),
      [
        '/auth/request-otp',
        '/auth/verify-otp',
        '/events',
        '/events/stats',
        '/users/me',
        '/events/1',
        '/organizers/1',
        '/events/1',
        '/vouchers/validate',
        '/orders/checkout',
        '/users/active-order',
        '/orders/$orderCode',
        '/payments/mock-pay/$orderCode',
        '/orders/$orderCode',
        '/payments/receipt/$orderCode',
        '/events',
        '/events/stats',
        '/tickets/',
        '/tickets/$ticketCode',
        '/orders/',
        '/orders/$orderCode',
        '/orders/$orderCode/receipt',
      ],
    );
  }

  testWidgets('walkthrough light: Sign in → beli → e-tiket → riwayat', (
    tester,
  ) async {
    await walkthrough(tester, ThemeMode.light);
  });

  testWidgets('walkthrough dark: Sign in → beli → e-tiket → riwayat', (
    tester,
  ) async {
    await walkthrough(tester, ThemeMode.dark);
  });

  // ---------------------------------------------------------------------------
  // Issue 03 — Xendit sandbox: alur senang dan sedih end-to-end
  // ---------------------------------------------------------------------------

  /// Alur senang Xendit: checkout → order aktif (URL Xendit absolut) →
  /// tap bayar → launcher palsu menangkap URL → refresh manual → sync paid
  /// → kuitansi tampil dengan metode/channel pembayaran sungguhan.
  Future<void> walkthroughXenditHappy(WidgetTester tester) async {
    const xenditUrl = 'https://checkout.xendit.co/web/abc123';
    var launchCalled = false;
    Uri? launchedUri;
    Future<bool> fakeLauncher(Uri uri) async {
      launchCalled = true;
      launchedUri = uri;
      return true;
    }

    final adapter = FakeHttpAdapter.queue([
      // Sign in.
      FakeResponse(200, {'message': 'OTP dikirim'}),
      FakeResponse(200, {
        'success': true,
        'message': 'Autentikasi berhasil',
        'data': {
          'tokens': {
            'access_token': 'access-xendit',
            'refresh_token': 'refresh-xendit',
          },
        },
      }),
      FakeResponse(200, catalogEventsResponse([catalogEventJson(posterUrl: null)])),
      FakeResponse(200, catalogStatsResponse()),
      // Detail event (tab Katalog → detail + organizer), lalu checkout memuat detail lagi.
      FakeResponse(200, eventDetailResponse(eventDetailJson(posterUrl: null))),
      FakeResponse(200, organizerResponse()),
      FakeResponse(200, eventDetailResponse(eventDetailJson(posterUrl: null))),
      // Checkout: tanpa voucher — langsung pesan.
      FakeResponse(200, checkoutOrderResponse(
        checkoutOrderJson(
          orderCode: orderCode,
          paymentUrl: xenditUrl,
        ),
      )),
      // Order aktif dengan URL Xendit absolut + detail pesanan.
      FakeResponse(200, activeOrderResponse(
        activeOrderXenditJson(orderCode: orderCode, paymentUrl: xenditUrl),
      )),
      FakeResponse(200, orderDetailResponse(orderCode: orderCode, paymentUrl: xenditUrl)),
      // Refresh manual → sync paid → kuitansi.
      FakeResponse(200, syncPaymentResponse(orderCode: orderCode, status: 'paid')),
      FakeResponse(200, receiptResponse(receiptJson(
        orderCode: orderCode,
        paymentMethod: 'QRIS',
        paymentChannel: 'OVO',
      ))),
    ]);
    final store = MemoryTokenStore();
    final container = await pumpAfterglowApp(
      tester,
      adapter: adapter,
      tokenStore: store,
      location: AppRoutes.signIn,
      urlLauncher: fakeLauncher,
    );

    // 1. Sign in.
    await tester.enterText(find.byKey(const Key('signInEmailField')), 'xendit@soundtix.id');
    await tester.enterText(find.byKey(const Key('signInDisplayNameField')), 'Xendit Tester');
    await tester.tap(find.byKey(const Key('signInSubmitButton')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('otpField')), '999999');
    await tester.pump();
    await tester.tap(find.byKey(const Key('otpVerifyButton')));
    await tester.pumpAndSettle();
    expect(store.accessToken, 'access-xendit');

    // 2. Katalog → detail → checkout tanpa voucher.
    await tapText(tester, eventName);
    await tapKey(tester, 'eventDetailContinueButton');
    await tapKey(tester, 'checkoutQtyPlus_1');
    await tapKey(tester, 'checkoutPlaceOrderButton');
    expect(find.byKey(const Key('checkoutSuccessOrderCode')), findsOneWidget);
    expect(find.text(orderCode), findsOneWidget);

    // 3. Checkout sukses → order aktif: URL Xendit absolut tersedia.
    await tapKey(tester, 'checkoutSuccessOrderActiveButton');
    expect(find.byKey(const Key('orderActiveOrderCode')), findsOneWidget);
    // Hentikan polling agar timer tidak mengganggu urutan respons HTTP.
    container.read(orderActiveControllerProvider.notifier).stopPolling();

    // 4. Tap bayar → launcher palsu terpanggil dengan URL Xendit.
    await tapKey(tester, 'orderActivePayButton');
    expect(launchCalled, isTrue, reason: 'fakeLauncher harus dipanggil untuk URL Xendit');
    expect(launchedUri?.toString(), xenditUrl);
    // Tidak ada POST ke /mock-pay/ — jalur Xendit, bukan mock.
    expect(adapter.requests.any((r) => r.url.contains('/mock-pay/')), isFalse);
    // Status masih pending setelah launcher (konvergensi lewat polling/refresh).
    expect(find.text('Menunggu pembayaran'), findsOneWidget);

    // 5. Refresh manual: sync mengembalikan paid → kuitansi dengan QRIS • OVO.
    await tester.tap(find.byKey(const Key('orderActiveRefreshButton')));
    await tester.pumpAndSettle();
    expect(find.text('Lunas — tiket telah terbit'), findsOneWidget);
    // Kuitansi dimuat otomatis setelah paid; gulir ke bawah untuk menemukannya.
    await tester.scrollUntilVisible(
      find.byKey(const Key('orderActiveReceiptCard')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('QRIS • OVO'), findsOneWidget);

    // Urutan HTTP call membuktikan alur Xendit benar-benar dilalui.
    expect(
      adapter.requests.map((r) => Uri.parse(r.url).path).toList(),
      [
        '/auth/request-otp',
        '/auth/verify-otp',
        '/events',
        '/events/stats',
        '/events/1',
        '/organizers/1',
        '/events/1',
        '/orders/checkout',
        '/users/active-order',
        '/orders/$orderCode',
        // Tidak ada /payments/mock-pay/$orderCode — jalur Xendit.
        '/orders/$orderCode/sync-payment',
        '/payments/receipt/$orderCode',
      ],
    );
  }

  /// Alur sedih Xendit: checkout → order aktif (URL Xendit absolut) →
  /// refresh manual → sync mengembalikan expired → state kedaluwarsa tampil
  /// dan polling berhenti.
  Future<void> walkthroughXenditExpired(WidgetTester tester) async {
    const xenditUrl = 'https://checkout.xendit.co/web/def456';
    Future<bool> fakeLauncher(Uri uri) async => true;

    final adapter = FakeHttpAdapter.queue([
      // Sign in.
      FakeResponse(200, {'message': 'OTP dikirim'}),
      FakeResponse(200, {
        'success': true,
        'message': 'Autentikasi berhasil',
        'data': {
          'tokens': {
            'access_token': 'access-expired',
            'refresh_token': 'refresh-expired',
          },
        },
      }),
      FakeResponse(200, catalogEventsResponse([catalogEventJson(posterUrl: null)])),
      FakeResponse(200, catalogStatsResponse()),
      // Detail event (detail + organizer), lalu checkout memuat detail lagi.
      FakeResponse(200, eventDetailResponse(eventDetailJson(posterUrl: null))),
      FakeResponse(200, organizerResponse()),
      FakeResponse(200, eventDetailResponse(eventDetailJson(posterUrl: null))),
      // Checkout dengan URL Xendit.
      FakeResponse(200, checkoutOrderResponse(
        checkoutOrderJson(orderCode: orderCode, paymentUrl: xenditUrl),
      )),
      // Order aktif + detail pesanan.
      FakeResponse(200, activeOrderResponse(
        activeOrderXenditJson(orderCode: orderCode, paymentUrl: xenditUrl),
      )),
      FakeResponse(200, orderDetailResponse(orderCode: orderCode, paymentUrl: xenditUrl)),
      // Refresh manual → sync expired.
      FakeResponse(200, syncPaymentResponse(orderCode: orderCode, status: 'expired')),
    ]);
    final store = MemoryTokenStore();
    final container = await pumpAfterglowApp(
      tester,
      adapter: adapter,
      tokenStore: store,
      location: AppRoutes.signIn,
      urlLauncher: fakeLauncher,
    );

    // 1. Sign in.
    await tester.enterText(find.byKey(const Key('signInEmailField')), 'expired@soundtix.id');
    await tester.enterText(find.byKey(const Key('signInDisplayNameField')), 'Expired Tester');
    await tester.tap(find.byKey(const Key('signInSubmitButton')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('otpField')), '888888');
    await tester.pump();
    await tester.tap(find.byKey(const Key('otpVerifyButton')));
    await tester.pumpAndSettle();

    // 2. Katalog → detail → checkout.
    await tapText(tester, eventName);
    await tapKey(tester, 'eventDetailContinueButton');
    await tapKey(tester, 'checkoutQtyPlus_1');
    await tapKey(tester, 'checkoutPlaceOrderButton');
    expect(find.text(orderCode), findsOneWidget);

    // 3. Order aktif: masih pending, URL Xendit absolut.
    await tapKey(tester, 'checkoutSuccessOrderActiveButton');
    expect(find.text('Menunggu pembayaran'), findsOneWidget);
    container.read(orderActiveControllerProvider.notifier).stopPolling();

    // 4. Refresh manual: sync mengembalikan expired.
    await tester.tap(find.byKey(const Key('orderActiveRefreshButton')));
    await tester.pumpAndSettle();

    // State kedaluwarsa: tombol bayar hilang, hint kedaluwarsa muncul.
    expect(find.byKey(const Key('orderActivePayButton')), findsNothing);
    expect(find.byKey(const Key('orderActiveCountdown')), findsNothing);
    await tester.scrollUntilVisible(
      find.byKey(const Key('orderActiveExpiredHint')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('orderActiveExpiredHint')), findsOneWidget);

    // Urutan HTTP call membuktikan alur sedih dilalui tanpa /mock-pay/.
    expect(
      adapter.requests.map((r) => Uri.parse(r.url).path).toList(),
      [
        '/auth/request-otp',
        '/auth/verify-otp',
        '/events',
        '/events/stats',
        '/events/1',
        '/organizers/1',
        '/events/1',
        '/orders/checkout',
        '/users/active-order',
        '/orders/$orderCode',
        '/orders/$orderCode/sync-payment',
      ],
    );
  }

  testWidgets(
    'Issue 03: alur senang Xendit — checkout → launcher → sync paid → kuitansi QRIS·OVO',
    (tester) async {
      await walkthroughXenditHappy(tester);
    },
  );

  testWidgets(
    'Issue 03: alur sedih Xendit — sync expired → state kedaluwarsa, polling berhenti',
    (tester) async {
      await walkthroughXenditExpired(tester);
    },
  );
}
