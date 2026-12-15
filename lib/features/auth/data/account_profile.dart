import 'package:freezed_annotation/freezed_annotation.dart';

part 'account_profile.freezed.dart';
part 'account_profile.g.dart';

/// Profil Akun Penonton yang sedang Sign in (kontrak `GET/PATCH /users/me`).
///
/// GLOSSARY menyebut entitas ini **Akun**; OpenAPI hanya menyebut identitas
/// (ID, email, role) dan `no_hp` untuk kontak e-tiket — Nama tampilan
/// dikirim backend pada field wire `username` (lihat ADR-0001). Field yang
/// tidak dipakai UI dibuat nullable agar respons backend yang lebih ramping
/// tetap terbaca.
@freezed
abstract class AccountProfile with _$AccountProfile {
  const factory AccountProfile({
    @JsonKey(fromJson: _idFromJson) String? id,
    required String email,

    /// Nama tampilan Akun — kontrak API Soundtix menyebutnya `username`
    /// pada wire; nama domainnya tetap [displayName].
    @JsonKey(name: 'username') required String displayName,
    @JsonKey(name: 'no_hp') String? noHp,
    String? role,
  }) = _AccountProfile;

  factory AccountProfile.fromJson(Map<String, Object?> json) =>
      _$AccountProfileFromJson(json);
}

/// ID bisa dikirim sebagai string UUID maupun angka; UI hanya butuh
/// representasi teks, jadi keduanya dinormalkan.
String? _idFromJson(Object? value) => value?.toString();
