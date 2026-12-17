# Afterglow (Soundtix Mobile)

Afterglow adalah client resmi Soundtix untuk Penonton memesan
tiket konser: Sign in dengan email dan kode OTP, menjelajah katalog konser
dan bookmark, checkout dengan voucher, pembayaran Xendit Sandbox lewat
halaman invoice di browser (dengan jalur mock untuk mode dev),
sinkronisasi status, e-tiket ber-QR yang bisa ditransfer, serta riwayat
order dan refund. Aplikasi mendukung tema light/dark mengikuti perangkat
dan dua bahasa (Indonesia sebagai default, English sebagai pilihan di
Profil).

Target saat ini adalah demo di emulator Android — rilis ke Play Store dan
dukungan iOS berada di luar scope (lihat `docs/spec-afterglow-mobile.md`).
Identitas aplikasi yang dipakai di build adalah `id.afterglow.mobile`
(application ID & namespace Android, package `MainActivity`, dan bundle ID
iOS). Build release sengaja masih memakai debug key sesuai target demo
tersebut; signing config nyata baru diperlukan bila rilis Play Store masuk
scope.

## Prasyarat

- Flutter stable dengan Dart sesuai `environment.sdk` di `pubspec.yaml`.
- Emulator Android (atau perangkat Android) untuk menjalankan aplikasi.

## Menjalankan aplikasi

```bash
flutter pub get
flutter run
```

Secara default aplikasi berbicara dengan backend publik
`https://api.afterglow.my.id`. Base URL dikonfigurasi di satu titik
(`lib/core/config/app_config.dart`) dan dapat ditimpa tanpa mengedit kode
lewat `--dart-define`, misalnya untuk backend lokal dari emulator Android:

```bash
flutter run --dart-define=SOUNDTIX_BASE_URL=http://10.0.2.2:3000
```

## Test dan codegen

```bash
flutter analyze
flutter test
```

Test berjalan tanpa jaringan sungguhan: HTTP ditukar di satu seam
(`ApiClient`) dengan adapter palsu, lalu repository, controller, router,
dan widget asli diuji di atasnya (lihat `test/support/`).

Bila model `freezed`/`json_serializable` berubah, regenerasikan outputnya:

```bash
dart run build_runner build
```

Lokalisasi memakai file `.arb` dengan gen-l10n yang aktif lewat
`flutter pub get`/`flutter run` (`generate: true` di `pubspec.yaml`).

## Struktur modul

Kode aplikasi ada di `lib/` dengan pola feature-first — satu folder per
fitur berisi data dan presentation, kode lintas-fitur di `core`:

- `lib/core/` — auth sesi & token, config (base URL), l10n, network
  (API client + interceptor refresh), presentation, router, theme.
- `lib/features/auth/` — Sign in OTP (satu alur untuk Akun baru maupun
  lama) dan Profil Akun.
- `lib/features/catalog/` — katalog event, detail event, organizer,
  bookmark.
- `lib/features/checkout/` — kategori tiket, voucher, checkout order.
- `lib/features/order_active/` — order aktif, bayar via checkout Xendit di
  browser (fallback mock untuk mode dev), sinkronisasi status, dan kuitansi.
- `lib/features/e_ticket/` — daftar/detail e-tiket QR dan transfer.
- `lib/features/history/` — riwayat order, detail & kuitansi, kirim ulang
  e-tiket, dan status refund.

Istilah domain (Sign in, Akun, Penonton, Nama tampilan) didefinisikan di
[`GLOSSARY.md`](GLOSSARY.md); keputusan arsitektur dicatat di `docs/adr/`,
dan kontrak API Soundtix yang menjadi acuan ada di `docs/` (OpenAPI) dan
`docs/spec-afterglow-mobile.md`.
