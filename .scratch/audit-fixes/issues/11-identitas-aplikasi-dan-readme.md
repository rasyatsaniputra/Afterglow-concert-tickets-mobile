# 11: Identitas aplikasi & dokumentasi lepas dari template

**What to build:** Build aplikasi membawa identitas Afterglow yang layak demo/berbagi (bukan `com.example.*`), dan README menjelaskan produk, bukan template Flutter.

Konteks temuan audit: rename paket livora→afterglow sudah tuntas, tetapi `applicationId`/`namespace` Android dan bundle ID iOS masih placeholder `com.example.*` dengan TODO bawaan template; release masih menandatangani dengan debug key; README masih boilerplate "A new Flutter project" — kontradiksi dengan GLOSSARY dan citra "client resmi" di spec.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [ ] Application ID Android + namespace + package MainActivity, dan bundle ID iOS, diseragamkan ke identitas Afterglow non-placeholder (mis. `id.afterglow.mobile` — keputusan akhir dicatat di tiket)
- [ ] Build debug tetap jalan di emulator Android setelah perubahan (bukti: satu run sukses)
- [ ] Konfigurasi signing release: diganti ke signing config nyata ATAU TODO dihapus dengan catatan eksplisit "target demo = debug; rilis Play Store di luar scope" sesuai spec Out of Scope
- [ ] README memuat: nama & ringkasan produk, cara menjalankan (dart-define base URL), cara test, struktur modul singkat — tanpa teks template
