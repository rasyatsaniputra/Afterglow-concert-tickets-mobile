# Redesign 08 — AppHeader: Komponen

Status: **belum dimulai**
Edges: memblokir **redesign-09**. Spec: `docs/spec-afterglow-app-header.md`.
Referensi: atmosfer glass "Afterglow Concert Tickets", `afterglow_wordmark.dart`,
`gradient_cta.dart` (pola komponen inti yang sudah ada).

## Tugas

Komponen baru `app_header.dart` di komponen inti (`core/presentation`):

- `PreferredSizeWidget` dipasang via `Scaffold.appBar`; konten 64dp + safe area.
- API: `title`, `eyebrow` opsional (mono), `leading` opsional (default back
  bila bisa pop), `actions`, varian wordmark (layar root), mode `floating`.
- Glass `BackdropFilter` blur; saat konten scroll lewat di bawahnya, transisi
  halus ke surface + hairline `outlineVariant`.
- Mode floating: transparan di atas hero poster (untuk detail event), blur
  muncul setelah melewati poster.
- Warna 100% dari `Theme.of(context)`; judul `titleLarge` (bukan Anton);
  radius 20. Dua tema wajib konsisten.
- Widget test perilaku luar: judul/eyebrow/actions tampil, back bila bisa pop,
  wordmark pada varian root, transisi latar saat scroll — prior art
  `core_components_test.dart`.

## Acceptance

- Suite hijau termasuk widget test baru.
- Storyboard/demo komponen terlihat benar di `shots_light`/`shots_dark` dua tema.

---

# Redesign 09 — AppHeader: Pemasangan ke Semua Layar

Status: **belum dimulai**
Edges: diblokir **redesign-08**. Spec: `docs/spec-afterglow-app-header.md`.

## Tugas

Ganti AppBar lama dengan AppHeader di semua layar **kecuali**
`splash_screen.dart`, `sign_in_screen.dart`, `otp_verification_screen.dart`:

- Home/katalog: varian wordmark di kiri + aksi (filter, urutkan) di kanan.
- Detail event: mode `floating` di atas poster hero.
- Layar bertingkat (checkout, tiket, riwayat, profil, bookmark, sukses,
  e-tiket detail): back + judul, aksi sesuai yang sudah ada — penyesuaian
  minimal per layar, tanpa menyentuh logika/controller.
- `Key` dan teks ARB ID/EN dipertahankan.

## Acceptance

- Suite hijau; walkthrough penuh (splash→…→kuitansi) lolos di dua tema.
- `shots_light`/`shots_dark` seluruh layar di-regenerate.
- Satu kommit: "Redesign-08/09 — AppHeader glass ke semua layar".
