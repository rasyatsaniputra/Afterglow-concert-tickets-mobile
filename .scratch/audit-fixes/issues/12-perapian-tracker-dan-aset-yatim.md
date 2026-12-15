# 12: Perapian tracker & aset yatim

**What to build:** Status tiket lama mencerminkan kenyataan, kamus teks UI hanya berisi key yang dikonsumsi, dan struktur folder modul tidak lagi menjanjikan modul yang tidak ada — repo rapi untuk dikerjakan tiket-tiket audit lainnya.

Konteks temuan audit: tiket branding-01..03 di docs masih berstatus "ready-for-agent" padahal sudah dikerjakan (commit `90b5f19`, `7ddc926`, `6e65507`) dan edge blokir 01→02/03 sudah dilewati; sepuluh key ARB tanpa pemakai (lima `healthCheck*` peninggalan halaman smoke yang dihapus, `checkoutEventLabel`, `checkoutQty`, `checkoutMaxPerOrder`, `ticketDetailEvent`, `ticketDetailCategory`); folder `lib/features/payment/` kosong (`.gitkeep`) sementara modul pembayaran nyata hidup di `order_active` — berbeda dari peta arsitektur di spec.

**Blocked by:** None (can start immediately).

**Status:** completed

- [x] docs/tickets/branding-01..03 ditandai selesai dengan rujukan commit; edge blocking diperbarui sesuai kenyataan
- [x] Key ARB yatim dihapus dari app_id/app_en lalu kode gen-l10n diregenerasi; tidak ada key tanpa konsumen yang tersisa
- [x] Keputusan folder payment dibuat dan dilaksanakan: `.gitkeep` hilang dengan cara dipindahkan (modul order aktif menaungi pembayaran, spec diperbarui satu baris) ATAU diisi kerangka modulnya — salah satu, bukan dibiarkan kosong
- [x] analyze bersih + seluruh test suite hijau setelah pembersihan

**Catatan penutup:**

- Branding-01 ditandai selesai dengan rujukan commit `90b5f19`, branding-02 `7ddc926`, branding-03 `6e65507` (status branding-03 sebelumnya sudah selesai tanpa rujukan commit); baris Edges ketiga tiket kini mencatat edge 01→02/03 sudah dilewati.
- Key ARB yang dihapus dari kedua ARB berjumlah 12 per berkas (234→222 key), bukan 10: audit ulang seluruh key menemukan dua yatim tambahan di luar daftar issue, `checkoutVoucherApplying` dan `checkoutItemQty` (keduanya tanpa pemakai di `lib/`), ikut dihapus agar tak ada key tanpa konsumen tersisa; berkas generated diregenerasi via `flutter gen-l10n` dan audit ketat `l10n.<key>` atas `lib/` sesudahnya bersih.
- Keputusan folder payment memakai jalur hapus: `lib/features/payment/.gitkeep` dan folder kosongnya dihapus, pembayaran (mock-pay, sinkronisasi status, kuitansi) tetap hidup di `order_active` sesuai kode nyata dan README, dan peta folder di spec (`docs/spec-afterglow-mobile.md:106`) diperbarui satu baris.
- Verifikasi: `flutter analyze` bersih (No issues found) dan `flutter test` hijau — 283 test lulus.
