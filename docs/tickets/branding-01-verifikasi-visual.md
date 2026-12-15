# Branding 01 — Verifikasi visual emulator (dark + light)

Status: **selesai** — commit `90b5f19` (verifikasi visual dark + light di
perangkat nyata lewat integration test dengan screenshot per tema; perbaikan
cacat data yang ditemukan); analyze bersih + 224 test lulus.
Edges: tidak diblokir tiket apa pun; **memblokir** branding-02 dan branding-03
— edge sudah dilewati (branding-02 selesai di `7ddc926`, branding-03 selesai
di `6e65507`).

## Tugas

Jalankan aplikasi di emulator Android dan telusuri seluruh alur Penonton di
dua mode tema: Sign in → katalog → detail event → checkout (voucher) →
pembayaran → e-tiket → riwayat. Periksa:

- Splash menampilkan wordmark Afterglow final (warna mengikuti tema).
- Launcher icon terpasang mark final (cek adaptive icon di launcher).
- Kartu katalog: badge genre di atas poster, harga magenta, CTA gradien.
- Sold-out: badge di poster, CTA hilang.
- CTA gradien di checkout; label "Beli Tiket" konsisten ID/EN.
- E-tiket: kartu ber-notch, wordmark, QR di panel putih, notches tak menampakkan jahitan.
- Light mode: kartu putih di atas Light BG, teks Light Text, magenta tidak pernah jadi teks isi.

Perbaiki cacat visual yang ditemukan (kecil) atau cat sebagai tiket lanjutan.

## Acceptance

- Seluruh alur berjalan mulus di dark dan light tanpa cacat visual yang
  mengganggu, atau cacat tersebut tercatat sebagai tiket lanjutan.
