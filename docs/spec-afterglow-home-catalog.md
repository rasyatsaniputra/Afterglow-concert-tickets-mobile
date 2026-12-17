# Spec — Home Katalog: Hero Ringkas + Event Card Vertikal (Redesign-10)

Status: **final (hasil grilling 2026-12-17)**. Referensi visual: `docs/design-reference/afterglow-web/katalog-01..03.png` (dipakai sebagian). Spec induk: `docs/spec-afterglow-mobile.md`.

## Tujuan

Restyle & restruktur layout home (tab katalog, `catalog_screen.dart`) sesuai arah visual "Afterglow" ala web, **tanpa menyentuh logika/controller** (`catalog_controller.dart`, repository, API, paging). State machine, filter, search, dan bottom sheet filter tetap persis seperti sekarang.

## Keputusan desain (hasil grilling)

### Cakupan

- Styling & susunan layout saja. Tidak mengubah `CatalogController`, `CatalogRepository`, filter, dedupe, atau paging.
- Aturan tetap berlaku: warna 100% dari `Theme.of(context)`, `fontFamily` hanya di `app_theme.dart`, teks UI lewat ARB ID/EN, `Key` lama dipertahankan, dua tema wajib konsisten.

### Hero ringkas (baru)

- Sliver pertama di atas sticky controls, **scroll biasa** (bukan pinned), tinggi ringkas.
- Isi: `EyebrowLabel` mono (`catalogHeroEyebrow`), judul display Anton (`catalogHeroTitle`), satu kalimat deskripsi (`catalogHeroDescription`).
- **Stats inline** menggantikan `CatalogStatsCard`: satu baris mono ringkas — `SHOWS LIVE {n} · CITIES {n}` (label `catalogStatEvents`-style baru `catalogStatsShowsLive` + `catalogStatCities` dipakai ulang). Tidak ada kartu stats terpisah lagi; `catalog_stats_card.dart` dihapus dari layar.
- Struktur scroll: hero (scroll away) → sticky controls pinned (search + chip genre, struktur tetap, hanya restyle senada web) → daftar.

### Event card vertikal (rework `catalog_event_card.dart`)

- Struktur ala web (`katalog-02/03.png`): **poster di atas, lebar penuh card, rasio tetap 3:4** (`AspectRatio` + `BoxFit.cover` — batasan ketat dari user), badge di atas poster (`SoldOutBadge` atau `StatusPill` genre), lalu: nama organizer (badge promotor, bila ada), tanggal + kota, judul Anton, venue, garis pemisah hairline, `MULAI DARI` + harga magenta + CTA.
- **Tanpa heart/bookmark di card** (status bookmark tidak di-map; toggle tetap di detail).
- **Tanpa bar % terjual** (occupancy tidak di-map di versi ini).
- Animasi dipertahankan: press-scale 0.97 dan `_EntranceFade` per indeks, tetap menghormati `MediaQuery.disableAnimationsOf`.
- API widget tetap punya slot `action` (dipakai bookmark screen) dan `entranceIndex`.

### Mode layout card (reusable, carousel-ready)

- `CatalogEventCardLayout` enum: `list` (default), `grid`, `carousel`.
- **List**: 1 kolom penuh di ponsel; `LayoutBuilder` beralih ke **grid 2 kolom saat lebar ≥ 600dp** (tablet/landscape). Grid = `SliverGrid`/`GridView` dengan `childAspectRatio` mengikuti poster 3:4 + blok teks.
- **Carousel**: siap dipakai section lain (mis. Featured menyusul saat ada sumber data API) — `PageView`/`ListView` horizontal, lebar card **75–85% viewport**, peek effect: card berikutnya terlihat sebagian di tepi kanan. Rasio poster sama (3:4). **Section featured sendiri tidak dibangun di tiket ini** (tidak ada flag featured di API).

### Perluasan data (satu-satunya sentuhan data)

- `CatalogEvent` tambah dua field: `organizationName` (`organization_name`) dan `city` (`kota`) — keduanya **sudah dikirim** oleh `GET /events` (lihat `test/support/catalog_fixtures.dart`), hanya belum di-map. Mapping + fixture test saja; controller/repository tidak berubah.

### Bookmark screen

- `bookmark_list_screen.dart` sekalian dipindah ke card vertikal (mode list, slot `action` = ikon hapus yang sudah ada). Perilaku hapus tidak berubah.

## ARB baru (ID + EN, konvensi `catalog*` camelCase)

| Key | ID | EN |
|---|---|---|
| `catalogHeroEyebrow` | `KATALOG RESMI // JADWAL TUR` | `OFFICIAL CATALOG // TOUR SCHEDULE` |
| `catalogHeroTitle` | `Jadwal & Tiket Konser` | `Concert Schedule & Tickets` |
| `catalogHeroDescription` | satu kalimat ringkas | satu kalimat ringkas |
| `catalogStatsShowsLive` | `SHOWS LIVE` | `SHOWS LIVE` |

Key lama semua dipertahankan; `catalogStatEvents`/`catalogStatCities` dipakai ulang untuk stats inline.

## Acceptance

- `flutter analyze` bersih; seluruh suite hijau termasuk test yang disesuaikan (stats card 4-tile → stats inline; struktur card baru).
- Walkthrough katalog (load, search, filter, empty, error, load-more) lolos di dua tema; `shots_light`/`shots_dark` katalog + bookmarks di-regenerate.
- Card vertikal terverifikasi di ketiga mode (list/grid/carousel) — carousel via demo/storyboard komponen.
- Tidak ada perubahan pada `catalog_controller.dart` & `catalog_repository.dart` (kecuali tidak sama sekali); diff test fixture hanya menambah `organization_name`/`kota`.
- Satu kommit: "Redesign-10 — Home katalog: hero ringkas, stats inline, event card vertikal (carousel-ready)".
