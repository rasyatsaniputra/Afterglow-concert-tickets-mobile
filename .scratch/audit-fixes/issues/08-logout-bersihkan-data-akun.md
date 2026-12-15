# 08: Logout membersihkan data akun sebelumnya

**What to build:** Setelah Sign out — terutama lalu Sign in dengan Akun lain di perangkat yang sama — tidak ada satu frame pun data Penonton sebelumnya yang tertinggal di layar.

Konteks temuan audit: hanya BookmarkStore yang mendengarkan akhir sesi; provider daftar e-tiket, riwayat, order aktif, refund, dan profil menyimpan hasil akun lama sampai di-fetch ulang, sehingga pengguna berikutnya bisa melihat sekilas (atau lebih lama, saat jaringan lambat) tiket dan order milik orang lain.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [ ] Akhir sesi mengosongkan/invalidate seluruh provider berisi data per-Akun (tiket, riwayat, order aktif, refund, profil) — pola mengikuti listen sesi yang sudah dipakai BookmarkStore
- [ ] Sign in Akun B lalu membuka tab mana pun tidak pernah menampilkan data Akun B terhadap cache Akun A
- [ ] Data publik (katalog, stats) tidak perlu dibersihkan — keputusan ini dicatat singkat di kode
- [ ] Widget test alur: Sign in A → muat tiket/riwayat → logout → Sign in B → tab Tiket & Riwayat langsung loading/kosong, bukan data A
