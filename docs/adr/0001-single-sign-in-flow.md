# 0001: Satu alur Sign in untuk memulai sesi

Satu alur Sign in menggantinya layar, rute, dan state terpisah lama: email
wajib, Nama tampilan opsional, OTP, lalu Home — yang memakai satu `SignInChallenge`
dan satu `SignInState` dari form sampai verifikasi (`/sign-in`,
`/sign-in/verify`). Backend Soundtix passwordless memakai endpoint yang sama
untuk Akun baru maupun yang sudah ada, sehingga cabang "sudah punya Akun?" tidak
diperlukan; Nama tampilan dikirim ke field wire `username` hanya bila diisi.
Seluruh kegagalan permintaan OTP, termasuk 409, memakai pesan generik per
`ApiExceptionKind`.

**Status**: accepted

**Consequences**: splash dan logout mengarah ke `/sign-in`; rute lama sengaja
tidak dipertahankan sebagai alias agar tidak ada dua jalur masuk. Umpan balik
khusus verifikasi OTP (kode salah, terlalu banyak percobaan) tetap terpisah dari
klasifikasi error generik. Test memakai seam HTTP yang sama — router dan widget
asli di atas adapter palsu.
