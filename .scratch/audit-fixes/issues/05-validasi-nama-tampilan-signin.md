# 05: Validasi Nama tampilan di Sign in

**What to build:** Form Sign in menolak Nama tampilan yang pasti ditolak backend, sehingga Penonton baru tidak menerima pesan error generik tanpa tahu kolom mana yang salah.

Konteks temuan audit: kontrak API mensyaratkan `username` 3–50 karakter bila diisi. Layar Profil sudah memvalidasi batas itu, tetapi field Nama tampilan di Sign in tidak punya validator sama sekali — nama 1–2 karakter dikirim dan ditolak backend sebagai kegagalan permintaan umum. Aturan batas ada di dua tempat dengan ketatnya berbeda.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [ ] Aturan batas Nama tampilan (opsional; kosong tetap valid; non-kosong harus memenuhi batas kontrak) dijadikan SATU sumber yang dipakai Sign in dan Profil
- [ ] Field Sign in memakai aturan itu dengan pesan l10n yang sudah ada (atau key baru di kedua ARB)
- [ ] Submit Sign in diblokir saat Nama tampilan invalid; perilaku nama kosong tidak berubah (hanya email yang dikirim)
- [ ] Test form Sign in: nama 1–2 karakter ditolak klien, nama valid lanjut, kosong lanjut
