# 02: Lengkapi Nama tampilan di Profil

**What to build:** Penonton yang melewati kolom nama saat Sign in tetap bisa masuk ke Home. Ia kemudian dapat melengkapi Nama tampilan Akunnya lewat halaman Profil, menyimpannya, dan melihat hasilnya tanpa keluar dari aplikasi.

**Blocked by:** 01: Sign in terpadu — email + nama opsional → OTP → Home

**Status:** done

- [x] Penonton yang tidak mengisi nama saat Sign in sampai di Home dengan sesi aktif dan tanpa kegagalan.
- [x] Halaman Profil menampilkan kondisi nama kosong dengan stabil, tanpa kegagalan penguraian data Akun.
- [x] Penonton dapat mengisi dan menyimpan Nama tampilan baru lewat profil Akun; nilai tersebut tampil setelah disimpan dan tetap ada saat dibuka ulang.
- [x] Nama tampilan tunduh pada batas panjang yang berlaku untuk Akun.
- [x] Test kondisi nama kosong dan pengisian nama di Profil hijau lewat seam HTTP yang sudah ada.

**Catatan:** layar Profil menampilkan label "Belum diisi" saat nama kosong (kunci `profileNameEmpty`); pengisian nama via form edit memakai batas yang sama dengan Akun (minimal 3, maksimal 50).
