// Walkthrough visual branding-01: menjalankan aplikasi ASLI (provider nyata,
// backend publik) di perangkat Android dan mengambil screenshot tiap tahap
// untuk verifikasi visual dark + light.
//
// Dijalankan lewat:
//   flutter drive -d <id> --driver=test_driver/integration_test.dart \
//     --target=integration_test/walkthrough_visual.dart --screenshot=<dir>
//
// Screenshot tiap tahap dituliskan flutter drive ke berkas <dir>/<nama>.png
// di host (driver extended, callback onScreenshot).
//
// Tema mengikuti setting sistem perangkat — jalankan ulang dengan
// `adb shell cmd uimode night yes/no` untuk kedua mode.
//
// Catatan cakupan: pembayaran mock ditolak backend publik (Dev Guard —
// 404 di production), sehingga tahap bayar diganti pemeriksaan layar
// order aktif + e-tiket/riwayat dari data seed (tiket & order lunas
// milik akun demo buyer@soundtix.id).
library;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:afterglow_mobile/core/config/app_config.dart';
import 'package:afterglow_mobile/core/l10n/locale_provider.dart';
import 'package:afterglow_mobile/core/router/app_router.dart';
import 'package:afterglow_mobile/core/router/app_routes.dart';
import 'package:afterglow_mobile/main.dart';

/// Target alur: event pemeriksaan yang pasti ada di data seed.
const _eventName = 'Soundtix Fest 2026: The Grand Stage';
const _email = 'buyer@soundtix.id';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('walkthrough visual Penonton (tema perangkat)', (tester) async {
    Future<void> settle() async {
      for (var i = 0; i < 24; i++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
    }

    Future<void> shot(String name) async {
      await tester.pump(const Duration(milliseconds: 100));
      await binding.takeScreenshot(name);
    }

    Future<void> pumpUntilFound(
      Finder finder,
      Duration timeout, {
      bool scroll = false,
    }) async {
      final end = DateTime.now().add(timeout);
      // Arah gulir bergantian setiap 5 percobaan: ke bawah dulu, lalu naik,
      // supaya target di bawah maupun atas daftar sama-sama terjangkau.
      var attempt = 0;
      while (DateTime.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 250));
        if (finder.evaluate().isNotEmpty) return;
        if (scroll) {
          final vertical = find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          );
          if (vertical.evaluate().isEmpty) continue;
          final down = (attempt ~/ 5) % 2 == 0;
          await tester.drag(vertical.first, Offset(0, down ? -400 : 400));
        }
        attempt++;
      }
      fail('Tidak menemukan $finder dalam ${timeout.inSeconds}s');
    }

    /// Gulir sampai tab detail (redesign-05) terlihat, ketuk tabnya, lalu
    /// tangkap panelnya sebagai [shotName] — dipakai ketiga tab detail.
    Future<void> tapDetailTab(String label, String shotName) async {
      final finder = find.text(label);
      await pumpUntilFound(finder, const Duration(seconds: 30), scroll: true);
      await tester.ensureVisible(finder.first);
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(finder.first);
      await settle();
      await shot(shotName);
    }

    Future<void> tapKey(String key) async {
      final finder = find.byKey(Key(key), skipOffstage: false);
      await pumpUntilFound(finder, const Duration(seconds: 30));
      // ensureVisible menggulir sampai widget di dalam viewport daftar —
      // cek dy terhadap tinggi layar saja meleset sejak redesign-04
      // (header dan bar total bawah memperkecil viewport daftar).
      await tester.ensureVisible(finder);
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(finder);
      await tester.pump(const Duration(milliseconds: 250));
    }

    // Aplikasi asli: tanpa override provider sama sekali.
    final container = ProviderContainer();
    await container.read(localeControllerProvider.notifier).restore();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AfterglowApp(),
      ),
    );
    // Wajib di Android sebelum takeScreenshot (permukaan jadi image buffer).
    await binding.convertFlutterSurfaceToImage();

    // 1. Splash — satu frame agar wordmark ter-render, lalu screenshot
    // segera: durasi splash hanya 1200 ms dan konversi permukaan di atas
    // memakan waktu nyata, jeda lebih lama melewatkan layar splash.
    await tester.pump();
    await shot('01_splash');

    // 2. Sign in — tunggu layar muncul setelah durasi splash.
    await pumpUntilFound(
      find.byKey(const Key('signInEmailField')),
      const Duration(seconds: 30),
    );
    await tester.enterText(find.byKey(const Key('signInEmailField')), _email);
    await tester.pump(const Duration(milliseconds: 300));
    await shot('02_sign_in');
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));

    // 3. Tunggu layar verifikasi OTP muncul (jaringan nyata).
    await pumpUntilFound(
      find.byKey(const Key('otpField')),
      const Duration(seconds: 30),
    );
    // Minta kode terbaru langsung ke backend — respons memuat OTP-nya
    // (mode development backend), menimpa kode dari permintaan form.
    final dio = Dio(BaseOptions(baseUrl: AppConfig.baseUrl));
    final res = await dio.post<dynamic>(
      '/auth/request-otp',
      data: {'email': _email},
    );
    final otp = res.data['data']['otp'] as String;
    await tester.enterText(find.byKey(const Key('otpField')), otp);
    await tester.pump(const Duration(milliseconds: 300));
    await shot('03_otp');
    await tester.tap(find.widgetWithText(FilledButton, 'Verifikasi'));

    // 4. Katalog — gulir hingga kartu event target tampil.
    await pumpUntilFound(
      find.text(_eventName),
      const Duration(seconds: 60),
      scroll: true,
    );
    await settle();
    await shot('04_katalog');
    // Kembali ke atas untuk screenshot bagian awal daftar.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 4000));
    await settle();
    await shot('05_katalog_awal');

    // 5. Detail event. Kartu event target bisa berada di bawah lipatan
    // dan belum ter-build dari posisi atas (urutan katalog mengikuti
    // data backend) — gulir sampai ditemukan lalu pastikan terlihat.
    await pumpUntilFound(
      find.text(_eventName),
      const Duration(seconds: 30),
      scroll: true,
    );
    await tester.ensureVisible(find.text(_eventName).first);
    await settle();
    await tester.tap(find.text(_eventName).first);
    await pumpUntilFound(
      find.byKey(const Key('eventDetailContinueButton'), skipOffstage: false),
      const Duration(seconds: 30),
    );
    await settle();
    await shot('06_detail_event');

    // Ketiga tab detail (redesign-05): Line-up, Syarat & Fasilitas, Lokasi.
    await tapDetailTab('Line-up', '06a_detail_lineup');
    await tapDetailTab('Syarat & Fasilitas', '06b_detail_syarat');
    await tapDetailTab('Lokasi', '06c_detail_lokasi');

    // 6. Checkout — pilih 1 tiket kategori on-sale pertama, lalu voucher.
    await tapKey('eventDetailContinueButton');
    await pumpUntilFound(
      find.byKey(const Key('checkoutPlaceOrderButton'), skipOffstage: false),
      const Duration(seconds: 30),
    );
    await settle();
    await tapKey('checkoutQtyPlus_5');
    await settle();
    await tester.enterText(
      find.byKey(const Key('checkoutVoucherField')),
      'SOUNDTIXUKK',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tapKey('checkoutVoucherApplyButton');
    await settle();
    await shot('07_checkout_voucher');

    // 7. Checkout sukses — order dibuat (voucher terlihat di ringkasan).
    await tapKey('checkoutPlaceOrderButton');
    await pumpUntilFound(
      find.byKey(const Key('checkoutSuccessOrderCode')),
      const Duration(seconds: 30),
    );
    await settle();
    await shot('08_checkout_sukses');

    // 8. Order aktif — kondisi menunggu pembayaran dibatalkan lewat API
    // di luar test (mock-pay diblokir Dev Guard di backend production),
    // sehingga layar ini cukup diverifikasi visualnya.
    await tapKey('checkoutSuccessOrderActiveButton');
    await pumpUntilFound(
      find.byKey(const Key('orderActivePayButton'), skipOffstage: false),
      const Duration(seconds: 30),
    );
    await settle();
    await shot('09_order_aktif');

    // 9. Tab Tiket → daftar tiket → detail e-tiket (kartu ber-notch + QR).
    container.read(appRouterProvider).go(AppRoutes.catalog);
    await settle();
    await tester.tap(find.text('Tiket'));
    await pumpUntilFound(find.text('Tiket saya'), const Duration(seconds: 30));
    await settle();
    await shot('11_daftar_tiket');
    // Segmen lain daftar tiket (redesign-02) — tangkap empty state /
    // isinya untuk bukti visual, lalu kembali ke segmen Siap Masuk.
    await tester.tap(find.text('Sudah Dipindai'));
    await settle();
    await shot('11b_daftar_dipindai');
    await tester.tap(find.text('Dibatalkan'));
    await settle();
    await shot('11c_daftar_dibatalkan');
    await tester.tap(find.text('Siap Masuk'));
    await settle();
    // Tiket Soundtix bisa berada di bawah lipatan daftar (urutan mengikuti
    // data backend) — gulir sampai ditemukan lalu pastikan terlihat.
    await pumpUntilFound(
      find.textContaining('Soundtix Fest'),
      const Duration(seconds: 30),
      scroll: true,
    );
    await tester.ensureVisible(find.textContaining('Soundtix Fest').first);
    await settle();
    await tester.tap(find.textContaining('Soundtix Fest').first);
    await pumpUntilFound(
      find.byKey(const Key('ticketDetailQr'), skipOffstage: false),
      const Duration(seconds: 30),
    );
    await settle();
    await shot('12_etiket');
    // Gulir bagian bawah kartu QR.
    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pump(const Duration(milliseconds: 800));
    await shot('13_etiket_qr');

    // 10. Bahasa English pada e-tiket — label mengikuti bahasa aktif.
    await container
        .read(localeControllerProvider.notifier)
        .setLocale(const Locale('en'));
    await settle();
    await shot('14_etiket_en');
    await container
        .read(localeControllerProvider.notifier)
        .setLocale(const Locale('id'));
    await settle();

    // 11. Tab Riwayat → detail order + kuitansi. Order lunas seed:
    //     ORD-AG26-JAZZ01 (Velvet Voices) — satu-satunya order lunas;
    //     dipilih lewat kode agar tidak tertukar dengan order probe
    //     yang dibatalkan pada event yang sama.
    const historyOrderCode = 'ORD-AG26-JAZZ01';
    await tester.tap(find.byType(BackButton));
    await settle();
    await tester.tap(find.text('Riwayat'));
    await pumpUntilFound(
      find.byKey(const Key('historyOrderCard_$historyOrderCode')),
      const Duration(seconds: 30),
      scroll: true,
    );
    await settle();
    await shot('15_riwayat');
    await tester.tap(
      find.byKey(const Key('historyOrderCard_$historyOrderCode')),
    );
    await pumpUntilFound(
      find.byKey(const Key('historyDetailReceiptCard'), skipOffstage: false),
      const Duration(seconds: 30),
    );
    await settle();
    // Gulir kartu kuitansi berperforasi (redesign-03) ke dalam frame.
    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pump(const Duration(milliseconds: 800));
    await shot('16_kuitansi');

    // 12. Status refund (redesign-03): kembali ke riwayat lalu daftar
    // refund lewat tombol appbar yang sama dengan jalur aplikasi.
    await tester.tap(find.byType(BackButton));
    await settle();
    await tester.tap(find.byKey(const Key('historyRefundsButton')));
    await pumpUntilFound(
      find.byKey(const Key('refundListView'), skipOffstage: false),
      const Duration(seconds: 30),
    );
    await settle();
    await shot('17_refund');
  });
}
