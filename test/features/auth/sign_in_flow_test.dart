import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:livora_mobile/core/router/app_router.dart';
import 'package:livora_mobile/core/router/app_routes.dart';
import 'package:livora_mobile/features/auth/data/auth_repository.dart';

import '../../support/catalog_fixtures.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/memory_token_store.dart';
import '../../support/sign_in_helpers.dart';
import '../../support/test_app.dart';

/// Satu alur Sign in (tiket 01) — email + Nama tampilan opsional → OTP → Home.
/// Diuji dari luar lewat seam HTTP (adapter palsu + override provider) dengan
/// router dan widget asli, tanpa backend hidup.
void main() {
  final signInChallenge = SignInChallenge(
    email: 'baru@soundtix.id',
    displayName: 'Budi Santoso',
  );

  group('Satu layar Sign in', () {
    testWidgets('tanpa sesi: splash membuka Sign in', (tester) async {
      await pumpAppFromSplash(
        tester,
        adapter: FakeHttpAdapter(200, {}),
        store: MemoryTokenStore(),
      );

      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.widgetWithText(FilledButton, 'Masuk'), findsOneWidget);
      expect(find.text('Nama tampilan'), findsOneWidget);
      expect(find.text('Daftar'), findsNothing);
      expect(find.text('Katalog'), findsNothing);
    });

    testWidgets('nama terisi: satu permintaan OTP membawa email dan nama', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(200, {'message': 'OTP dikirim'});

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: AppRoutes.signIn,
      );
      await submitSignInForm(tester);

      expect(find.text('Verifikasi OTP'), findsOneWidget);
      expect(find.textContaining('baru@soundtix.id'), findsOneWidget);
      expect(adapter.requests, hasLength(1));
      expect(
        adapter.requests.single.url.endsWith('/auth/request-otp'),
        isTrue,
      );
      expect(adapter.requests.single.body, {
        'email': 'baru@soundtix.id',
        'username': 'Budi Santoso',
      });
    });

    testWidgets('nama dikosongkan: permintaan OTP hanya membawa email', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(200, {'message': 'OTP dikirim'});

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: AppRoutes.signIn,
      );
      await submitSignInForm(
        tester,
        email: 'buyer@soundtix.id',
        displayName: null,
      );

      expect(find.text('Verifikasi OTP'), findsOneWidget);
      expect(adapter.requests, hasLength(1));
      expect(adapter.requests.single.body, {'email': 'buyer@soundtix.id'});
    });

    testWidgets('nama dikosongkan: sampai Home dengan sesi aktif', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, {'message': 'OTP dikirim'}),
        FakeResponse(200, {
          'access_token': 'access-1',
          'refresh_token': 'refresh-1',
        }),
        FakeResponse(
          200,
          catalogEventsResponse([catalogEventJson(posterUrl: null)]),
        ),
        FakeResponse(200, catalogStatsResponse()),
      ]);
      final store = MemoryTokenStore();

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        tokenStore: store,
        location: AppRoutes.signIn,
      );
      await submitSignInForm(tester, email: 'buyer@soundtix.id', displayName: null);

      // Permintaan OTP hanya membawa email — tanpa username.
      expect(adapter.requests, hasLength(1));
      expect(adapter.requests.single.body, {'email': 'buyer@soundtix.id'});

      await enterOtpCode(tester, '123456');

      // Verifikasi memakai data Sign in yang sama (tanpa username).
      final verifyCalls = requestsTo(adapter, '/auth/verify-otp');
      expect(verifyCalls, hasLength(1));
      expect(verifyCalls.single.body, {
        'email': 'buyer@soundtix.id',
        'otp': '123456',
      });

      expect(store.accessToken, 'access-1');
      expect(store.refreshToken, 'refresh-1');
      expect(find.text('Katalog'), findsWidgets);
      expect(
        find.text('Soundtix Fest 2026: The Grand Stage'),
        findsOneWidget,
      );
    });

    testWidgets('email tidak valid: pesan field tampil, tidak ada request', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(200, {});

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: AppRoutes.signIn,
      );
      await submitSignInForm(tester, email: 'bukan-email');

      expect(find.text('Format email tidak valid.'), findsOneWidget);
      expect(adapter.requests, isEmpty);
    });

    testWidgets('gagal API 409: pesan generik, bukan "email terdaftar"', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(409, {'detail': 'email sudah ada'});

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        location: AppRoutes.signIn,
      );
      await submitSignInForm(tester, email: 'buyer@soundtix.id');

      expect(
        find.text('Terjadi kesalahan. Silakan coba lagi.'),
        findsOneWidget,
      );
      expect(find.textContaining('sudah terdaftar'), findsNothing);
      expect(find.text('Verifikasi OTP'), findsNothing);
    });

    testWidgets('OTP benar: token tersimpan, sesi aktif, tiba di Home', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, {'message': 'OTP dikirim'}),
        FakeResponse(200, {
          'access_token': 'access-1',
          'refresh_token': 'refresh-1',
        }),
        FakeResponse(
          200,
          catalogEventsResponse([catalogEventJson(posterUrl: null)]),
        ),
        FakeResponse(200, catalogStatsResponse()),
      ]);
      final store = MemoryTokenStore();

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        tokenStore: store,
        location: AppRoutes.signIn,
      );
      await submitSignInForm(tester);
      await enterOtpCode(tester, '123456');

      expect(store.accessToken, 'access-1');
      expect(store.refreshToken, 'refresh-1');
      expect(find.text('Katalog'), findsWidgets);
      expect(find.text('Soundtix Fest 2026: The Grand Stage'), findsOneWidget);
    });

    testWidgets('verifikasi mengirim data Sign in yang sama', (tester) async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, {'message': 'OTP dikirim'}),
        FakeResponse(200, {
          'access_token': 'access-1',
          'refresh_token': 'refresh-1',
        }),
        FakeResponse(
          200,
          catalogEventsResponse([catalogEventJson(posterUrl: null)]),
        ),
        FakeResponse(200, catalogStatsResponse()),
      ]);

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        tokenStore: MemoryTokenStore(),
        location: AppRoutes.signIn,
      );
      await submitSignInForm(tester);
      await enterOtpCode(tester, '123456');

      final verifyCalls = requestsTo(adapter, '/auth/verify-otp');
      expect(verifyCalls, hasLength(1));
      expect(verifyCalls.single.body, {
        'email': 'baru@soundtix.id',
        'otp': '123456',
        'username': 'Budi Santoso',
      });
    });

    testWidgets('rute lama tidak lagi tersedia', (tester) async {
      final container = await pumpAfterglowApp(
        tester,
        adapter: FakeHttpAdapter(200, {}),
        location: AppRoutes.signIn,
      );
      final router = container.read(appRouterProvider);

      for (final location in [
        '/login',
        '/login/verify',
        '/register',
        '/register/verify',
      ]) {
        router.go(location, extra: signInChallenge);
        await tester.pumpAndSettle();
        expect(
          find.widgetWithText(FilledButton, 'Masuk'),
          findsNothing,
          reason: '$location tidak boleh menampilkan form lama',
        );
        expect(find.text('Daftar Akun'), findsNothing, reason: location);
        expect(find.text('Verifikasi OTP'), findsNothing, reason: location);
      }
    });
  });
}
