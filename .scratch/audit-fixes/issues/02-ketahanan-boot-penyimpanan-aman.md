# 02: Ketahanan boot & penyimpanan aman

**What to build:** Aplikasi selalu berhasil dibuka meskipun penyimpanan aman bermasalah (kasus nyata: keystore Android korup melempar exception saat read), dan sesi tidak pernah tersimpan setengah.

Konteks temuan audit: `main()` await `restore()` bahasa tanpa try/catch — satu-satunya jalur pra-`runApp` yang tidak dijaga, padahal `SessionController._readSession` sudah menjaga pola yang sama. Selain itu `SecureTokenStore.save` menulis dua key tanpa jaminan: kegagalan di penulisan kedua meninggalkan access token tanpa refresh token → splash menganggap ada sesi, tetapi auto-refresh mustahil (sesi mati suri).

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [ ] Restore bahasa dibungkus: kegagalan read → fallback default Indonesia, aplikasi tetap jalan (bukan crash sebelum `runApp`)
- [ ] Penyimpanan pasangan token tidak menyisakan sesi tanpa refresh token (urutan tulis dan/atau rollback; baca sesi memperlakukan pasangan tidak lengkap sebagai tanpa sesi)
- [ ] Test: adapter/store yang melempar exception saat restore & saat write parsial; alur normal tidak berubah (224 test lama tetap hijau)
