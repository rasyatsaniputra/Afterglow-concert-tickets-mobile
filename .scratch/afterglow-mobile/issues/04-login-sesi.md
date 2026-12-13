# 04: Sign in + OTP + sesi persist + auto-refresh

**What to build:** Penonton menyelesaikan Sign in dengan verifikasi OTP. Sesi
tersimpan aman sehingga membuka ulang aplikasi tidak perlu mengulang OTP; access
token diperbarui otomatis saat kedaluwarsa tanpa mengganggu Penonton. Aplikasi
membuka Home bila sesi aktif, atau layar Sign in bila tidak. Ini mengikat
interseptor auto-refresh dari tiket 02 ke data sesi nyata.

> Tiket ini dahulu berjudul "Login + OTP + sesi persist + auto-refresh" dan
> menyebut password serta layar login. Lihat `docs/adr/0001-single-sign-in-flow.md`.

**Blocked by:** 03 (Sign in — permintaan & verifikasi OTP).

**Status:** done (disatukan ke alur Sign in)

- [x] Sign in + verifikasi OTP berfungsi end-to-end
- [x] Sesi persist: restart aplikasi tetap Sign in
- [x] Token refresh otomatis saat kedaluwarsa tanpa interupsi Penonton
- [x] Redirect pembuka: sesi aktif → Home; tanpa sesi → Sign in
- [x] Logout belum ada di tiket ini (tiket 05)
- [x] Test alur Sign in (sukses, OTP salah, sesi persist) lewat seam HTTP
