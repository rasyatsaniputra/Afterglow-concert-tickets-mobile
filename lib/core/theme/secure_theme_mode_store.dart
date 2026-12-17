import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'theme_mode_store.dart';

/// Implementasi [ThemeModeStore] dengan flutter_secure_storage — dependency
/// yang sudah ada dan konsisten dengan penyimpanan bahasa di core/l10n.
class SecureThemeModeStore implements ThemeModeStore {
  SecureThemeModeStore(this._storage);

  final FlutterSecureStorage _storage;

  static const _themeModeKey = 'soundtix_theme_mode';

  @override
  Future<String?> readThemeMode() => _storage.read(key: _themeModeKey);

  @override
  Future<void> writeThemeMode(String value) =>
      _storage.write(key: _themeModeKey, value: value);
}
