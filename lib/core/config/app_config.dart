/// Konfigurasi aplikasi di SATU titik.
///
/// URL publik backend sudah dipasang (Fakta tertunda #3 terlunasi) — cukup
/// [baseUrl] di sini, tidak ada perubahan kode lain.
abstract final class AppConfig {
  /// Base URL backend Soundtix.
  ///
  /// Default: backend publik `https://api.afterglow.my.id` (Fakta tertunda #3,
  /// URL dari user — tanpa trailing slash karena dio menyambung base + path).
  ///
  /// Untuk pengembangan lokal, base URL bisa diganti TANPA mengedit kode,
  /// lewat `--dart-define` saat menjalankan aplikasi, contoh:
  ///
  /// ```
  /// flutter run --dart-define=SOUNDTIX_BASE_URL=http://10.0.2.2:3000
  /// ```
  static const String baseUrl = String.fromEnvironment(
    'SOUNDTIX_BASE_URL',
    defaultValue: 'https://api.afterglow.my.id',
  );

  /// URL absolut untuk aset yang dikirim backend sebagai path relatif
  /// (poster event: `/uploads/...`). URL absolut dibiarkan apa adanya.
  static String mediaUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return path.startsWith('/') ? '$base$path' : '$base/$path';
  }
}
