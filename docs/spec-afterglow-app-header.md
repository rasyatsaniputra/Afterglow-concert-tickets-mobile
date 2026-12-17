# Spec — AppHeader Afterglow

> Spec ini disusun dari sesi grilling AppHeader (17 Des 2026).
> Status: **ready-for-agent**

---

## Problem Statement

Setiap layar Afterglow masih memakai `AppBar` bawaan Material dengan styling
default dari `appBarTheme` — flat, tanpa identitas, dan tidak konsisten dengan
bahasa visual "Afterglow Concert Tickets" yang sudah final (Void Black, magenta,
glass modern). Header adalah elemen yang terlihat di hampir setiap layar, tapi
justru paling tertinggal dari redesign.

## Solution

Satu komponen header bersama `AppHeader` bergaya glass modern: blur transparan
di atas konten yang menyusut menjadi surface solid dengan hairline outline saat
konten lewat di bawahnya. Komponen mendukung back button, judul, eyebrow mono,
aksi kanan, wordmark (layar root), dan mode floating di atas poster hero.
Dipasang ke semua layar aplikasi — termasuk home — kecuali splash dan layar auth.

## User Stories

1. Sebagai Penonton, saya ingin semua layar memakai header yang bergaya sama dengan tema Afterglow, sehingga aplikasi terasa satu kesatuan desain.
2. Sebagai Penonton, saya ingin header tembus pandang (glass/blur) yang mengeras menjadi surface solid saat saya scroll, sehingga konten tetap terbaca tanpa header terasa berat.
3. Sebagai Penonton, saya ingin tombol kembali di layar-layar bertingkat, sehingga navigasi mundur selalu jelas.
4. Sebagai Penonton, saya ingin header home/katalog menampilkan wordmark Afterglow di kiri, sehingga layar utama menguatkan identitas brand, bukan judul generik.
5. Sebagai Penonton, saya ingin aksi layar (mis. filter, urutkan) ditempatkan sebagai ikon di kanan header, sehingga aksi utama selalu berada di satu tempat yang konsisten.
6. Sebagai Penonton, saya ingin header di detail event melayang transparan di atas poster dan memunculkan blur saat saya melewati poster, sehingga poster hero tidak tertutup palang.
7. Sebagai Penonton, saya ingin judul layar memakai tipografi platform yang tenang, sehingga header tidak bersaing dengan judul konten ber-font display.
8. Sebagai Penonton, saya ingin header tampil benar di mode gelap maupun terang, sehingga tidak ada header pucat atau kabur di salah satu tema.
9. Sebagai Penonton, saya ingin header menghormati area status bar perangkat saya, sehingga isinya tidak terpotong notched display.
10. Sebagai Penonton, saya ingin splash screen dan layar masuk tetap tanpa header, sehingga momen pertama aplikasi tetap bersih.

## Implementation Decisions

- Komponen baru `AppHeader` di paket komponen inti (`core/presentation`),
  berupa `PreferredSizeWidget` yang dipasang lewat `Scaffold.appBar` — bukan
  slivers, agar migrasi per layar minimal.
- API komponen: `title`, `eyebrow` opsional (label mono), `leading` opsional
  (default tombol back bila bisa pop, wordmark untuk layar root), `actions`
  daftar ikon, dan mode `floating` untuk overlay di atas hero image.
- Visual: tinggi konten 64dp plus safe area (status bar); sudut membulat
  radius 20; glass `BackdropFilter` blur di atas konten; saat konten
  menyusut di bawahnya, latar bertransisi ke surface dengan hairline
  `outlineVariant`.
- Warna 100% dari `Theme.of(context)` — dilarang hardcode, konsisten dengan
  kebijakan palet verbatim yang sudah ada. Judul memakai `titleLarge`
  (tipografi platform); keluarga display (Anton) tidak dipakai di header.
- Mode floating (detail event): transparan penuh di atas poster, ikon leading
  kontras, blur + surface muncul saat scroll melewati area poster.
- Pemasangan: mengganti AppBar lama di semua layar kecuali `splash_screen`,
  `sign_in_screen`, dan `otp_verification_screen`. Perubahan per layar
  disiplin minimal — hanya substitusi header, tidak menyentuh logika.
- Home/katalog memakai varian wordmark yang merender `afterglow_wordmark`
  dengan warna mengikuti onSurface, tanpa tombol back.

## Testing Decisions

- Pengujian hanya pada perilaku luar komponen: judul/eyebrow/actions tampil,
  back muncul bila bisa pop, wordmark pada varian root, dan perubahan latar
  terhadap scroll — bukan detail implementasi internal.
- Seam: widget test komponen di folder test komponen inti — prior art
  `core_components_test.dart` dan `splash_screen_test.dart`.
- Acceptance: seluruh suite hijau; walkthrough penuh tetap lolos di dua tema
  (prior art `walkthrough_test.dart`).

## Out of Scope

- Redesign konten di bawah header (kartu, CTA, dsb.) — sudah dicakup tiket
  redesign lain.
- Splash, sign-in, dan OTP — layar ini sengaja tanpa header.
- Perubahan navigasi/routing.

## Further Notes

- Latar keputusan visual: sesi grilling menetapkan glass/blur (bukan pill
  floating, flat, atau gradient hero), transisi scroll, dan judul
  `titleLarge` — semua jawaban user "ya" pada lima putusan utama.
- Tiket penutup redesign-07 (profil/splash/placeholder/bookmark) belum
  dimulai; pemasangan AppHeader boleh mendahuluinya karena menyentuh layar
  yang sama secara ortogonal (hanya slot header).
