# Redesign 04 — Checkout + Sukses + Order Aktif

Status: **belum dimulai**
Edges: diblokir **redesign-01**. Referensi: `checkout-01..02.png`.

## Tugas

`checkout_screen.dart` (rujukan `checkout-01.png`):

- Eyebrow mono + judul display; stepper qty & voucher dipertahankan
  perilakunya, dibungkus bahasa visual stub (EyebrowLabel, StatusPill).
- Total bayar menonjol sebelum CTA (user story 18 spec branding);
  `GradientCta` tetap.

`checkout_success_screen.dart` (rujukan `tiket-01.png`):

- Konfirmasi singkat (check + status) → CTA "Lihat Tiket" ke detail tiket;
  QR penuh tidak dirender di layar ini.

`order_active_screen.dart` (rujukan `checkout-01..02.png`):

- `payment_expires_at` jadi **countdown tick-per-detik mono** ala web
  (15:00.00): aksen warning, merah saat <5 menit (Q24). Polling 10s status
  pembayaran tidak berubah.
- Banner kartu stub: pill status + "Lanjut Bayar" (gradien) / "Batalkan"
  (text-button, dialog konfirmasi tetap).

Teks baru lewat ARB ID/EN; `Key` dipertahankan (termasuk
`orderActivePayButton`).

## Acceptance

- Suite hijau; test countdown baru (fake clock) ter-cover.
- Shots checkout, sukses, order aktif ter-regenerate dark & light, lolos review.
- Satu kommit: "Redesign-04 — checkout + order aktif".
