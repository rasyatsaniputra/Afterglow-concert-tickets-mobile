import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/auth/session_controller.dart';
import 'package:afterglow_mobile/core/auth/token_store.dart';
import 'package:afterglow_mobile/core/network/providers.dart';

import '../../support/broken_token_store.dart';
import '../../support/memory_token_store.dart';

/// Aturan baca sesi (tiket 02): hanya pasangan token LENGKAP yang dianggap
/// sesi. Access tanpa refresh = "sesi mati suri" (auto-refresh mustahil) →
/// diperlakukan sebagai tanpa sesi; storage yang melempar exception pun tidak
/// boleh menyeret aplikasi keluar dari splash.
void main() {
  Future<bool> readSession(TokenStore store) async {
    final container = ProviderContainer(
      overrides: [tokenStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    return container.read(sessionControllerProvider.future);
  }

  test('pasangan token lengkap → sesi aktif', () async {
    final store = MemoryTokenStore(
      accessToken: 'access-1',
      refreshToken: 'refresh-1',
    );
    expect(await readSession(store), isTrue);
  });

  test('tanpa token sama sekali → tanpa sesi', () async {
    expect(await readSession(MemoryTokenStore()), isFalse);
  });

  test('access tanpa refresh → tanpa sesi (bukan sesi mati suri)', () async {
    expect(
      await readSession(MemoryTokenStore(accessToken: 'access-tertinggal')),
      isFalse,
    );
  });

  test('refresh tanpa access → tanpa sesi', () async {
    expect(
      await readSession(MemoryTokenStore(refreshToken: 'refresh-tertinggal')),
      isFalse,
    );
  });

  test('storage melempar exception saat dibaca → tanpa sesi, tanpa crash',
      () async {
    expect(await readSession(BrokenTokenStore()), isFalse);
  });
}
