import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/network/api_client.dart';
import 'package:afterglow_mobile/core/network/api_exception.dart';
import 'package:afterglow_mobile/features/auth/data/auth_repository.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/memory_token_store.dart';

/// Test kontrak data modul auth di atas seam HTTP (adapter palsu, tiket 02) —
/// tanpa jaringan sungguhan. Satu bentuk [SignInChallenge] dipakai untuk
/// seluruh Sign in: nama tampilan boleh diisi atau dikosongkan.
void main() {
  const withName = SignInChallenge(
    email: 'baru@soundtix.id',
    displayName: 'Budi Santoso',
  );
  const withoutName = SignInChallenge(email: 'buyer@soundtix.id');

  group('AuthRepository — Sign in (seam: adapter palsu)', () {
    test('nama terisi: POST /auth/request-otp membawa email & nama tampilan',
        () async {
      final adapter = FakeHttpAdapter(200, {'message': 'OTP dikirim'});
      final repository = AuthRepository(
        client: ApiClient(adapter: adapter),
        tokenStore: MemoryTokenStore(),
      );

      await repository.requestOtp(withName);

      final calls = requestsTo(adapter, '/auth/request-otp');
      expect(calls, hasLength(1));
      expect(calls.single.method, 'POST');
      expect(calls.single.body, {
        'email': 'baru@soundtix.id',
        'username': 'Budi Santoso',
      });
    });

    test('nama kosong: POST /auth/request-otp hanya membawa email', () async {
      final adapter = FakeHttpAdapter(200, {'message': 'OTP dikirim'});
      final repository = AuthRepository(
        client: ApiClient(adapter: adapter),
        tokenStore: MemoryTokenStore(),
      );

      await repository.requestOtp(withoutName);

      final calls = requestsTo(adapter, '/auth/request-otp');
      expect(calls, hasLength(1));
      expect(calls.single.method, 'POST');
      expect(calls.single.body, {'email': 'buyer@soundtix.id'});
    });

    test('verifikasi sukses: POST /auth/verify-otp dengan email+otp+nama, '
        'pasangan token tersimpan', () async {
      // Bentuk respons backend publik: tokens bersarang di dalam envelope.
      final adapter = FakeHttpAdapter(200, {
        'success': true,
        'message': 'Autentikasi berhasil',
        'data': {
          'user': {'id': 1, 'email': 'baru@soundtix.id'},
          'tokens': {
            'access_token': 'access-1',
            'refresh_token': 'refresh-1',
          },
        },
      });
      final store = MemoryTokenStore();
      final repository = AuthRepository(
        client: ApiClient(adapter: adapter),
        tokenStore: store,
      );

      await repository.verifyOtp(withName, otp: '123456');

      final calls = requestsTo(adapter, '/auth/verify-otp');
      expect(calls, hasLength(1));
      expect(calls.single.method, 'POST');
      expect(calls.single.body, {
        'email': 'baru@soundtix.id',
        'otp': '123456',
        'username': 'Budi Santoso',
      });
      expect(store.accessToken, 'access-1');
      expect(store.refreshToken, 'refresh-1');
    });

    test('verifikasi tanpa nama: POST /auth/verify-otp dengan email+otp saja',
        () async {
      final adapter = FakeHttpAdapter(200, {
        'success': true,
        'message': 'Autentikasi berhasil',
        'data': {
          'user': {'id': 1, 'email': 'buyer@soundtix.id'},
          'tokens': {
            'access_token': 'access-1',
            'refresh_token': 'refresh-1',
          },
        },
      });
      final store = MemoryTokenStore();
      final repository = AuthRepository(
        client: ApiClient(adapter: adapter),
        tokenStore: store,
      );

      await repository.verifyOtp(withoutName, otp: '123456');

      final calls = requestsTo(adapter, '/auth/verify-otp');
      expect(calls, hasLength(1));
      expect(calls.single.body, {
        'email': 'buyer@soundtix.id',
        'otp': '123456',
      });
      expect(store.accessToken, 'access-1');
      expect(store.refreshToken, 'refresh-1');
    });

    test('verifikasi gagal (401 OTP salah): token tidak tersimpan', () async {
      final adapter = FakeHttpAdapter(401, {'detail': 'OTP salah'});
      final store = MemoryTokenStore();
      final repository = AuthRepository(
        client: ApiClient(adapter: adapter),
        tokenStore: store,
      );

      await expectLater(
        repository.verifyOtp(withName, otp: '000000'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.kind, 'kind', ApiExceptionKind.request)
              .having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
      expect(store.accessToken, isNull);
      expect(store.refreshToken, isNull);
    });

    test('respons 200 tanpa token: dilaporkan sebagai kesalahan server',
        () async {
      final adapter = FakeHttpAdapter(200, {'unexpected': 'bentuk'});
      final store = MemoryTokenStore();
      final repository = AuthRepository(
        client: ApiClient(adapter: adapter),
        tokenStore: store,
      );

      await expectLater(
        repository.verifyOtp(withName, otp: '123456'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.kind, 'kind', ApiExceptionKind.server),
        ),
      );
      expect(store.accessToken, isNull);
      expect(store.refreshToken, isNull);
    });
  });
}
