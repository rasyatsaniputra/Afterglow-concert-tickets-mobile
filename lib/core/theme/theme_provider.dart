import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'theme_mode_store.dart';

/// Mode tema aplikasi (redesign-07, README adaptasi `akun-riwayat-01.png`):
/// sistem sebagai default, terang/gelap bisa dipilih dari layar Profil.
///
/// Pilihan ditulis ke [ThemeModeStore] dan dipulihkan saat aplikasi dibuka;
/// UI hanya membaca provider ini sehingga perubahan langsung berlaku via
/// `MaterialApp.themeMode` — pola yang sama dengan LocaleController.
class ThemeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  /// Dipanggil sekali sebelum `runApp`. Kegagalan baca storage tidak boleh
  /// mencegah aplikasi boot — dipakai dengan mode default sistem.
  Future<void> restore() async {
    final String? value;
    try {
      value = await ref.read(themeModeStoreProvider).readThemeMode();
    } on Object {
      return;
    }
    final mode = themeModeFromStorage(value);
    if (mode != null) state = mode;
  }

  /// Mengubah mode tema dan menyimpannya. Mengembalikan `false` bila
  /// penyimpanan gagal — state dikembalikan supaya UI tidak mengaku
  /// tersimpan, mengikuti pola LocaleController.setLocale.
  Future<bool> setMode(ThemeMode mode) async {
    final previous = state;
    state = mode;
    try {
      await ref
          .read(themeModeStoreProvider)
          .writeThemeMode(themeModeToStorage(mode));
      return true;
    } catch (_) {
      if (state == mode) state = previous;
      return false;
    }
  }
}

final themeControllerProvider = NotifierProvider<ThemeController, ThemeMode>(
  ThemeController.new,
);
