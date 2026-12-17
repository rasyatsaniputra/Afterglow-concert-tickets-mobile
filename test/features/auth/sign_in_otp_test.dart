import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/auth/token_store.dart';
import 'package:afterglow_mobile/core/router/app_routes.dart';
import 'package:afterglow_mobile/core/router/app_router.dart';
import 'package:afterglow_mobile/features/auth/data/auth_repository.dart';

import '../../support/catalog_fixtures.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/memory_token_store.dart';
import '../../support/sign_in_helpers.dart';
import '../../support/test_app.dart';

/// Langkah verifikasi OTP dari satu alur Sign in — diuji dari luar lewat seam
/// HTTP (adapter palsu + override provider) dan router nyata. Satu bentuk
/// [SignInChallenge] dipakai baik saat Nama tampilan diisi maupun dikosongkan.
void main() {
  const withName = SignInChallenge(
    email: 'baru@soundtix.id',
    displayName: 'Budi Santoso',
  );
  const withoutName = SignInChallenge(email: 'buyer@soundtix.id');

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

  group('Layar verifikasi OTP (Sign in)', () {
    testWidgets('verifikasi sukses: token tersimpan, sesi aktif, tiba di Home', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter.queue([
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
      ]);
      final store = MemoryTokenStore();

      await openVerifyScreen(
        tester,
        adapter: adapter,
        tokenStore: store,
      );
      await enterOtpCode(tester, '123456');

      expect(store.accessToken, 'access-1');
      expect(store.refreshToken, 'refresh-1');
      expect(find.text('Katalog'), findsWidgets);
      expect(find.text('Soundtix Fest 2026: The Grand Stage'), findsOneWidget);
    });

    testWidgets('verifikasi mengirim data Sign in yang sama', (tester) async {
      final adapter = FakeHttpAdapter.queue([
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
      ]);
      final store = MemoryTokenStore();

      await openVerifyScreen(
        tester,
        adapter: adapter,
        tokenStore: store,
      );
      await enterOtpCode(tester, '123456');

      final verifyCalls = requestsTo(adapter, '/auth/verify-otp');
      expect(verifyCalls, hasLength(1));
      expect(verifyCalls.single.body, {
        'email': 'baru@soundtix.id',
        'otp': '123456',
        'username': 'Budi Santoso',
      });
    });

    testWidgets('verifikasi tanpa nama: body hanya email + OTP', (tester) async {
      final adapter = FakeHttpAdapter.queue([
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
      ]);
      final store = MemoryTokenStore();

      await openVerifyScreen(
        tester,
        adapter: adapter,
        tokenStore: store,
        challenge: withoutName,
      );
      await enterOtpCode(tester, '123456');

      final verifyCalls = requestsTo(adapter, '/auth/verify-otp');
      expect(verifyCalls.single.body, {
        'email': 'buyer@soundtix.id',
        'otp': '123456',
      });
      expect(store.accessToken, 'access-1');
    });

    testWidgets('OTP salah/kedaluwarsa: pesan jelas, tidak ada sesi terbentuk', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(401, {'detail': 'OTP salah'});
      final store = MemoryTokenStore();

      await openVerifyScreen(
        tester,
        adapter: adapter,
        tokenStore: store,
      );
      await enterOtpCode(tester, '000000');

      expect(
        find.text('Kode OTP salah atau kedaluwarsa. Coba lagi.'),
        findsOneWidget,
      );
      expect(find.text('VERIFIKASI OTP'), findsOneWidget);
      expect(store.accessToken, isNull);
      expect(store.refreshToken, isNull);
    });

    testWidgets('kirim ulang OTP: meminta ulang dengan data Sign in yang sama', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(200, {'message': 'OTP dikirim'});

      await openVerifyScreen(
        tester,
        adapter: adapter,
        tokenStore: MemoryTokenStore(),
      );

      await pumpPastOtpResendCountdown(tester);
      await tester.tap(find.byKey(const Key('otpResendButton')));
      await tester.pumpAndSettle();

      expect(requestsTo(adapter, '/auth/request-otp'), hasLength(1));
      expect(
        requestsTo(adapter, '/auth/request-otp').single.body,
        {
          'email': 'baru@soundtix.id',
          'username': 'Budi Santoso',
        },
      );
      expect(
        find.text('Kode OTP dikirim ulang ke baru@soundtix.id.'),
        findsOneWidget,
      );
      expect(
        find.text('Kode OTP salah atau kedaluwarsa. Coba lagi.'),
        findsNothing,
      );
    });

    testWidgets('kirim ulang gagal: pesan generik, bukan "kode salah"', (
      tester,
    ) async {
      // Endpoint menolak permintaan kirim ulang (bukan kode yang dinilai).
      final adapter = FakeHttpAdapter(401, {'detail': 'unauthorized'});

      await openVerifyScreen(
        tester,
        adapter: adapter,
        tokenStore: MemoryTokenStore(),
      );

      await pumpPastOtpResendCountdown(tester);
      await tester.tap(find.byKey(const Key('otpResendButton')));
      await tester.pumpAndSettle();

      expect(find.text('Terjadi kesalahan. Silakan coba lagi.'), findsOneWidget);
      expect(
        find.text('Kode OTP salah atau kedaluwarsa. Coba lagi.'),
        findsNothing,
      );
    });

    testWidgets('percobaan sebelumnya tidak membawa error basi ke layar baru', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(401, {'detail': 'OTP salah'});
      final container = await pumpAfterglowApp(
        tester,
        adapter: adapter,
        tokenStore: MemoryTokenStore(),
        location: AppRoutes.signInVerify,
        extra: withName,
      );

      await enterOtpCode(tester, '000000');
      expect(
        find.text('Kode OTP salah atau kedaluwarsa. Coba lagi.'),
        findsOneWidget,
      );

      // Kembali ke Sign in, lalu buka layar verifikasi lagi.
      final router = container.read(appRouterProvider);
      router.go(AppRoutes.signIn);
      await tester.pumpAndSettle();
      router.go(AppRoutes.signInVerify, extra: withName);
      await tester.pumpAndSettle();

      expect(
        find.text('Kode OTP salah atau kedaluwarsa. Coba lagi.'),
        findsNothing,
      );
    });

    testWidgets('gagal menyimpan sesi: pesan error tampil, tidak menggantung', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(200, {
        'success': true,
        'message': 'Autentikasi berhasil',
        'data': {
          'tokens': {
            'access_token': 'access-1',
            'refresh_token': 'refresh-1',
          },
        },
      });

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        tokenStore: _ThrowingTokenStore(),
        location: AppRoutes.signInVerify,
        extra: withName,
      );
      await enterOtpCode(tester, '123456');

      expect(find.text('Terjadi kesalahan. Silakan coba lagi.'), findsOneWidget);
      expect(find.text('Memverifikasi…'), findsNothing);
    });
  });
}

/// Token store yang selalu gagal menyimpan (mis. secure storage bermasalah).
class _ThrowingTokenStore implements TokenStore {
  @override
  Future<String?> readAccessToken() async => null;

  @override
  Future<String?> readRefreshToken() async => null;

  @override
  Future<void> save({
    required String accessToken,
    required String refreshToken,
  }) async =>
      throw Exception('secure storage gagal');

  @override
  Future<void> clear() async {}
}
