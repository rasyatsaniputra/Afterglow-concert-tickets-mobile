# Branding 03 — Sentuhan token pada riwayat & order aktif

Status: **selesai** — commit `6e65507`; riwayat/kuitansi/detail order & order
aktif memakai token (surface container + border halus, Lunas beraksen success
dari ThemeExtension, batal/kedaluwarsa beraksen error dari ColorScheme);
analyze bersih + 224 test lulus.
Edges: **diblokir oleh** branding-01 — edge sudah dilewati (branding-01 selesai
di `90b5f19`).

## Tugas

Pastikan layar yang belum disentuh sesi komponen memakai token baru secara
konsisten — tanpa mengubah alur maupun data:

- Riwayat, kuitansi, dan detail order: kartu memakai surface container +
  border halus; status "Lunas" beraksen success dari ThemeExtension; status
  batal/ditolak beraksen error.
- Order aktif: deadline dan status memakai warna semantic yang tepat.

## Acceptance

- Kedua layar konsisten di dark dan light.
- Flow test riwayat/order aktif tetap hijau tanpa penyesuaian alur.
