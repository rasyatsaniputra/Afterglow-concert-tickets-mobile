# 04: Verifikasi integrasi & pembersihan jejak lama

**What to build:** Seluruh aplikasi terverifikasi sebagai satu alur Sign in yang koheren: perjalanan dari Sign in hingga pemesanan tiket bisa dimainkan utuh, dan tidak ada lagi sisa alur register/login lama yang membingungkan.

**Blocked by:** 02: Lengkapi Nama tampilan di Profil; 03: Ketahanan Sign in & sesi

**Status:** ready-for-agent

- [ ] Walkthrough Sign in → Home → Profil → pemesanan tiket hijau dalam tema terang dan gelap.
- [ ] Tidak ada referensi tersisa ke alur, rute, maupun identitas register/login lama di kode, test, dan dokumentasi.
- [ ] Seluruh test suite lolos tanpa test lama yang dihapus atau dilewati.

**Catatan dari 01:** `login_flow_test.dart` dan `register_flow_test.dart` tidak
dihapus — kasusnya dimigrasikan (tanpa ada yang dilewati) ke
`sign_in_session_test.dart`, `sign_in_otp_test.dart`, dan
`sign_in_flow_test.dart`, karena nama file lama menyebut alur yang sudah tidak
ada. Periksa kembali kesetaraan kasus saat tiket ini dikerjakan.
- [ ] Dokumentasi spek, ADR, dan glossary konsisten satu sama lain serta dengan alur Sign in yang dikirimkan.
