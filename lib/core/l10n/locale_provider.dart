import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'locale_store.dart';

/// Bahasa aktif aplikasi: Indonesia default, English via toggle manual
/// (keputusan R3 bagian 01 — "ikut locale sistem" ditolak).
///
/// Pilihan ditulis ke [LocaleStore] dan dipulihkan saat aplikasi dibuka;
/// UI hanya membaca provider ini sehingga perubahan langsung berlaku di
/// seluruh aplikasi via `MaterialApp.locale`.
class LocaleController extends Notifier<Locale> {
  @override
  Locale build() => const Locale('id');

  /// Dipanggil sekali sebelum `runApp` supaya tidak ada kedip bahasa default.
  /// Kegagalan baca storage (mis. keystore Android korup) tidak boleh
  /// mencegah aplikasi boot — dipakai dengan bahasa default Indonesia,
  /// mengikuti pola jaga [SessionController] di core/auth.
  Future<void> restore() async {
    final String? code;
    try {
      code = await ref.read(localeStoreProvider).readLanguageCode();
    } on Object {
      return;
    }
    if (isSupportedLanguageCode(code)) state = Locale(code!);
  }

  /// Mengubah bahasa dan menyimpannya. Mengembalikan `false` bila penyimpanan
  /// gagal — state dikembalikan supaya UI tidak mengaku tersimpan.
  Future<bool> setLocale(Locale locale) async {
    if (!isSupportedLanguageCode(locale.languageCode)) return false;
    final previous = state;
    state = locale;
    try {
      await ref.read(localeStoreProvider).writeLanguageCode(locale.languageCode);
      return true;
    } catch (_) {
      if (state == locale) state = previous;
      return false;
    }
  }
}

final localeControllerProvider =
    NotifierProvider<LocaleController, Locale>(LocaleController.new);
