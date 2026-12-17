import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/router/app_routes.dart';

import 'fake_http_adapter.dart';
import 'memory_token_store.dart';
import 'test_app.dart';

/// Durasi countdown kirim ulang OTP layar verifikasi (redesign-06) plus satu
/// detik cadangan agar tick terakhir benar-benar lewat saat di-pump.
const otpResendCountdown = Duration(seconds: 61);

/// Membuka aplikasi dari splash (lokasi awal '/') lalu menunggu durasi
/// splash selesai agar redirect pembuka benar-benar ter-exercise.
Future<void> pumpAppFromSplash(
  WidgetTester tester, {
  required FakeHttpAdapter adapter,
  required MemoryTokenStore store,
}) async {
  await pumpAfterglowApp(tester, adapter: adapter, tokenStore: store);
  await tester.pump(const Duration(milliseconds: 1200));
  await tester.pumpAndSettle();
}

/// Mengisi form Sign in (email default) dan menekan tombol kirim kode.
Future<void> submitSignInForm(
  WidgetTester tester, {
  String email = 'baru@soundtix.id',
  String? displayName = 'Budi Santoso',
}) async {
  if (displayName != null) {
    await tester.enterText(
      find.byKey(const Key('signInDisplayNameField')),
      displayName,
    );
  }
  await tester.enterText(find.byKey(const Key('signInEmailField')), email);
  // CTA gradien redesign-06 — bukan FilledButton, ditemukan lewat Key.
  await tester.tap(find.byKey(const Key('signInSubmitButton')));
  await tester.pumpAndSettle();
}

/// Memasukkan kode OTP 6 digit lalu menekan tombol Verifikasi.
Future<void> enterOtpCode(WidgetTester tester, String otp) async {
  await tester.enterText(find.byKey(const Key('otpField')), otp);
  // Frame untuk mengaktifkan tombol (6 digit terisi).
  await tester.pump();
  await tester.tap(find.byKey(const Key('otpVerifyButton')));
  await tester.pumpAndSettle();
}

/// Memajukan waktu melewati countdown kirim ulang OTP (60 detik) supaya
/// tombol kirim ulang aktif lagi.
Future<void> pumpPastOtpResendCountdown(WidgetTester tester) async {
  await tester.pump(otpResendCountdown);
  await tester.pump();
}

/// Sign in penuh (email saja bila [displayName] kosong) sampai sesi tersimpan.
Future<void> signInThroughUi(
  WidgetTester tester, {
  required FakeHttpAdapter adapter,
  required MemoryTokenStore store,
  String email = 'buyer@soundtix.id',
  String? displayName,
}) async {
  await pumpAfterglowApp(
    tester,
    adapter: adapter,
    tokenStore: store,
    location: AppRoutes.signIn,
  );
  if (displayName != null) {
    await tester.enterText(
      find.byKey(const Key('signInDisplayNameField')),
      displayName,
    );
  }
  await tester.enterText(find.byKey(const Key('signInEmailField')), email);
  await tester.tap(find.byKey(const Key('signInSubmitButton')));
  await tester.pumpAndSettle();
  await enterOtpCode(tester, '123456');
}
