import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'token_store.dart';

/// Implementasi [TokenStore] dengan flutter_secure_storage — access dan
/// refresh token tersimpan terenkripsi di penyimpanan aman platform
/// (keputusan rancangan bagian 1: bukan shared_preferences).
class SecureTokenStore implements TokenStore {
  SecureTokenStore(this._storage);

  final FlutterSecureStorage _storage;

  // Prefiks "soundtix" mengikuti nama backend (platform Soundtix); repo
  // aplikasi ini bernama afterglow_mobile — jangan menyeragamkan prefiks.
  static const _accessKey = 'soundtix_access_token';
  static const _refreshKey = 'soundtix_refresh_token';

  @override
  Future<String?> readAccessToken() => _storage.read(key: _accessKey);

  @override
  Future<String?> readRefreshToken() => _storage.read(key: _refreshKey);

  @override
  Future<void> save({
    required String accessToken,
    required String refreshToken,
  }) async {
    // Urutan tulis: refresh dahulu, access terakhir. Access token adalah
    // penanda sesi (lihat SessionController) — menulisnya paling akhir
    // menjamin pasangan token tidak pernah punya access tanpa refresh,
    // kondisi "sesi mati suri" yang tidak bisa auto-refresh. Kegagalan di
    // tengah jalan dibersihkan best-effort lalu diteruskan ke pemanggil.
    try {
      await _storage.write(key: _refreshKey, value: refreshToken);
      await _storage.write(key: _accessKey, value: accessToken);
    } on Object {
      try {
        await clear();
      } on Object {
        // Storage bahkan gagal menghapus: tidak ada yang bisa dibersihkan;
        // baca sesi memperlakukan pasangan tidak lengkap sebagai tanpa sesi.
      }
      rethrow;
    }
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}
