# 06: Checkout tidak pernah "sukses" dengan data kosong

**What to build:** Setelah menekan Beli Tiket, Penonton hanya melihat layar sukses bila backend benar-benar menerbitkan pesanan; bentuk respons yang menyimpang tampil sebagai kesalahan, bukan pesanan berkode kosong.

Konteks temuan audit: model `CheckoutOrder` memakai `@Default('')` untuk `order_code` dan `@Default(0)` untuk seluruh angka — bila backend menamai ulang field atau respons tidak sesuai, checkout "berhasil" dengan kode kosong; layar sukses menampilkan kode kosong, dan modul order aktif ikut terseret memanggil `/orders/` dengan segmen path kosong (salah endpoint, senyap). Field nominal (`diskon_amount`, `final_amount`, dst) juga tidak ada padanannya di dokumen kontrak respons mana pun — keputusan `@Default` mengubah kegagalan kontrak jadi tampilan Rp0.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [ ] Order tanpa kode valid (hilang/kosong) dilaporkan sebagai kegagalan server dengan pesan yang ada, bukan layar sukses kosong
- [ ] Layar sukses tidak menampilkan kombinasi membingungkan (mis. total 0 padahal perhitungan lokal non-nominal) — angka yang tak terbaca dari respons ditandai, bukan dinolkan diam-diam
- [ ] Modul order aktif tidak melacak endpoint dengan segmen kode kosong akibat order cacat (guard di sumbernya, bukan hanya di pemanggil)
- [ ] Test seam HTTP: respons tanpa `order_code`, respons `order_code: ''`, respons nominal lengkap — ketiganya berperilaku benar
