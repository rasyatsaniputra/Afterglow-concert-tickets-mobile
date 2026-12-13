# 01: Sign in terpadu — email + nama opsional → OTP → Home

**What to build:** Penonton cukup melalui satu alur Sign in untuk memulai sesi: mengisi alamat email dan Nama tampilan (opsional), menerima kode OTP lewat email, memasukkan kode, lalu tiba di Home dengan Akun aktif. Tidak ada lagi langkah "daftar" maupun "login" terpisah.

**Blocked by:** None (can start immediately)

**Status:** done

- [x] Satu layar Sign in menampilkan kolom alamat email dan Nama tampilan Penonton yang opsional; layar register dan login lama beserta rutenya tidak lagi tersedia.
- [x] Email valid + nama terisi menghasilkan satu permintaan OTP yang membawa keduanya; bila nama dikosongkan, permintaan hanya membawa email.
- [x] Memasukkan kode OTP yang benar menyimpan kredensial, menandai sesi aktif, dan mengarahkan Penonton ke Home.
- [x] Membuka aplikasi tanpa sesi aktif mengarah ke layar Sign in.
- [x] Kontrak data dan state alur OTP disatukan menjadi satu bentuk untuk Sign in.
- [x] Seluruh kegagalan API diterjemahkan lewat pesan error generik; tidak ada perlakuan khusus untuk status 409.
- [x] Test alur Sign in hijau lewat seam HTTP yang sudah ada (router dan widget asli di atas adapter HTTP palsu).
- [x] Dokumen spek dan tiket lama yang masih menyebut password serta dua alur dikoreksi; keputusan arsitektur dicatat sebagai ADR dan glossary diperbarui sesuai istilah Sign in, Akun, dan Nama tampilan.

**Keputusan:** lihat `docs/adr/0001-single-sign-in-flow.md`. Di UI/Domain, kolom opsional itu disebut **Nama tampilan** (sesuai `GLOSSARY.md`); di wire API Soundtix tetap bernama `username`.
