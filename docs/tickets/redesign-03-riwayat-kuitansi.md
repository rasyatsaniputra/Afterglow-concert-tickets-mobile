# Redesign 03 — Riwayat + Kuitansi + Refund

Status: **belum dimulai**
Edges: diblokir **redesign-01**. Klausul out-of-scope spec branding lama untuk
layar ini DICABUT (bagian-04 Q2). Referensi: `akun-riwayat-01..02.png`,
`tiket-03.png`.

## Tugas

`history_list_screen.dart` (rujukan `akun-riwayat-01.png`):

- Baris kartu: tanggal mono, nama event, `StatusPill` (lunas/pending/refund),
  total magenta; header eyebrow "HUB PENONTON" style.
- Entri menuju kuitansi & refund dipertahankan jalurnya.

`history_detail_screen.dart` — kuitansi (rujukan `akun-riwayat-02.png`):

- Kartu kuitansi berbasis `TicketStubCard` dengan perforasi tengah
  (CustomPainter notch): kop wordmark kecil, baris item, fee layanan 5%,
  total; tombol bagikan di bawah.

`refund_list_screen.dart` (rujukan `akun-riwayat-01.png`):

- Baris refund dengan `StatusPill` per tahap (`RefundStage` pending/
  completed → warning/success dari ThemeExtension).

Semua teks baru lewat ARB ID/EN; `Key` dipertahankan; motion fade/slide ringan.

## Acceptance

- Suite hijau, asersi walkthrough disesuaikan copy baru.
- Shots riwayat, kuitansi, refund ter-regenerate dark & light, lolos review.
- Satu kommit: "Redesign-03 — riwayat + kuitansi + refund".
