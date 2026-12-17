import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'secure_theme_mode_store.dart';

/// Boundary penyimpanan tema (redesign-07): sistem/terang/gelap. Dipisah
/// dari [ThemeController] supaya persistence bisa diganti di test — pola
/// seam yang sama dengan `LocaleStore` di core/l10n.
abstract interface class ThemeModeStore {
  Future<String?> readThemeMode();

  Future<void> writeThemeMode(String value);
}

final themeModeStoreProvider = Provider<ThemeModeStore>(
  (ref) => SecureThemeModeStore(const FlutterSecureStorage()),
);

/// Satu titik konversi ThemeMode ↔ nilai storage (menghindari switch
/// tersebar di controller dan pemakai UI).
ThemeMode? themeModeFromStorage(String? value) => switch (value) {
  'light' => ThemeMode.light,
  'dark' => ThemeMode.dark,
  'system' => ThemeMode.system,
  _ => null,
};

String themeModeToStorage(ThemeMode mode) => mode.name;
