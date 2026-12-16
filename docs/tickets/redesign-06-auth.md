# Redesign 06 — Sign In + OTP

Status: **belum dimulai**
Edges: diblokir **redesign-01**. Referensi: `02-signin-modal.png`,
`03-otp-modal.png`.

## Tugas

`sign_in_screen.dart` (rujukan `02-signin-modal.png`):

- Layar penuh dark-first: eyebrow mono "AKSES GERBANG // PASSWORDLESS"
  style + judul display "MASUK ARENA KONSER" style (wording final via
  nada-web, Q11); input email ikon @, border fokus magenta; CTA blok gradien.
- Chip akun demo (buyer/organizer/gatecrew/admin@soundtix.id) hanya tampil
  di build debug.

`otp_verification_screen.dart` (rujukan `03-otp-modal.png`):

- 6 kotak digit individual (auto-advance, paste, keyboard numeric), label
  mono, countdown kirim ulang mono "KIRIM ULANG 60s".
- Judal eyebrow langkah kedua mengikuti gaya web ("KODE TERKIRIM KE: …",
  "Ganti Email" sebagai text-button).

Teks baru lewat ARB ID/EN; `Key` dipertahankan; alur & validasi tidak berubah.

## Acceptance

- Suite hijau; asersi teks walkthrough disesuaikan.
- Shots sign-in + OTP ter-regenerate dark & light, lolos review.
- Satu kommit: "Redesign-06 — auth".
