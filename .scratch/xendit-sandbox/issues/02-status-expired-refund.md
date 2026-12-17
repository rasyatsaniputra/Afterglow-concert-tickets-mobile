# 02: Status kedaluwarsa & refund tampil di order aktif

**What to build:** Layar order aktif kini menangani dua status terminal dari
backend yang selama ini tanpa jalur tampil. Status `expired` (waktu bayar
habis / invoice EXPIRED) menampilkan state kedaluwarsa terlokalisasi dengan
pill varian error melalui pemetaan status satu titik; polling dan countdown
berhenti. Status `refunded` (hasil Late Payment Path B — Penonton membayar
invoice yang sudah kedaluwarsa dan uangnya masuk antrean refund) menampilkan
state refund terlokalisasi, juga menghentikan polling. Kedua status datang
dari alur sinkronisasi/polling yang sudah ada tanpa perubahan kontrak.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [ ] Refresh/sinkronisasi yang mengembalikan status `expired` menampilkan state kedaluwarsa terlokalisasi (label + pill varian error via pemetaan status satu titik), bukan string mentah server
- [ ] Refresh/sinkronisasi yang mengembalikan status `refunded` menampilkan state refund terlokalisasi
- [ ] Polling berhenti pada kedua status terminal (tidak ada sync-payment lagi setelah status tercapai); countdown tidak lagi berjalan pada status non-pending
- [ ] Helper status di samping pending/paid diperluas untuk kedua status; status tak dikenal tetap berperilaku seperti sekarang (label terlokalisasi netral)
- [ ] Test controller + alur widget membuktikan kedua state; fixture diperluas dengan status `expired` dan `refunded`
- [ ] Teks UI baru lewat key ARB (ID + EN), tanpa literal string

## Parent

Spec: `docs/spec-afterglow-xendit-sandbox.md`
