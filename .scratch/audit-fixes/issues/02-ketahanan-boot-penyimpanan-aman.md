# 02: Ketahanan boot & penyimpanan aman

**What to build:** Aplikasi selalu berhasil dibuka meskipun penyimpanan aman bermasalah (kasus nyata: keystore Android korup melempar exception saat read), dan sesi tidak pernah tersimpan setengah.

Konteks temuan audit: `main()` await `restore()` bahasa tanpa try/catch — satu-satunya jalur pra-`runApp` yang tidak dijaga, padahal `SessionController._readSession` sudah menjaga pola yang sama. Selain itu `SecureTokenStore.save` menulis dua key tanpa jaminan: kegagalan di penulisan kedua meninggalkan access token tanpa refresh token → splash menganggap ada sesi, tetapi auto-refresh mustahil (sesi mati suri).

**Blocked by:** None (can start immediately).

**Status:** done

- [x] Restore bahasa dibungkus: kegagalan read → fallback default Indonesia, aplikasi tetap jalan (bukan crash sebelum `runApp`) — guard di `LocaleController.restore()`, berlaku untuk seluruh pemanggil (main.dart + test harness)
- [x] Penyimpanan pasangan token tidak menyisakan sesi tanpa refresh token (urutan tulis dan/atau rollback; baca sesi memperlakukan pasangan tidak lengkap sebagai tanpa sesi) — `SecureTokenStore.save` tulis refresh→access + rollback clear; `SessionController._readSession` butuh pasangan lengkap
- [x] Test: adapter/store yang melempar exception saat restore & saat write parsial; alur normal tidak berubah (224 test lama tetap hijau) — `fake_secure_storage.dart`, `secure_token_store_test.dart`, `session_controller_test.dart`, splash boot test; fixture access-only disesuaikan ke pasangan lengkap (perilaku kontrak baru)
