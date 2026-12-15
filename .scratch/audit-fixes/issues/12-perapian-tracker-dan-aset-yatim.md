# 12: Perapian tracker & aset yatim

**What to build:** Status tiket lama mencerminkan kenyataan, kamus teks UI hanya berisi key yang dikonsumsi, dan struktur folder modul tidak lagi menjanjikan modul yang tidak ada — repo rapi untuk dikerjakan tiket-tiket audit lainnya.

Konteks temuan audit: tiket branding-01..03 di docs masih berstatus "ready-for-agent" padahal sudah dikerjakan (commit `90b5f19`, `7ddc926`, `6e65507`) dan edge blokir 01→02/03 sudah dilewati; sepuluh key ARB tanpa pemakai (lima `healthCheck*` peninggalan halaman smoke yang dihapus, `checkoutEventLabel`, `checkoutQty`, `checkoutMaxPerOrder`, `ticketDetailEvent`, `ticketDetailCategory`); folder `lib/features/payment/` kosong (`.gitkeep`) sementara modul pembayaran nyata hidup di `order_active` — berbeda dari peta arsitektur di spec.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [ ] docs/tickets/branding-01..03 ditandai selesai dengan rujukan commit; edge blocking diperbarui sesuai kenyataan
- [ ] Key ARB yatim dihapus dari app_id/app_en lalu kode gen-l10n diregenerasi; tidak ada key tanpa konsumen yang tersisa
- [ ] Keputusan folder payment dibuat dan dilaksanakan: `.gitkeep` hilang dengan cara dipindahkan (modul order aktif menaungi pembayaran, spec diperbarui satu baris) ATAU diisi kerangka modulnya — salah satu, bukan dibiarkan kosong
- [ ] analyze bersih + seluruh test suite hijau setelah pembersihan
