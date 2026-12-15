/// Validasi email yang dipakai form Sign in agar aturan formatnya tidak
/// berbeda antar layar.
final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Mengembalikan [invalidMessage] bila [value] kosong atau bukan email;
/// pesan spesifik layar tetap ditentukan pemanggil lewat l10n.
String? validateEmail(String? value, String invalidMessage) {
  final email = value?.trim() ?? '';
  if (email.isEmpty || !_emailPattern.hasMatch(email)) {
    return invalidMessage;
  }
  return null;
}

/// Aturan nomor HP mengikuti `PATCH /users/me` (OpenAPI): 9–16 karakter,
/// hanya digit dan `+`. Dipakai bersama oleh validator dan input formatter
/// agar tidak ada dua sumber aturan.
const phoneMinLength = 9;
const phoneMaxLength = 16;
final phoneAllowedCharacters = RegExp(r'[0-9+]');
final _phonePattern = RegExp(r'^[0-9+]+$');

/// Nomor HP opsional: kosong dianggap valid. [invalidMessage] dipakai untuk
/// format yang tidak sesuai kontrak API.
String? validatePhone(String? value, String invalidMessage) {
  final phone = value?.trim() ?? '';
  if (phone.isEmpty) return null;
  if (phone.length < phoneMinLength ||
      phone.length > phoneMaxLength ||
      !_phonePattern.hasMatch(phone)) {
    return invalidMessage;
  }
  return null;
}

/// Batas kontrak API untuk Nama tampilan (`username` pada OpenAPI):
/// wajib 3–50 karakter bila diisi. Sumber aturan tunggal untuk layar
/// Sign in dan Profil (issue 05).
const displayNameMinLength = 3;
const displayNameMaxLength = 50;

/// Nama tampilan opsional: kosong dianggap valid; non-kosong harus memenuhi
/// batas kontrak. [invalidMessage] untuk terlalu pendek, [tooLongMessage]
/// untuk terlalu panjang.
String? validateDisplayName(
  String? value,
  String invalidMessage,
  String tooLongMessage,
) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return null;
  if (name.length < displayNameMinLength) return invalidMessage;
  if (name.length > displayNameMaxLength) return tooLongMessage;
  return null;
}

/// Batas kontrak API untuk nama pemegang tiket (`owner_name`): 2–100
/// karakter (issue 04).
const ownerNameMinLength = 2;
const ownerNameMaxLength = 100;

/// Nama pemegang tiket wajib diisi dan memenuhi batas kontrak.
/// [invalidMessage] untuk terlalu pendek, [tooLongMessage] untuk terlalu
/// panjang.
String? validateOwnerName(
  String? value,
  String invalidMessage,
  String tooLongMessage,
) {
  final name = value?.trim() ?? '';
  if (name.length < ownerNameMinLength) return invalidMessage;
  if (name.length > ownerNameMaxLength) return tooLongMessage;
  return null;
}
