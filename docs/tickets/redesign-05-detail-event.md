# Redesign 05 — Detail Event (+ perluasan model data)

Status: **belum dimulai**
Edges: diblokir **redesign-01**. Tiket dengan pekerjaan data-layer terbesar.
Referensi: `event-detail-01..03.png`.

## Tugas

Data layer (Q21 — bagian dari tiket ini, bukan feature terpisah):

- Perluas `EventDetail` (`lib/features/catalog/data/event_detail.dart`):
  parse `lineup` (array artis), `rundown`, `facilities`, `rules`,
  `latitude`/`longitude` dari `GET /events/{id}` (sudah dikirim backend,
  belum di-parse). Tambah fixture + unit test parser.

`event_detail_screen.dart`:

- Hero: poster + eyebrow "KONSER MUSIK LIVE // RESMI" + judul display;
  pill status + tombol simpan mengambang di atas hero. Vignette radial
  branding lama dipertahankan (bukan dihapus).
- Bar okupansi: `occupancy_percent` → bar tipis + label mono "OKUPANSI xx%"
  (hanya di sini — Q20).
- Struktur tab ala web: **Line-up / Syarat & Fasilitas / Lokasi** —
  tiap tab fallback rapi ("belum dicantumkan promotor") bila field kosong.
  Lokasi: alamat + tombol rute (Maps) via `url_launcher` koordinat bila ada.
- CTA beli sticky bawah (`GradientCta`); breadcrumb tidak diadopsi.

Teks baru lewat ARB ID/EN; `Key` dipertahankan.

## Acceptance

- Suite hijau; test parser field baru + fallback kosong ter-cover.
- Shots detail event (3 tab, ada-data & kosong) ter-regenerate dark & light.
- Satu kommit: "Redesign-05 — detail event".
