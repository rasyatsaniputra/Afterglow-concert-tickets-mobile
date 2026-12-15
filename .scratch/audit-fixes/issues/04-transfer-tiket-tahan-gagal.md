# 04: Transfer tiket tahan gagal

**What to build:** Transfer Nama pemegang tiket dari layar detail selalu melaporkan hasil yang benar: sukses hanya ditampilkan bila data layar benar-benar konsisten, dan masukan yang ditolak kontrak API diketahui Penonton sebelum dikirim.

Konteks temuan audit: `EticketRepository.transferOwner` mem-parse body respons PATCH sebagai detail tiket penuh — bila backend mengembalikan body parsial atau berbeda bentuk, transfer yang SUKSES di server tampil sebagai error; dan bila parsing lolos sebagian, QR/nama event bisa hilang dari layar. Validasi kontrak `owner_name` (2–100 karakter) tidak ada di sisi klien, hanya trim.

**Blocked by:** None (can start immediately). Catatan: menyentuh layar yang sama dengan tiket 03 — koordinasikan branch, bukan gating.

**Status:** ready-for-agent

- [ ] Setelah PATCH sukses, layar memuat ulang detail lewat `GET /tickets/{code}` (respons PATCH tidak dipercaya sebagai sumber truth layar)
- [ ] Input transfer divalidasi klien dengan batas kontrak API (2–100) memakai pesan l10n; submit diblokir saat tidak valid
- [ ] Penolakan backend tetap menampilkan alasan server bila ada
- [ ] Test lewat seam HTTP: PATCH respons parsial → layar tetap utuh; validasi klien; penolakan 4xx
