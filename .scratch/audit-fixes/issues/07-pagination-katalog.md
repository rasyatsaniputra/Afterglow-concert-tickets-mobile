# 07: Katalog dapat di-scroll melewati halaman pertama

**What to build:** Penonton bisa menjangkau seluruh event publik, bukan hanya 50 pertama: menyentuh dasar daftar memuat halaman berikutnya dan menggabungkannya tanpa duplikat.

Konteks temuan audit: repository katalog sudah menerima parameter `offset` dan spesifikasi backend mendukungnya, tetapi controller tidak pernah mengirimnya — event ke-51 dan seterusnya tidak terjangkau dari UI mana pun.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [ ] Controller katalog mengirim `offset` dan menggabungkan halaman berikutnya ke daftar yang sudah tampil (indikator muat per halaman)
- [ ] Ganti filter/pencarian me-reset halaman ke awal; kegagalan halaman tambahan tidak menghancurkan konten yang sudah tampil
- [ ] Perubahan urutan antar halaman tidak menghasilkan kartu duplikat
- [ ] Test: dua halaman fixture → daftar tergabung; reset oleh filter; analyze bersih + test lama hijau
