/// Penyimpanan access & refresh token (tiket 02: secure storage).
///
/// Sebagai interface supaya test dapat menukarnya dengan penyimpanan
/// di memori (pola "override provider + adapter palsu"); di aplikasi
/// nyata dipakai [SecureTokenStore] berbasis flutter_secure_storage —
/// token disimpan terenkripsi, bukan di shared_preferences.
abstract interface class TokenStore {
  /// Access token yang sedang aktif, atau null bila belum ada sesi.
  Future<String?> readAccessToken();

  /// Refresh token yang sedang aktif, atau null bila belum ada sesi.
  Future<String?> readRefreshToken();

  /// Menyimpan pasangan token (hasil Sign in atau hasil refresh).
  ///
  /// Implementasi wajib tidak menyisakan access token tanpa refresh token
  /// bila tulis gagal di tengah pasangan — [TokenStore] adalah seam sesi.
  Future<void> save({
    required String accessToken,
    required String refreshToken,
  });

  /// Menghapus semua token (logout atau refresh gagal).
  Future<void> clear();
}
