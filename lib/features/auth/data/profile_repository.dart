import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_envelope.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import 'account_profile.dart';

/// Kontrak data profil Akun (tiket 05): baca & ubah identitas lewat
/// `GET/PATCH /users/me` (OpenAPI Soundtix — PATCH hanya menerima field
/// wire `username` untuk Nama tampilan dan `no_hp`; email tidak dapat
/// diubah).
///
/// Diverifikasi terhadap backend live (`api.afterglow.my.id`, Des 2026):
/// SEMUA respons — sukses maupun error — terbungkus envelope
/// `{success, message, data}`; profil berada di dalam `data`. Bentuk flat
/// tidak pernah muncul, jadi parser sengaja ketat envelope (sama seperti
/// modul lain via [envelopeDataMap]).
///
/// Semua request lewat [ApiClient] sehingga test cukup menukar adapter HTTP.
class ProfileRepository {
  ProfileRepository({required this.client});

  final ApiClient client;

  /// Profil Penonton yang sedang Sign in.
  Future<AccountProfile> fetchProfile() async =>
      _parse(envelopeDataMap(await client.get<Object?>('/users/me')));

  /// Menyimpan perubahan profil, lalu membaca ulang dari server supaya yang
  /// ditampilkan adalah data kanonis.
  ///
  /// `no_hp` hanya dikirim bila berisi nomor: backend live menolak
  /// `no_hp: null` dan string kosong dengan 422 `VALIDATION_ERROR`
  /// (skema `^[0-9+]+$`, 9–16 digit), dan tidak ada endpoint khusus untuk
  /// menghapusnya. Mengosongkan kolom karena itu menyimpan perubahan lain
  /// tanpa menyentuh nomor lama — nilai yang tampil selalu mengikuti server.
  Future<AccountProfile> updateProfile({
    required String displayName,
    String? noHp,
  }) async {
    await client.patch<dynamic>(
      '/users/me',
      body: {
        // Nama tampilan memakai kosakata domain; field wire-nya tetap
        // `username` sesuai ADR-0001.
        'username': displayName,
        if (noHp != null && noHp.isNotEmpty) 'no_hp': noHp,
      },
    );
    return fetchProfile();
  }

  /// Isi `data` profil wajib dapat dipetakan ke [AccountProfile]; bentuk yang
  /// menyimpang dilaporkan sebagai kesalahan server, bukan crash parse.
  AccountProfile _parse(Map<String, Object?> data) {
    try {
      return AccountProfile.fromJson(data);
    } on TypeError {
      throw ApiException(ApiExceptionKind.server);
    }
  }
}

/// Satu repository profil untuk seluruh aplikasi; test meng-override
/// [apiClientProvider] (adapter palsu) seperti modul sebelumnya.
final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(client: ref.watch(apiClientProvider)),
);
