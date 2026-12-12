# 03: Ketahanan Sign in & sesi

**What to build:** Penonton mendapat umpan balik yang jelas setiap kali Sign in tidak berjalan mulus — mulai dari email yang salah format, kode OTP yang keliru atau terlalu sering dicoba, sampai gangguan jaringan — dan sesinya tetap nyaman dipakai setelah aplikasi dibuka ulang.

**Blocked by:** 01: Sign in terpadu — email + nama opsional → OTP → Home

**Status:** ready-for-agent

- [ ] Alamat email yang tidak valid menampilkan pesan validasi dan tidak mengirim permintaan OTP sama sekali.
- [ ] Kode OTP salah, percobaan verifikasi berlebih, permintaan ulang kode, serta kegagalan jaringan/server masing-masing menampilkan pesan yang tepat.
- [ ] Permintaan ulang kode OTP memakai data Sign in yang sama dan tidak menampilkan pesan "kode salah".
- [ ] Sesi Penonton bertahan saat aplikasi dibuka ulang.
- [ ] Kredensial yang kedaluwarsa diperbarui otomatis tanpa mengganggu Penonton.
- [ ] Logout mengakhiri sesi dan membersihkan kredensial lokal meskipun server tidak merespons.
- [ ] Test seluruh skenario di atas hijau lewat seam HTTP yang sudah ada.
