import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/broken_token_store.dart';
import '../../support/catalog_fixtures.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/memory_token_store.dart';
import '../../support/sign_in_helpers.dart';
import '../../support/test_app.dart';

/// Sesi setelah Sign in — persistensi, redirect pembuka, dan auto-refresh
/// (dulu tiket 04). Diuji lewat seam HTTP dengan router dan widget asli.
void main() {
  group('Pembuka aplikasi (sesi persist)', () {
    testWidgets('tanpa sesi: splash membuka layar Sign in', (tester) async {
      await pumpAppFromSplash(
        tester,
        adapter: FakeHttpAdapter(200, {}),
        store: MemoryTokenStore(),
      );

      expect(find.byKey(const Key('signInSubmitButton')), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.text('Katalog'), findsNothing);
    });

    testWidgets('sesi tersimpan: aplikasi dibuka langsung ke Katalog', (
      tester,
    ) async {
      final store = MemoryTokenStore(
        accessToken: 'access-tersimpan',
        refreshToken: 'refresh-tersimpan',
      );

      await pumpAppFromSplash(
        tester,
        adapter: FakeHttpAdapter(200, {}),
        store: store,
      );

      expect(find.text('Katalog'), findsWidgets);
      expect(find.byKey(const Key('signInSubmitButton')), findsNothing);
    });

    testWidgets('Sign in lalu aplikasi dibuka ulang: sesi tetap aktif', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter.queue([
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
      ]);
      final store = MemoryTokenStore();

      await signInThroughUi(tester, adapter: adapter, store: store);
      expect(find.text('Katalog'), findsWidgets);

      // "Buka ulang aplikasi": container + router baru, storage yang sama.
      await pumpAppFromSplash(
        tester,
        adapter: FakeHttpAdapter(200, {}),
        store: store,
      );

      expect(find.text('Katalog'), findsWidgets);
      expect(find.byKey(const Key('signInSubmitButton')), findsNothing);
    });

    testWidgets('secure storage korup: splash tetap membuka Sign in', (
      tester,
    ) async {
      // Regresi boot (tiket 02): exception saat read tidak boleh menahan
      // aplikasi di splash maupun crash sebelum runApp.
      await pumpAfterglowApp(
        tester,
        adapter: FakeHttpAdapter(200, {}),
        tokenStore: BrokenTokenStore(),
      );
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('signInSubmitButton')), findsOneWidget);
    });
  });

  group('Sesi nyata + auto-refresh', () {
    testWidgets(
        'restart dengan access token kedaluwarsa: sesi pulih lewat refresh',
        (tester) async {
      final store = MemoryTokenStore(
        accessToken: 'access-usang',
        refreshToken: 'refresh-1',
      );
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(401, {'detail': 'token kedaluwarsa'}),
        FakeResponse(200, {
          'access_token': 'access-baru',
          'refresh_token': 'refresh-2',
        }),
        FakeResponse(
          200,
          catalogEventsResponse([catalogEventJson(posterUrl: null)]),
        ),
        FakeResponse(200, catalogStatsResponse()),
      ]);

      await pumpAppFromSplash(tester, adapter: adapter, store: store);

      expect(find.text('Soundtix Fest 2026: The Grand Stage'), findsOneWidget);
      expect(store.accessToken, 'access-baru');
      expect(store.refreshToken, 'refresh-2');
      expect(
        adapter.requests.where((r) => r.url.endsWith('/auth/refresh')),
        hasLength(1),
      );
    });

    testWidgets(
        'request sesudah Sign in memakai Bearer; 401 → refresh → retry tanpa '
        'interupsi Penonton', (tester) async {
      final adapter = FakeHttpAdapter.queue([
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
        FakeResponse(401, {'detail': 'token kedaluwarsa'}),
        FakeResponse(200, {
          'access_token': 'access-2',
          'refresh_token': 'refresh-2',
        }),
        FakeResponse(
          200,
          catalogEventsResponse([catalogEventJson(posterUrl: null)]),
        ),
        FakeResponse(200, catalogStatsResponse()),
      ]);
      final store = MemoryTokenStore();

      await signInThroughUi(tester, adapter: adapter, store: store);

      // Katalog memuat event memakai access token hasil Sign in dan pulih
      // otomatis saat server membalas 401: refresh → retry.
      expect(find.text('Soundtix Fest 2026: The Grand Stage'), findsOneWidget);
      expect(adapter.requests.last.headers['Authorization'], 'Bearer access-2');
      expect(
        adapter.requests.where((r) => r.url.endsWith('/auth/refresh')),
        hasLength(1),
      );
      expect(store.accessToken, 'access-2');
      expect(store.refreshToken, 'refresh-2');
    });
  });
}
