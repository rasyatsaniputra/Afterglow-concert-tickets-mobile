# Redesign 01 — Fondasi visual + Katalog

Status: **belum dimulai**
Edges: tidak diblokir tiket apa pun; **memblokir** redesign-02..07 (fondasi
font + komponen inti dipakai semua tiket berikutnya). Referensi:
`docs/design-reference/afterglow-web/README.md`, `docs/grilling/bagian-04-redesign-mobile.md`.

## Tugas

Fondasi (dibangun di tiket ini):

- Bundel font OFL via `pubspec.yaml`: **Anton** (display; fallback wrap
  Archivo Black) + **JetBrains Mono**; set `fontFamily` terpusat di
  `app_theme.dart` lewat `textTheme` — body tetap font platform.
- Komponen inti baru di `lib/core/presentation`: `TicketStubCard` (diangkat
  dari `_NotchCircle` privat `ticket_detail_screen.dart`), `EyebrowLabel`
  (mono letterspaced), `StatusPill`, `WatermarkTitle`. Varian via parameter.
  `GradientCta`, wordmark, shell tidak direfactor.

Redesign `catalog_screen.dart` (rujukan `katalog-01..03.png`,
`home-sec-02.png`):

- `SliverAppBar` collapse: eyebrow mono + judul display uppercase +
  watermark kecil ("TOUR 2026" style, dekoratif, `excludeSemantics`).
- Search sticky; filter genre jadi baris chip horizontal bernomor mono;
  dropdown kota/urutan → bottom sheet.
- Kartu event: pertahankan struktur spec branding (poster kiri, badge genre,
  harga magenta, CTA gradien "Beli Tiket", sold-out badge); tambahkan
  indikator % terjual HANYA bila data tersedia (tidak — `CatalogEvent` tidak
  punya occupancy; tetap badge soldOut saja).
- Entrance animasi fade/slide ringan; press-state; tanpa motion berat.
- Semua teks baru lewat ARB ID/EN; Key lama dipertahankan, asersi teks
  walkthrough disesuaikan.

## Acceptance

- `flutter analyze` bersih; seluruh suite test hijau.
- `shots_light` + `shots_dark` ter-regenerate untuk layar katalog dan
  lolos review user.
- Tidak ada `fontFamily` literal di luar `app_theme.dart`; tidak ada string
  UI hardcoded di luar ARB (kecuali dekoratif berveksklusi semantics).
- Satu kommit: "Redesign-01 — fondasi + katalog".
