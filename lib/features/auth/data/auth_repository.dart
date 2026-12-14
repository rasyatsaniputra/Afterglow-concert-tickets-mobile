import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/token_store.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_envelope.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import 'auth_tokens.dart';

/// Satu-satunya bentuk data Sign in, dipakai dari form sampai verifikasi OTP.
/// Email selalu ada; [displayName] (Nama tampilan) opsional — Akun baru
/// dibuat otomatis saat verifikasi pertama, Akun yang sudah ada cukup email.
/// API Soundtix passwordless (lihat `docs/soundtix-api-*.json`).
final class SignInChallenge {
  const SignInChallenge({required this.email, this.displayName});

  /// Email penerima kode sekaligus identitas Akun yang diverifikasi.
  final String email;

  /// Nama tampilan Penonton, atau null bila kolomnya dikosongkan.
  final String? displayName;
}

/// Kontrak data Sign in: permintaan & verifikasi OTP dalam satu alur, sesuai
/// kontrak Soundtix (`POST /auth/request-otp` & `POST /auth/verify-otp` — API
/// tidak memiliki field password, lihat docs/soundtix-api-*.json).
///
/// Semua request lewat [ApiClient] (satu-satunya seam HTTP) sehingga test
/// cukup menukar adapternya dengan respons contoh. Error dilempar sebagai
/// `ApiException` dari ApiClient — tidak ada tipe dio yang bocor ke UI.
class AuthRepository {
  AuthRepository({required this.client, required this.tokenStore});

  final ApiClient client;
  final TokenStore tokenStore;

  /// Meminta OTP untuk [challenge]: nama tampilan dikirim bila diisi,
  /// jika kosong permintaan hanya membawa email. 200 berarti kode terkirim.
  ///
  /// Dipakai saat submit form Sign in dan "kirim ulang OTP" di layar verifikasi.
  Future<void> requestOtp(SignInChallenge challenge) async {
    await client.post<dynamic>(
      '/auth/request-otp',
      body: _requestBody(challenge),
    );
  }

  /// Verifikasi OTP. Respons memuat [AuthTokens] (access & refresh — lihat
  /// panduan autentikasi di OpenAPI) yang langsung disimpan ke [TokenStore],
  /// sehingga Penonton berada dalam kondisi Sign in dengan sesi aktif.
  Future<void> verifyOtp(
    SignInChallenge challenge, {
    required String otp,
  }) async {
    final Object? data = await client.post<Object?>(
      '/auth/verify-otp',
      body: {..._requestBody(challenge), 'otp': otp},
    );
    final AuthTokens tokens;
    try {
      tokens = AuthTokens.fromJson(_tokensJson(data));
    } on TypeError {
      // JSON tanpa access_token/refresh_token: bentuk respons menyimpang
      // dari kontrak (OpenAPI tidak merinci skemanya).
      throw ApiException(ApiExceptionKind.server);
    }
    await tokenStore.save(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    );
  }

  /// Pasangan token dalam respons verifikasi. Backend publik memasangnya di
  /// `data.tokens` di dalam envelope `{success, message, data}`; bentuk flat
  /// pada `data` (lama) diteruskan apa adanya sebagai fallback.
  Map<String, Object?> _tokensJson(Object? response) {
    final data = envelopeDataMap(response);
    final nested = data['tokens'];
    if (nested is Map<String, Object?>) return nested;
    return data;
  }

  /// Logout (tiket 05): cabut refresh token di server lalu hapus token
  /// lokal. Kegagalan server/token store tidak boleh menahan Penonton dalam
  /// kondisi Sign in — sesi lokal tetap dibersihkan (best-effort), karena
  /// tombol keluar harus selalu berhasil dari sudut pandang Penonton.
  Future<void> logout() async {
    try {
      final refreshToken = await tokenStore.readRefreshToken();
      if (refreshToken != null) {
        await client.post<dynamic>(
          '/auth/logout',
          body: {'refresh_token': refreshToken},
        );
      }
    } on Object {
      // Jaringan mati, 401, atau storage gagal dibaca: tetap lanjut
      // membersihkan sesi lokal di bawah.
    } finally {
      try {
        await tokenStore.clear();
      } on Object {
        // Storage gagal menghapus bukan alasan menggantung tombol keluar;
        // sesi aplikasi tetap diakhiri (paling buruk token tersisa dan
        // dibersihkan pada percobaan logout berikutnya).
      }
    }
  }

  /// Body permintaan OTP. `username` adalah nama field wire Soundtix untuk
  /// Nama tampilan; tidak dikirim sama sekali bila kolomnya dikosongkan.
  Map<String, Object?> _requestBody(SignInChallenge challenge) => {
    'email': challenge.email,
    if (challenge.displayName case final name? when name.isNotEmpty)
      'username': name,
  };
}

/// Satu repository auth untuk seluruh aplikasi. Test modul auth tidak
/// meng-override provider ini — cukup override [apiClientProvider] (adapter
/// palsu) dan [tokenStoreProvider] (memori), sesuai pola tiket 02.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    client: ref.watch(apiClientProvider),
    tokenStore: ref.watch(tokenStoreProvider),
  ),
);
