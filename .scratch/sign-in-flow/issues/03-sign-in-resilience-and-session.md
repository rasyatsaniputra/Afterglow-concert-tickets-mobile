# 03: Ketahanan Sign in & sesi

**What to build:** Penonton mendapat umpan balik yang jelas setiap kali Sign in tidak berjalan mulus — mulai dari email yang salah format, kode OTP yang keliru atau terlalu sering dicoba, sampai gangguan jaringan — dan sesinya tetap nyaman dipakai setelah aplikasi dibuka ulang.

**Blocked by:** 01: Sign in terpadu — email + nama opsional → OTP → Home

**Status:** done

- [x] Alamat email yang tidak valid menampilkan pesan validasi dan tidak mengirim permintaan OTP sama sekali.
- [x] Kode OTP salah, percobaan verifikasi berlebih, permintaan ulang kode, serta kegagalan jaringan/server masing-masing menampilkan pesan yang tepat.
- [x] Permintaan ulang kode OTP memakai data Sign in yang sama dan tidak menampilkan pesan "kode salah".
- [x] Sesi Penonton bertahan saat aplikasi dibuka ulang.
- [x] Kredensial yang kedaluwarsa diperbarui otomatis tanpa mengganggu Penonton.
- [x] Logout mengakhiri sesi dan membersihkan kredensial lokal meskipun server tidak merespons.
- [x] Test seluruh skenario di atas hijau lewat seam HTTP yang sudah ada.

**Catatan:** kegagalan jaringan/server pada permintaan OTP (form), verifikasi kode, dan kirim ulang diuji lewat adapter palsu dengan status negatif (server mati) maupun 500; batas percobaan (429) di verifikasi dan kirim ulang memakai pesan "Terlalu banyak percobaan kode…"; 401 (kode salah) dan 422 (kode salah) di verifikasi, plus kegagalan kirim ulang tanpa pesan "kode salah", diuji lewat test `test/features/auth/sign_in_resilience_test.dart` dan `sign_in_otp_test.dart`; sesi persist, auto-refresh 401→`/auth/refresh`→retry, dan logout server mati sudah ada di test tiket 04/05; penambahan pengujian: `test/features/auth/sign_in_resilience_test.dart`.
