import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:afterglow_mobile/core/auth/secure_token_store.dart';

import '../../support/fake_secure_storage.dart';

/// Integritas pasangan token di SecureTokenStore (tiket 02): kegagalan
/// penyimpanan parsial tidak boleh menyisakan sesi tanpa refresh token
/// ("sesi mati suri" — splash menganggap ada sesi, auto-refresh mustahil).
void main() {
  const accessKey = 'soundtix_access_token';
  const refreshKey = 'soundtix_refresh_token';

  test('save menyimpan kedua token dalam satu pasangan', () async {
    final storage = FakeSecureStorage();
    final store = SecureTokenStore(storage);

    await store.save(accessToken: 'access-1', refreshToken: 'refresh-1');

    expect(store.readAccessToken(), completion('access-1'));
    expect(store.readRefreshToken(), completion('refresh-1'));
    expect(storage.values, {accessKey: 'access-1', refreshKey: 'refresh-1'});
  });

  test('refresh ditulis sebelum access (access adalah penanda sesi)',
      () async {
    final storage = FakeSecureStorage();
    final store = SecureTokenStore(storage);

    await store.save(accessToken: 'access-1', refreshToken: 'refresh-1');

    expect(storage.writeOrder, [refreshKey, accessKey]);
  });

  test('kegagalan di tulis kedua tidak menyisakan access tanpa refresh',
      () async {
    final storage = FakeSecureStorage()..failWriteKeys.add(accessKey);
    final store = SecureTokenStore(storage);

    await expectLater(
      store.save(accessToken: 'access-1', refreshToken: 'refresh-1'),
      throwsA(isA<PlatformException>()),
    );

    expect(storage.values[accessKey], isNull);
    // Rollback best-effort menghapus refresh yang sudah tertulis.
    expect(storage.values[refreshKey], isNull);
    expect(await store.readAccessToken(), isNull);
  });

  test('kegagalan di tulis pertama tidak menyentuh storage sama sekali',
      () async {
    final storage = FakeSecureStorage()..failWriteKeys.add(refreshKey);
    final store = SecureTokenStore(storage);

    await expectLater(
      store.save(accessToken: 'access-1', refreshToken: 'refresh-1'),
      throwsA(isA<PlatformException>()),
    );

    expect(storage.values, isEmpty);
  });

  test('kegagalan rollback tetap melempar dan tidak menandai sesi', () async {
    final storage = _StorageWithBrokenCleanup(
      failWriteKeys: {accessKey},
      failDeleteKeys: {accessKey, refreshKey},
    );
    final store = SecureTokenStore(storage);

    await expectLater(
      store.save(accessToken: 'access-1', refreshToken: 'refresh-1'),
      throwsA(isA<PlatformException>()),
    );

    // Tidak ada pasangan lengkap yang tertinggal — readAccessToken null
    // karena access gagal ditulis; refresh sisa dianggap tanpa sesi oleh
    // SessionController.
    expect(await store.readAccessToken(), isNull);
    expect(await store.readRefreshToken(), 'refresh-1');
  });

  test('readAccessToken melempar saat storage korup (dijaga pemanggil)',
      () async {
    final storage = FakeSecureStorage(failReads: true);
    final store = SecureTokenStore(storage);

    await expectLater(store.readAccessToken(), throwsA(isA<Exception>()));
  });
}

class _StorageWithBrokenCleanup extends FakeSecureStorage {
  _StorageWithBrokenCleanup({
    required super.failWriteKeys,
    required Set<String> failDeleteKeys,
  }) : _failDeleteKeys = {...failDeleteKeys};

  final Set<String> _failDeleteKeys;

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (_failDeleteKeys.contains(key)) {
      throw PlatformException(
        code: 'keystore_corrupt',
        message: 'penghapusan gagal (emulasi keystore korup)',
      );
    }
    values.remove(key);
  }
}
