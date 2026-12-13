# 03: Sign in — permintaan & verifikasi OTP

**What to build:** Penonton memulai sesi lewat satu alur Sign in: mengisi alamat
email dan Nama tampilan (opsional), menerima kode OTP lewat email, memasukkannya
di layar verifikasi, lalu tiba di Home dengan Akun aktif. Akun baru dibuat otomatis
pada verifikasi pertama; tidak ada kata sandi maupun langkah daftar terpisah.

> Tiket ini dahulu berjudul "Register + verifikasi OTP" dan menyebut password.
> Kedua alur tersebut sudah disatukan — lihat `docs/adr/0001-single-sign-in-flow.md`.

**Blocked by:** 01 (Fondasi app shell), 02 (Seam HTTP boundary).

**Status:** done (disatukan ke alur Sign in)

- [x] Form Sign in dengan validasi input; Nama tampilan opsional
- [x] Layar verifikasi OTP terbuka setelah permintaan
- [x] Kirim ulang OTP berfungsi memakai data Sign in yang sama
- [x] Verifikasi sukses menyimpan token, menandai sesi aktif, dan membuka Home
- [x] Pesan error generik untuk kegagalan permintaan; pesan jelas untuk OTP salah
- [x] Test alur Sign in sukses & gagal verifikasi lewat seam HTTP
