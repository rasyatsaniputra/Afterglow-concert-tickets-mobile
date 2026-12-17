# Redesign 10 — Home Katalog: Hero + Event Card Vertikal

Status: **belum dimulai**
Edges: tidak diblokir; bergantung komponen inti yang sudah ada (`EyebrowLabel`,
`StatusPill`, `SoldOutBadge`, `GradientCta`, `EventPoster`, `AppHeader`).
Spec: `docs/spec-afterglow-home-catalog.md`. Referensi:
`docs/design-reference/afterglow-web/katalog-01..03.png` (dipakai sebagian).

## Tugas

Model (satu-satunya perubahan data; controller/repository tidak disentuh):

- `catalog_event.dart`: tambah `organizationName` (`organization_name`) dan
  `city` (`kota`) — sudah dikirim API, tinggal di-map. Regenerate freezed/json;
  tambah kedua field di fixture `test/support/catalog_fixtures.dart`.

`catalog_event_card.dart` → card vertikal ala web:

- Poster atas lebar penuh, rasio **3:4** (`AspectRatio`, `BoxFit.cover`,
  batasan ketat), badge sold-out/genre di atas poster.
- Isi: organizer (bila ada), tanggal + kota, judul Anton, venue, hairline,
  `MULAI DARI` + harga magenta + CTA "Beli Tiket" (key & route tetap).
- Tanpa heart, tanpa bar % terjual. Slot `action` + `entranceIndex`
  dipertahankan; press-scale & entrance fade dipertahankan (hormati
  `disableAnimationsOf`).
- Mode layout: `list` / `grid` / `carousel`. List 1 kolom, grid 2 kolom
  bila lebar ≥ 600dp (`LayoutBuilder`); carousel horizontal 75–85% viewport
  dengan peek — reusable untuk Featured mendatang, tanpa section featured di
  tiket ini (tidak ada flag API).

`catalog_screen.dart`:

- Sliver hero ringkas (scroll biasa): eyebrow mono, judul Anton, deskripsi,
  stats inline satu baris mono (`SHOWS LIVE n · CITIES n`).
- Hapus `CatalogStatsCard` dari layar (empty view juga); sticky controls
  pinned tetap, hanya restyle senada web.
- Daftar memakai mode list/grid sesuai lebar.

`bookmark_list_screen.dart`: pindah ke card vertikal, slot `action` = hapus
yang sudah ada; perilaku tidak berubah.

ARB ID/EN baru: `catalogHeroEyebrow`, `catalogHeroTitle`,
`catalogHeroDescription`, `catalogStatsShowsLive`. Key lama dipertahankan.

## Acceptance

- `flutter analyze` bersih; suite hijau termasuk test yang disesuaikan
  (stats card → stats inline, struktur card baru).
- Walkthrough katalog dua tema lolos; `shots_light`/`shots_dark` katalog +
  bookmarks di-regenerate.
- Card terverifikasi di tiga mode (carousel via storyboard/demo komponen).
- Satu kommit: "Redesign-10 — Home katalog: hero ringkas, stats inline,
  event card vertikal (carousel-ready)".
