import 'package:afterglow_mobile/core/theme/theme_mode_store.dart';

/// Theme mode store in-memory untuk test — pola yang sama dengan
/// [MemoryLocaleStore]: toggle di layar Profil ditulis ke sini sehingga
/// persistensi pilihan tema bisa diverifikasi tanpa plugin native.
class MemoryThemeModeStore implements ThemeModeStore {
  String? _value;

  String? get themeModeValue => _value;

  @override
  Future<String?> readThemeMode() async => _value;

  @override
  Future<void> writeThemeMode(String value) async {
    _value = value;
  }
}
