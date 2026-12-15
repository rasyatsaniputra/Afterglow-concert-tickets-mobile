library;

// Fixture respons `/users/me` (profil) untuk seluruh test.
//
// Bentuk ENVELOPE `{success, message, data}` — terverifikasi terhadap
// backend live api.afterglow.my.id (Des 2026): SEMUA respons ber-envelope,
// konsisten dengan fixture `verify-otp` di suite yang sama.
//
// Parameter memakai kosakata domain (`displayName`); kunci JSON di bawah
// tetap field wire `username` sesuai ADR-0001.

Map<String, Object?> profileJson({
  String displayName = 'Budi Santoso',
  Object? phone = '08123456789',
}) => {
  'id': 'user-1',
  'email': 'buyer@soundtix.id',
  'username': displayName,
  'no_hp': phone,
  'role': 'customer',
};

Map<String, Object?> profileResponse([Map<String, Object?>? data]) => {
  'success': true,
  'message': 'Profil pengguna berhasil diambil',
  'data': data ?? profileJson(),
};
