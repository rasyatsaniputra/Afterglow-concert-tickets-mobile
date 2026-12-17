import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/auth/token_store.dart';
import 'package:afterglow_mobile/core/router/app_routes.dart';
import 'package:afterglow_mobile/features/auth/data/auth_repository.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/memory_token_store.dart';
import '../../support/sign_in_helpers.dart';
import '../../support/test_app.dart';

/// Ketahanan Sign in (tiket 03) — kegagalan di setiap langkah alur
/// (form permintaan OTP, verifikasi kode, kirim ulang) masing-masing
/// menampilkan pesan yang tepat lewat seam HTTP. Skenario lain (email
/// tidak valid, kode salah 401, sesi persist, auto-refresh, logout)
/// sudah ada di test lain.
void main() {
  const withName = SignInChallenge(
    email: 'baru@soundtix.id',
    displayName: 'Budi Santoso',
  );

  Future<void> openVerifyScreen(
    WidgetTester tester, {
    required FakeHttpAdapter adapter,
    required TokenStore tokenStore,
    SignInChallenge challenge = withName,
  }) async {
    await pumpAfterglowApp(
      tester,
      adapter: adapter,
      tokenStore: tokenStore,
      location: AppRoutes.signInVerify,
      extra: challenge,
    );
  }

  group('Gagal permintaan OTP (form Sign in)', () {
    testWidgets(
      'server mati: pesan jaringan, tidak ada navigasi ke verifikasi',
      (tester) async {
        final adapter = FakeHttpAdapter(-1, {});
        await pumpAppFromSplash(
          tester,
          adapter: adapter,
          store: MemoryTokenStore(),
        );
        await submitSignInForm(tester);

        expect(
          find.text('Server tidak terjangkau. Pastikan backend berjalan.'),
          findsOneWidget,
        );
        expect(find.text('VERIFIKASI OTP'), findsNothing);
      },
    );

    testWidgets('server 500: pesan server', (tester) async {
      final adapter = FakeHttpAdapter(500, {'detail': 'server mati'});
      await pumpAppFromSplash(
        tester,
        adapter: adapter,
        store: MemoryTokenStore(),
      );
      await submitSignInForm(tester);

      expect(
        find.text('Server sedang bermasalah. Coba lagi nanti.'),
        findsOneWidget,
      );
      expect(find.text('VERIFIKASI OTP'), findsNothing);
    });
  });

  group('Verifikasi OTP — kegagalan', () {
    testWidgets('verifikasi 429: pesan batas percobaan', (tester) async {
      final adapter = FakeHttpAdapter(429, {'detail': 'too many'});
      final store = MemoryTokenStore();

      await openVerifyScreen(tester, adapter: adapter, tokenStore: store);
      await enterOtpCode(tester, '123456');

      expect(
        find.text(
          'Terlalu banyak percobaan kode. Minta kode baru lalu coba lagi.',
        ),
        findsOneWidget,
      );
      expect(store.accessToken, isNull);
      expect(store.refreshToken, isNull);
    });

    testWidgets('verifikasi 422: pesan kode salah', (tester) async {
      final adapter = FakeHttpAdapter(422, {'detail': 'otp tidak cocok'});
      final store = MemoryTokenStore();

      await openVerifyScreen(tester, adapter: adapter, tokenStore: store);
      await enterOtpCode(tester, '123456');

      expect(
        find.text('Kode OTP salah atau kedaluwarsa. Coba lagi.'),
        findsOneWidget,
      );
      expect(store.accessToken, isNull);
      expect(store.refreshToken, isNull);
    });

    testWidgets('verifikasi server mati: pesan jaringan', (tester) async {
      final adapter = FakeHttpAdapter(-1, {});
      final store = MemoryTokenStore();

      await openVerifyScreen(tester, adapter: adapter, tokenStore: store);
      await enterOtpCode(tester, '123456');

      expect(
        find.text('Server tidak terjangkau. Pastikan backend berjalan.'),
        findsOneWidget,
      );
      expect(store.accessToken, isNull);
      expect(store.refreshToken, isNull);
    });

    testWidgets('verifikasi 500: pesan server', (tester) async {
      final adapter = FakeHttpAdapter(500, {'detail': 'server mati'});
      final store = MemoryTokenStore();

      await openVerifyScreen(tester, adapter: adapter, tokenStore: store);
      await enterOtpCode(tester, '123456');

      expect(
        find.text('Server sedang bermasalah. Coba lagi nanti.'),
        findsOneWidget,
      );
      expect(store.accessToken, isNull);
      expect(store.refreshToken, isNull);
    });
  });

  group('Kirim ulang OTP — kegagalan', () {
    testWidgets('server mati: pesan jaringan, bukan "kode salah"', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(-1, {});
      final store = MemoryTokenStore();

      await openVerifyScreen(tester, adapter: adapter, tokenStore: store);

      await pumpPastOtpResendCountdown(tester);
      await tester.tap(find.byKey(const Key('otpResendButton')));
      await tester.pumpAndSettle();

      expect(
        find.text('Server tidak terjangkau. Pastikan backend berjalan.'),
        findsOneWidget,
      );
      expect(
        find.text('Kode OTP salah atau kedaluwarsa. Coba lagi.'),
        findsNothing,
      );
    });

    testWidgets('429: pesan batas percobaan, data Sign in sama', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(429, {'detail': 'too many'});
      final store = MemoryTokenStore();

      await openVerifyScreen(tester, adapter: adapter, tokenStore: store);

      await pumpPastOtpResendCountdown(tester);
      await tester.tap(find.byKey(const Key('otpResendButton')));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Terlalu banyak percobaan kode. Minta kode baru lalu coba lagi.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Kode OTP salah atau kedaluwarsa. Coba lagi.'),
        findsNothing,
      );
      final requestCalls = requestsTo(adapter, '/auth/request-otp');
      expect(requestCalls, hasLength(1));
      expect(requestCalls.single.body, {
        'email': 'baru@soundtix.id',
        'username': 'Budi Santoso',
      });
    });

    testWidgets('500: pesan server', (tester) async {
      final adapter = FakeHttpAdapter(500, {'detail': 'server mati'});
      final store = MemoryTokenStore();

      await openVerifyScreen(tester, adapter: adapter, tokenStore: store);

      await pumpPastOtpResendCountdown(tester);
      await tester.tap(find.byKey(const Key('otpResendButton')));
      await tester.pumpAndSettle();

      expect(
        find.text('Server sedang bermasalah. Coba lagi nanti.'),
        findsOneWidget,
      );
      expect(
        find.text('Kode OTP salah atau kedaluwarsa. Coba lagi.'),
        findsNothing,
      );
    });
  });
}
