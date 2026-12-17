# 03: Validasi akhir alur Xendit Sandbox (kriteria selesai)

**What to build:** Kriteria "selesai" fase Sandbox dari sesi grilling
diverifikasi end-to-end di level aplikasi: alur senang — checkout → buka
invoice Xendit (launcher palsu di test) → sinkronisasi status PAID →
kuitansi dengan metode/channel pembayaran tampil — dan alur sedih — invoice
EXPIRED menampilkan state kedaluwarsa. Urutan panggilan end-to-end di test
walkthrough diperbarui mengikuti alur baru, lalu seluruh suite dan analisis
statis dijalankan bersih sebagai gerbang penutup.

**Blocked by:** 01 (Bayar via halaman checkout Xendit di browser), 02 (Status
kedaluwarsa & refund tampil di order aktif).

**Status:** ready-for-agent

- [ ] Alur end-to-end senang terverifikasi: checkout → tap bayar membuka invoice (launcher palsu) → sinkronisasi mengembalikan paid → kuitansi tampil dengan metode/channel pembayaran
- [ ] Alur end-to-end sedih terverifikasi: sinkronisasi mengembalikan expired → state kedaluwarsa tampil dan polling berhenti
- [ ] Test walkthrough (urutan panggilan HTTP) diperbarui untuk skenario Xendit tanpa merusak skenario mock
- [ ] Analisis statis bersih dan seluruh suite test hijau

## Parent

Spec: `docs/spec-afterglow-xendit-sandbox.md`
