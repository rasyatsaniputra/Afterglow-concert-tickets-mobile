# 10: Kosakata domain sesuai GLOSSARY (Nama tampilan)

**What to build:** Kode domain memakai istilah yang diputuskan GLOSSARY/ADR — "Nama tampilan" (displayName) sebagai properti model — sementara field wire API tetap `username` seperti yang diizinkan ADR-0001 hanya untuk batas HTTP.

Konteks temuan audit: GLOSSARY secara eksplisit mencantumkan _Avoid_: username, tetapi `UserProfile` menamai propertinya `username` (bukan hanya JsonKey), merembet ke parameter repository, controller, dan logika layar. ADR hanya melegalkan `username` sebagai nama field wire.

**Blocked by:** 01 (Perbaikan kontrak API profil — menyentuh file dan flow yang sama; kerjakan setelah stabil).

**Status:** completed

- [x] Expand–contract kecil: tambah properti `displayName` di model profil dengan pemetaan JSON key `username` (wire tidak berubah), migrasikan pemakai (repository → controller → layar) ke nama baru, lalu hapus properti lama
- [x] Parameter fungsi auth/profil ikut memakai kosakata domain; body request tetap mengirim `username` (verifikasi test seam tidak berubah ekspektasi wire-nya)
- [x] Tidak ada perubahan perilaku user-visible; seluruh test tetap hijau
- [x] Cek lanjutan: penamaan "Akun" dipakai untuk entitas profil (minimal rename tipe/variabel dominan tanpa mengubah kontrak) ATAU keputusan tidak rename dicatat singkat di tiket ini saat ditutup

**Catatan penutup (Akun):** tipe `UserProfile` diganti `AccountProfile` (`user_profile.dart` → `account_profile.dart`) agar entitas profil memakai istilah GLOSSARY "Akun" (bukan User), tanpa mengubah kontrak wire maupun rute. Ekspektasi body test seam (`'username': ...`) sengaja tidak berubah — field wire memang tetap `username`.
