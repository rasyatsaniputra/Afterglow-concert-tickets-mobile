# 11: Identitas aplikasi & dokumentasi lepas dari template

**What to build:** Build aplikasi membawa identitas Afterglow yang layak demo/berbagi (bukan `com.example.*`), dan README menjelaskan produk, bukan template Flutter.

Konteks temuan audit: rename paket livora→afterglow sudah tuntas, tetapi `applicationId`/`namespace` Android dan bundle ID iOS masih placeholder `com.example.*` dengan TODO bawaan template; release masih menandatangani dengan debug key; README masih boilerplate "A new Flutter project" — kontradiksi dengan GLOSSARY dan citra "client resmi" di spec.

**Blocked by:** None (can start immediately).

**Status:** completed

- [x] Application ID Android + namespace + package MainActivity, dan bundle ID iOS, diseragamkan ke identitas Afterglow non-placeholder (mis. `id.afterglow.mobile` — keputusan akhir dicatat di tiket)
- [x] Build debug tetap jalan di emulator Android setelah perubahan (bukti: satu run sukses) — disubstitusi run di perangkat fisik, lihat catatan penutup
- [x] Konfigurasi signing release: diganti ke signing config nyata ATAU TODO dihapus dengan catatan eksplisit "target demo = debug; rilis Play Store di luar scope" sesuai spec Out of Scope
- [x] README memuat: nama & ringkasan produk, cara menjalankan (dart-define base URL), cara test, struktur modul singkat — tanpa teks template

**Catatan penutup:**

- Keputusan identitas akhir: `id.afterglow.mobile` — dipakai seragam untuk `applicationId` + `namespace` Android, package `MainActivity` (`kotlin/id/afterglow/mobile/`), dan bundle ID iOS `PRODUCT_BUNDLE_IDENTIFIER` (RunnerTests: `id.afterglow.mobile.RunnerTests`). Tidak ada lagi `com.example.*` pada file konfigurasi tracked (di luar teks tiket ini).
- Bukti run: `flutter build apk --debug` sukses; APK debug terpasang dan aplikasi berjalan pada HP fisik Redmi Note 8 Pro (Android 11) — install sukses dan `id.afterglow.mobile/.MainActivity` menjadi aktivitas resumed. Emulator standar di mesin pengerjaan tidak bisa start karena Android Emulator hypervisor driver tidak terinstal, sehingga bukti run diambil dari perangkat fisik sesuai keputusan saat pengerjaan.
- Signing release memakai opsi TODO-diganti-catatan: debug key dipertahankan secara eksplisit untuk target demo, rilis Play Store di luar scope sesuai spec.
