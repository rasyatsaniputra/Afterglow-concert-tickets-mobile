# Design Tree — Bagian 2: Color Scheme Final (Afterglow)

> Rekonstruksi interview grilling Bagian 2 ke format design tree (skill `grilling`).
> Dipicu user mengirim color scheme referensi
> (`docs/color-scheme-reference.jpg`) dan aset logo final.
> Status: **frontier kosong** — semua cabang dikunjungi, tidak ada yang diasumsikan diam-diam.

```
Root: Instalasi color scheme final (Fakta tertunda #1)
      + pelunasan Fakta tertunda #2 (logo final)
│
├── [R1] Palet final ── dipakai verbatim dari gambar
│   └── [turunan] Tetap satu titik penggantian di core/theme/app_theme.dart;
│       dilarang hardcode warna di layar (keputusan bagian 01 tetap berlaku).
│
├── [R1] Arsitektur tema ── hand-built ColorScheme per brightness
│   └── [turunan] ColorScheme.fromSeed digugurkan: fromSeed meregenerasi
│       varian tonal dan membuang Void Black/Dark Plum sebagai surface.
│   └── [turunan] Semua role Material diisi eksplisit — role kosong akan
│       jatuh ke default ungu Material dan bocor ke UI.
│
├── [R1] Mode default ── ikut setting sistem (desain dark-first)
│   └── [turunan] MaterialApp tanpa themeMode eksplisit (default system);
│       dark = atmosfer brand utama, light tetap dipelihara.
│
├── [R1] Kebijakan kontras ── hex verbatim + pembatasan role
│   └── [turunan] Magenta tidak pernah menjadi teks body di surface terang
│       (4.9:1 di Void Black ✓; 4.4:1 di Dark Plum ✗ marginal; 3.8:1 di
│       Light BG ✗) — hanya CTA, teks besar, dan aksen.
│
├── [R1] Cakupan sesi ── token warna saja
│   └── [turunan] Mockup komponen (kartu tiket, badge, gradient CTA)
│       ditunda ke grilling per fitur (Bagian 2–7 tiket).
│
├── [R2] onPrimary (label CTA) ── putih, tebal 16
│   └── [turunan] AA-large terpenuhi (4.05:1, label w700 16sp);
│       alternatif Void Black (4.87:1, AA-normal) ditolak demi mockup.
│
├── [R2] Role gap ── derivasi dalam logika tint palet (veto per-role)
│   ├── error ── #E5484D (dark) / #C0283F (light)
│   ├── success ── #3DD68C (dark) / #1A7F5A (light)
│   ├── warning ── #F5C518 (dark) / #8A6D00 (light)
│   ├── outline ── #3D3038 (dark) / #E0D8DE (light)
│   ├── disabled ── onSurface 38% (default widget M3)
│   └── surface pressed ── surfaceContainerHigh #2A1B26 / #F0EAF0
│
├── [R2] Secondary ── Deep Magenta #70264F
│   └── [turunan] Dari label sendiri "akses sekunder" di referensi;
│       vignette/gradient tetap urusan komponen (ditunda).
│
├── [R2] Icon mark final ── pelunasan Fakta tertunda #2 (SVG dari user)
│   └── [turunan] Dirender 1:1 oleh tool/generate_branding_assets.dart
│       (viewBox 32 → 1024); adaptive background #0B090B Void Black —
│       satu-satunya warna tanpa jahitan dengan disc fill mark.
│   └── [turunan] Wordmark: sumber putih-di-atas-hitam dikonversi
│       luminance→alpha; runtime diwarnai via BlendMode.srcIn mengikuti
│       onSurface (Soft White di dark, Light Text di light).
│
└── [R3] Catatan dokumen ── file ini + tabel fakta tertunda bagian 01
    diperbarui.
```

**Legenda:**
- `[R1] [R2] [R3]` = ronde interview saat keputusan diambil.
- `[turunan]` = keputusan yang menggantung langsung dari keputusan induknya.
- ⏳ **Fakta tertunda** = input user/environment yang tinggal dipasang.

## Pemetaan hex → role (satu-satunya sumber kebenaran di app_theme.dart)

| Referensi (gambar) | Hex | Role dark | Role light |
|---|---|---|---|
| Electric Magenta | `#D14D91` | primary | primary |
| Deep Magenta | `#70264F` | secondary | secondary |
| Void Black | `#0B090B` | surface | inverseSurface |
| Dark Plum | `#20151D` | surfaceContainer | — (tertutup palet) |
| Soft White | `#F8F0F5` | onSurface | inverseSurface teks |
| Muted Gray | `#A58D9C` | onSurfaceVariant | — |
| Light BG | `#FAF7F9` | — | surface |
| Light Card | `#FFFFFF` | — | surfaceContainer |
| Light Text | `#120C11` | onInverseSurface | onSurface |
| Light Muted | `#6B5B67` | — | onSurfaceVariant |

## Fakta tertunda (pembaruan atas bagian 01)

| # | Fakta | Status |
|---|---|---|
| 1 | Color scheme final | ✅ Terlunasi — dipakai verbatim, dipasang di `app_theme.dart` |
| 2 | Logo/aset final | ✅ Terlunasi — wordmark + icon mark dari user |
| 3 | URL backend publik bila di-deploy | ⏳ Tetap terbuka (saat backend di-hosting) |

## Kesimpulan

- Interview Bagian 2 valid terhadap proses skill `grilling`: frontier kosong
  setelah tiga ronde, dan pelaksanaannya (tulis dokumen → swap tema) berjalan
  dari pengertian bersama yang dikonfirmasi user.
- Token warna selesai; keputusan komponen (kartu tiket, badge, gradient CTA)
  menyusul di grilling per fitur.
