# Redesign 07 — Profil + Splash + Placeholder + Bookmark

Status: **belum dimulai**
Edges: diblokir **redesign-01**. Tiket penutup; risiko terendah (Q8).
Referensi: `akun-riwayat-01.png`, `00-splash-loader.png`, `home-sec-01.png`,
`empty-404-01..02.png`, `katalog-02.png`.

## Tugas

`splash_screen.dart` (rujukan `00-splash-loader.png`, `home-sec-01.png`):

- Wordmark asli + shimmer huruf bertahap (±1s), spotlight radial gradient
  halus di Void Black, progress bar 2px magenta; tanpa teks loading.

`profile_screen.dart` (rujukan `akun-riwayat-01.png`):

- Header avatar inisial + email; section eyebrow: Nama (inline edit),
  Bahasa (segmented ID/EN), Tema (sistem/terang/gelap), Keluar.

`placeholder_screen.dart` (rujukan `empty-404-01..02.png`):

- Template semua empty/error state: eyebrow mono + judul display +
  CTA gradien + text-button sekunder.

`bookmark_list_screen.dart`:

- Reuse kartu katalog hasil redesign-01 persis + aksi hapus (user story 16
  spec branding); empty state pakai template placeholder baru.

Teks baru lewat ARB ID/EN; `Key` dipertahankan.

## Acceptance

- Suite hijau; walkthrough penuh (splash→…→kuitansi) lolos di dua tema.
- Seluruh `shots_light`/`shots_dark` di-regenerate final sebagai bukti
  program redesign selesai.
- Satu kommit: "Redesign-07 — profil + splash + placeholder + bookmark".
