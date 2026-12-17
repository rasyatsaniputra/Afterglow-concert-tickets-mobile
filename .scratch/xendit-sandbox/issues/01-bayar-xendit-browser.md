# 01: Bayar via halaman checkout Xendit di browser

**What to build:** Penonton dengan pesanan pending yang `payment_url`-nya
berupa URL absolut (halaman hosted checkout Xendit dari Invoice API) menekan
tombol bayar dan halaman checkout terbuka di browser eksternal — tanpa webview,
tanpa deep-link kembali. Setelah kembali ke aplikasi, polling sinkronisasi 10
detik yang sudah berjalan mengangkat status lunas secara otomatis. Pesanan
dengan `payment_url` relatif tetap mengikuti jalur mock-pay yang sudah ada,
sehingga development tidak bergantung pada Xendit. Bila halaman gagal dibuka,
muncul pesan error inline tanpa mengubah status pesanan. Mode pembayaran
ditentukan murni dari bentuk `payment_url` — tanpa field kontrak API baru.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [ ] Tap tombol bayar pada pesanan dengan `payment_url` absolut memanggil launcher browser eksternal (terinjeksi, pola launcher detail event) dan **tidak** mengirim POST mock-pay
- [ ] Tap tombol bayar pada pesanan dengan `payment_url` relatif tetap menjalankan jalur mock-pay seperti sekarang (test lama tetap hijau)
- [ ] Launcher yang melaporkan kegagalan menghasilkan pesan error inline di area error bayar yang sudah ada, status pesanan tidak berubah
- [ ] Test alur widget (router penuh, adapter HTTP palsu) membuktikan skenario Xendit; fixture order aktif diperluas dengan `payment_url` absolut
- [ ] Tidak ada literal string baru — teks error lewat key ARB

## Parent

Spec: `docs/spec-afterglow-xendit-sandbox.md`
