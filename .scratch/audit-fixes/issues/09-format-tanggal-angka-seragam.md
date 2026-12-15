# 09: Format tanggal & angka seragam lintas layar

**What to build:** Satu event yang sama terlihat dengan tanggal dan angka yang sama di katalog, detail, kuitansi, dan refund; pemisah desimal mengikuti pilihan bahasa secara konsisten.

Konteks temuan audit: kartu katalog memakai skeleton tanggal bulan-numerik sementara layar lain memakai bulan-penuh; kartu statistik katalog memformat separator angka mengikuti bahasa UI sementara harga rupiah di sebelahnya pin locale Indonesia (campur di mode EN); rentang tanggal di detail event menampilkan akhir sebagai jam-saja meski berakhir di hari berbeda; penggabungan metode·channel pembayaran di order aktif memakai separator literal sementara history memakai key l10n untuk data yang sama.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [ ] Satu keputusan skeleton tanggal untuk daftar vs detail, diterapkan konsisten (tanggal penuh untuk akhir rentang bila beda hari; jam-saja hanya bila hari sama)
- [ ] Satu keputusan separator angka lintas layar dalam mode EN (statistik vs rupiah tidak lagi bertabrakan)
- [ ] Penggabungan metode/channel pembayaran memakai satu key l10n di semua layar yang menampilkannya
- [ ] Verifikasi visual via screenshot integration test yang sudah ada (ID + EN, light + dark); analyze bersih + test lama hijau
