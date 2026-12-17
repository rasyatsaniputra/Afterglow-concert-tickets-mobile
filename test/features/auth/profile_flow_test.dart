import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/memory_token_store.dart';
import '../../support/profile_fixtures.dart';
import '../../support/test_app.dart';

/// Alur profil & logout (tiket 05) — diuji dari luar lewat seam HTTP
/// (adapter palsu + override provider) dan router nyata, mengikuti pola
/// tiket 02–04. Profil memakai kontrak `GET/PATCH /users/me` dan logout
/// `POST /auth/logout` (OpenAPI Soundtix).
void main() {
  MemoryTokenStore signedInStore() =>
      MemoryTokenStore(accessToken: 'access-1', refreshToken: 'refresh-1');

  group('Profil (layar /profile)', () {
    testWidgets('menampilkan nama & email dari GET /users/me', (tester) async {
      final adapter = FakeHttpAdapter(200, profileResponse());

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        tokenStore: signedInStore(),
        location: '/profile',
      );

      expect(find.text('Budi Santoso'), findsOneWidget);
      expect(find.text('buyer@soundtix.id'), findsOneWidget);
      expect(find.text('08123456789'), findsOneWidget);

      final profileCalls = adapter.requests
          .where((r) => r.url.endsWith('/users/me'))
          .toList();
      expect(profileCalls, hasLength(1));
      expect(profileCalls.single.method, 'GET');
      // Request profil otomatis memakai Bearer sesi (tiket 02/04).
      expect(profileCalls.single.headers['Authorization'], 'Bearer access-1');
    });

    testWidgets('profil dengan nama kosong: layar tetap stabil', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(
        200,
        profileResponse(profileJson(displayName: '')),
      );

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        tokenStore: signedInStore(),
        location: '/profile',
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      // Data Akun tetap terurai (email & nomor HP), tanpa kegagalan.
      expect(find.text('buyer@soundtix.id'), findsOneWidget);
      expect(find.text('08123456789'), findsOneWidget);
      // Kondisi nama kosong ditampilkan stabil (mirip "Belum diisi").
      expect(find.text('Belum diisi'), findsOneWidget);
      expect(find.text('Budi Santoso'), findsNothing);
    });

    testWidgets(
      'dari nama kosong: isi nama lalu simpan, nilai tampil setelah simpan',
      (tester) async {
        final updatedJson = profileJson(displayName: 'Budi Baru');
        final adapter = FakeHttpAdapter.queue([
          FakeResponse(200, profileResponse(profileJson(displayName: ''))),
          FakeResponse(200, profileResponse()),
          FakeResponse(200, profileResponse(updatedJson)),
        ]);

        await pumpAfterglowApp(
          tester,
          adapter: adapter,
          tokenStore: signedInStore(),
          location: '/profile',
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Edit profil'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('profileNameField')),
          'Budi Baru',
        );
        await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
        await tester.pumpAndSettle();

        final patchCalls = adapter.requests
            .where((r) => r.method == 'PATCH')
            .toList();
        expect(patchCalls, hasLength(1));
        expect(patchCalls.single.body, {
          'username': 'Budi Baru',
          'no_hp': '08123456789',
        });
        expect(find.text('Budi Baru'), findsOneWidget);
        expect(find.text('Budi Santoso'), findsNothing);
      },
    );

    testWidgets(
      'edit profil: PATCH tersimpan ke server lalu tampil setelah muat ulang',
      (tester) async {
        final updatedJson = profileJson(
          displayName: 'Budi Baru',
          phone: '081298765432',
        );
        final adapter = FakeHttpAdapter.queue([
          FakeResponse(200, profileResponse()),
          FakeResponse(200, profileResponse()),
          FakeResponse(200, profileResponse(updatedJson)),
        ]);
        final store = signedInStore();

        await pumpAfterglowApp(
          tester,
          adapter: adapter,
          tokenStore: store,
          location: '/profile',
        );

        await tester.tap(find.text('Edit profil'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('profileNameField')),
          'Budi Baru',
        );
        await tester.enterText(
          find.byKey(const Key('profilePhoneField')),
          '081298765432',
        );
        await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
        await tester.pumpAndSettle();

        final patchCalls = adapter.requests
            .where((r) => r.method == 'PATCH')
            .toList();
        expect(patchCalls, hasLength(1));
        expect(patchCalls.single.url.endsWith('/users/me'), isTrue);
        expect(patchCalls.single.body, {
          'username': 'Budi Baru',
          'no_hp': '081298765432',
        });

        // Setelah simpan, data server (hasil GET ulang) yang ditampilkan.
        expect(find.text('Budi Baru'), findsOneWidget);
        expect(find.text('081298765432'), findsOneWidget);

        // "Muat ulang aplikasi": sesi yang sama, server sudah menyimpan
        // perubahan — profil yang tampil adalah data terbaru.
        await pumpAfterglowApp(
          tester,
          adapter: FakeHttpAdapter(200, profileResponse(updatedJson)),
          tokenStore: store,
          location: '/profile',
        );

        expect(find.text('Budi Baru'), findsOneWidget);
        expect(find.text('081298765432'), findsOneWidget);
        expect(find.text('Budi Santoso'), findsNothing);
      },
    );

    testWidgets('simpan gagal: pesan jelas, data lama tetap tampil', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, profileResponse()),
        FakeResponse(500, {'detail': 'gagal menyimpan'}),
      ]);

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        tokenStore: signedInStore(),
        location: '/profile',
      );

      await tester.tap(find.text('Edit profil'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('profileNameField')),
        'Budi Baru',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
      await tester.pumpAndSettle();

      expect(
        find.text('Server sedang bermasalah. Coba lagi nanti.'),
        findsOneWidget,
      );
      // Tetap di mode edit agar user bisa memperbaiki/mencoba lagi.
      expect(find.widgetWithText(FilledButton, 'Simpan'), findsOneWidget);
    });

    testWidgets('nama terlalu pendek: validasi tampil, tidak ada PATCH', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(200, profileResponse());

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        tokenStore: signedInStore(),
        location: '/profile',
      );

      await tester.tap(find.text('Edit profil'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('profileNameField')), 'Bu');
      await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
      await tester.pump();

      expect(find.text('Nama minimal 3 karakter.'), findsOneWidget);
      expect(adapter.requests.where((r) => r.method == 'PATCH'), isEmpty);
    });

    testWidgets('nama melebihi 50 karakter: validasi tampil, tidak ada PATCH', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter(200, profileResponse());

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        tokenStore: signedInStore(),
        location: '/profile',
      );

      await tester.tap(find.text('Edit profil'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('profileNameField')),
        'N' * 51,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
      await tester.pump();

      expect(find.text('Nama maksimal 50 karakter.'), findsOneWidget);
      expect(adapter.requests.where((r) => r.method == 'PATCH'), isEmpty);
    });

    testWidgets(
      'profil tanpa HP: simpan nama tidak mengirim no_hp sama sekali',
      (tester) async {
        final adapter = FakeHttpAdapter.queue([
          FakeResponse(200, profileResponse(profileJson(phone: null))),
          FakeResponse(200, profileResponse()),
          FakeResponse(
            200,
            profileResponse(profileJson(displayName: 'Budi Baru', phone: null)),
          ),
        ]);

        await pumpAfterglowApp(
          tester,
          adapter: adapter,
          tokenStore: signedInStore(),
          location: '/profile',
        );

        await tester.tap(find.text('Edit profil'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('profileNameField')),
          'Budi Baru',
        );
        await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
        await tester.pumpAndSettle();

        final patchCalls = adapter.requests
            .where((r) => r.method == 'PATCH')
            .toList();
        expect(patchCalls, hasLength(1));
        // kolom HP kosong → key tidak dikirim (null ditolak 422 oleh backend
        // live); PATCH parsial terverifikasi sukses di backend live.
        expect(patchCalls.single.body, {'username': 'Budi Baru'});
        expect(find.text('Budi Baru'), findsOneWidget);
        expect(find.text('Belum diisi'), findsOneWidget);
      },
    );

    testWidgets('nomor HP dikosongkan: PATCH tanpa no_hp (live menolak null), '
        'layar kembali ke data kanonis server tanpa gagal', (tester) async {
      // Perilaku terverifikasi di api.afterglow.my.id (Des 2026):
      // no_hp null/"" → 422 VALIDATION_ERROR; omit → nomor lama tetap.
      // Aplikasi tidak pernah mengirim null — nilai yang ditampilkan
      // mengikuti hasil GET ulang.
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, profileResponse()),
        FakeResponse(200, profileResponse()),
        FakeResponse(200, profileResponse()),
      ]);

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        tokenStore: signedInStore(),
        location: '/profile',
      );

      await tester.tap(find.text('Edit profil'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('profilePhoneField')), '');
      await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
      await tester.pumpAndSettle();

      final patchCalls = adapter.requests
          .where((r) => r.method == 'PATCH')
          .toList();
      expect(patchCalls, hasLength(1));
      expect(patchCalls.single.body, {'username': 'Budi Santoso'});
      // Tidak ada pesan error — permintaan berhasil.
      expect(
        find.text('Server sedang bermasalah. Coba lagi nanti.'),
        findsNothing,
      );
      expect(find.text('Profil tersimpan.'), findsOneWidget);
      // Nomor lama tetap — mengikuti server, bukan diasumsikan terhapus.
      expect(find.text('08123456789'), findsWidgets);
    });

    testWidgets('respons flat tanpa envelope: Profil menampilkan error', (
      tester,
    ) async {
      // Regresi kontrak: backend live selalu ber-envelope. Body flat tidak
      // boleh lagi dianggap profil yang valid.
      final adapter = FakeHttpAdapter(200, profileJson());

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        tokenStore: signedInStore(),
        location: '/profile',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Server sedang bermasalah. Coba lagi nanti.'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.email_outlined), findsNothing);
    });
  });

  group('Logout', () {
    testWidgets(
      'logout mencabut sesi di server, membersihkan token, kembali ke Sign in',
      (tester) async {
        final adapter = FakeHttpAdapter.queue([
          FakeResponse(200, profileResponse()),
          FakeResponse(200, {'message': 'logout'}),
        ]);
        final store = signedInStore();

        await pumpAfterglowApp(
          tester,
          adapter: adapter,
          tokenStore: store,
          location: '/profile',
        );

        await tester.drag(find.byType(ListView).first, const Offset(0, -400));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.widgetWithText(FilledButton, 'Keluar'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Keluar'));
        await tester.pumpAndSettle();

        final logoutCalls = adapter.requests
            .where((r) => r.url.endsWith('/auth/logout'))
            .toList();
        expect(logoutCalls, hasLength(1));
        expect(logoutCalls.single.method, 'POST');
        expect(logoutCalls.single.body, {'refresh_token': 'refresh-1'});

        expect(store.accessToken, isNull);
        expect(store.refreshToken, isNull);
        expect(find.byKey(const Key('signInSubmitButton')), findsOneWidget);
        expect(find.text('Katalog'), findsNothing);
      },
    );

    testWidgets('logout saat server mati: sesi lokal tetap dibersihkan', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, profileResponse()),
        FakeResponse(-1, {}),
      ]);
      final store = signedInStore();

      await pumpAfterglowApp(
        tester,
        adapter: adapter,
        tokenStore: store,
        location: '/profile',
      );

      await tester.drag(find.byType(ListView).first, const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Keluar'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Keluar'));
      await tester.pumpAndSettle();

      expect(store.accessToken, isNull);
      expect(store.refreshToken, isNull);
      expect(find.byKey(const Key('signInSubmitButton')), findsOneWidget);
    });
  });
}
