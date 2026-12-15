# 01: Perbaikan kontrak API profil

**What to build:** Tab Profil membaca dan menampilkan Akun Penonton yang sedang Sign in dari backend publik, dan menyimpan perubahan (Nama tampilan, nomor HP — termasuk mengosongkannya) tanpa gagal, memakai kontrak envelope yang sama dengan seluruh modul lain.

Konteks temuan audit: `ProfileRepository` adalah satu-satunya yang mem-parse `GET /users/me` dari body mentah, padahal backend publik menjawab envelope `{success, message, data}` untuk SEMUA endpoint (terverifikasi live di `api.afterglow.my.id`: `/events`, error 401, `verify-otp` via `data.tokens`). Akibatnya layar Profil selalu error vs backend nyata. Test menutupi ini: fixture `/users/me` flat sementara endpoint lain di suite yang sama ber-envelope — dua asumsi bersaing.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [ ] `ProfileRepository.fetchProfile` dan `updateProfile` membaca dari `data` envelope (toleran bentuk flat hanya bila memang kontrak live membolehkannya — verifikasi terhadap API nyata)
- [ ] Mengosongkan nomor HP sukses di backend nyata: body PATCH tidak mengirim `no_hp: null` bila kontrak menolaknya; perilaku clearing diverifikasi terhadap API live, bukan diasumsikan
- [ ] Fixture test `/users/me` diseragamkan dengan bentuk envelope yang dipakai `verify-otp` di suite yang sama
- [ ] Walkthrough / flow test Profil tetap hijau; analyze bersih
