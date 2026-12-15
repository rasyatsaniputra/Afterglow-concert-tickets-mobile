import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/providers.dart';

/// Status sesi aplikasi: `true` bila ada token tersimpan (Sign in), `false`
/// bila belum ada sesi. Nilai awal dibaca dari [tokenStoreProvider] — secure
/// storage — sehingga membuka ulang aplikasi tetap dalam kondisi Sign in.
///
/// Berada di `core/auth` karena dipakai lintas fitur: splash memilih tujuan
/// pembuka, layar OTP menandai Sign in, dan modul berikutnya (logout/profil).
class SessionController extends AsyncNotifier<bool> {
  /// Pembacaan awal storage; dipegang agar [markSignedIn] bisa menunggu
  /// restore selesai sebelum menimpa hasilnya.
  Future<bool>? _restoring;

  @override
  Future<bool> build() {
    final restoring = _restoring = _readSession();
    return restoring;
  }

  Future<bool> _readSession() async {
    try {
      final store = ref.watch(tokenStoreProvider);
      final accessToken = await store.readAccessToken();
      if (accessToken == null) return false;
      // Access tanpa refresh = sesi mati suri: auto-refresh mustahil,
      // layar berikutnya hanya akan menabrak 401. Perlakukan sebagai
      // tanpa sesi supaya splash membuka Sign in.
      final refreshToken = await store.readRefreshToken();
      return refreshToken != null;
    } on Object {
      // Secure storage gagal dibaca: perlakukan sebagai tanpa sesi agar
      // aplikasi tidak tertahan di splash (story 40).
      return false;
    }
  }

  /// Dipanggil setelah verifikasi OTP sukses menyimpan token. Menunggu
  /// restore awal selesai supaya hasil baca lama tidak menimpa sesi baru.
  Future<void> markSignedIn() async {
    final restoring = _restoring;
    if (restoring != null) {
      try {
        await restoring;
      } on Object {
        // Restore gagal tidak menghalangi Sign in yang baru berhasil.
      }
    }
    if (!ref.mounted) return;
    state = const AsyncData(true);
  }

  /// Dipanggil setelah logout: token sudah dihapus, aplikasi kembali ke
  /// kondisi tanpa sesi (splash berikutnya membuka layar Sign in).
  Future<void> markSignedOut() async {
    if (!ref.mounted) return;
    state = const AsyncData(false);
  }
}

final sessionControllerProvider =
    AsyncNotifierProvider<SessionController, bool>(SessionController.new);
