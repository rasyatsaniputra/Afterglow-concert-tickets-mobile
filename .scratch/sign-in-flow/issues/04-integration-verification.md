# 04: Verifikasi integrasi & pembersihan jejak lama

**What to build:** Seluruh aplikasi terverifikasi sebagai satu alur Sign in yang koheren: perjalanan dari Sign in hingga pemesanan tiket bisa dimainkan utuh, dan tidak ada lagi sisa alur register/login lama yang membingungkan.

**Blocked by:** 02: Lengkapi Nama tampilan di Profil; 03: Ketahanan Sign in & sesi

**Status:** done

- [x] Walkthrough Sign in → Home → Profil → pemesanan tiket hijau (status aktif) dalam tema terang dan gelap.
- [x] Tidak ada referensi tersisa ke alur, rute, maupun identitas register/login lama di kode, test, dan dokumentasi.
- [x] Seluruh test suite lolos tanpa test lama yang dihapus atau dilewati.

**Catatan dari 01:** `login_flow_test.dart` dan `register_flow_test.dart` tidak
dihapus — kasusnya dimigrasikan (tanpa ada yang dilewati) ke
`sign_in_session_test.dart`, `sign_in_otp_test.dart`, dan
`sign_in_flow_test.dart`, karena nama file lama menyebut alur yang sudah tidak
ada. Periksa kembali kesetaraan kasus saat tiket ini dikerjakan.
- [x] Dokumentasi spek, ADR, dan glossary konsisten satu sama lain serta dengan alur Sign in yang dikirimkan.

**Catatan:** kasus `login_flow_test.dart` dan `register_flow_test.dart` dimigrasikan ke `sign_in_session_test.dart`, `sign_in_otp_test.dart`, dan `sign_in_flow_test.dart` tanpa kasus yang dilewati; kasus register khusus (form nama dengan batas minimal, "tautan pendaftaran", "pintu masuk sementara") sudah tidak berlaku karena alur register/login lama dihapus. Karena tidak boleh ada referensi ke alur, rute, maupun identitas register/login lama di kode maupun test, juga dibersihkan: literal rute lama (`/login`, `/login/verify`, `/register`, `/register/verify`) beserta tesnya, asersi negatif `Daftar`/`Daftar Akun`/`sudah terdaftar`, dan nilai token `access-login`/`refresh-login` (diganti `access-1`/`refresh-1`). Payload 409 pada tes "gagal API 409" diganti nilai netral (`konflik`) karena payload lama ("email sudah ada") adalah jejak identitas lama. Test tetap menegaskan pesan generik untuk kegagalan 409 dan tidak ada layar Verifikasi OTP. Walkthrough (`test/walkthrough_test.dart`) kini melewati Sign in → Home → Profil (nama & email dari `GET /users/me`) → pemesanan tiket hijau (status aktif pada daftar tiket) di tema light dan dark; `docs/soundtix-api-concert-ticket-platform.json` kehilangan path `/register`, `/verify/register`, `/login`, `/verify/login` dan frasa "login atau registrasi akun baru".
