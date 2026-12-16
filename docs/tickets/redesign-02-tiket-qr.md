# Redesign 02 — Daftar Tiket + Detail QR

Status: **belum dimulai**
Edges: diblokir **redesign-01**; tidak memblokir tiket lain (urutan Q8).
Referensi: `tiket-01..04.png`.

## Tugas

`ticket_list_screen.dart` (rujukan `tiket-01.png`):

- `TabBar` 3 segmen: Siap Masuk (active) / Sudah Dipindai (used) /
  Dibatalkan (cancelled + refunded digabung).
- Kartu pass full-width berbasis `TicketStubCard`: gambar event, `StatusPill`
  (success/used/cancelled dari ThemeExtension), kode e-tiket mono, tombol
  "Tampilkan QR" utama + Transfer/Kuitansi sebagai aksi sekunder.
- Empty state per segmen memakai pola `placeholder_screen` yang sudah di-
  restyle (eyebrow + judul display).

`ticket_detail_screen.dart` (rujukan `tiket-02..04.png`):

- Rakit ulang memakai `TicketStubCard` terpusat (perilaku notch/QR/transfer
  tidak berubah; `_NotchCircle` privat dihapus setelah dipindah).
- QR tetap panel putih ber-border di sisi depan — TANPA indikator rotasi
  15s (QR statis; klaim rotasi ditolak, Q23). Hint statis sesuai ARB.
- Eyebrow mono + watermark cap dekoratif (AGW-xxxx) di stub, `excludeSemantics`.
- `FLAG_SECURE` tetap; `Key` dipertahankan.

## Acceptance

- Suite hijau; walkthrough segmen 3-tab ter-cover di `test/walkthrough_test.dart`.
- Shots daftar + detail tiket ter-regenerate dark & light, lolos review.
- Satu kommit: "Redesign-02 — tiket + QR".
