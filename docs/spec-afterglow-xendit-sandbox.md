# Spec — Pembayaran Xendit Sandbox (Afterglow Mobile)

> Spec ini disusun dari sesi grilling pergantian pembayaran ke Xendit Sandbox
> (17 Des 2026).
> Status: **ready-for-agent**

---

## Problem Statement

Pembayaran di aplikasi Afterglow masih memakai jalur **mock-pay** — Penonton
menekan tombol bayar dan pesanan langsung dianggap lunas tanpa melewati
pembayaran sungguhan. Spec modul pembayaran memang menunda eksplisit gateway
nyata ("Payment gateway nyata (Xendit via WebView/hosted checkout)"). Di sisi
lain, kontrak backend Soundtix **sudah dirancang untuk Xendit** — endpoint
webhook invoice Xendit dan sinkronisasi status sudah terdokumentasi — sehingga
aplikasi tinggal tidak mengonsumsi `payment_url` yang justru sudah dikirim
backend di setiap respons checkout dan order aktif.

## Solution

Aktifkan jalur pembayaran **Xendit Sandbox** di sisi mobile: saat backend
mengembalikan `payment_url` absolut (halaman hosted checkout Xendit — Invoice
API dengan QRIS, e-wallet, dan Virtual Account aktif sekaligus), tombol bayar
membuka URL tersebut di **browser eksternal**; status lunas/kedaluwarsa
dikonvergensikan oleh polling sinkronisasi yang sudah ada. Jalur mock-pay
tetap hidup untuk `payment_url` relatif agar development tidak bergantung pada
Xendit. Kunci API Xendit dan konfigurasi webhook ada di backend Soundtix —
tidak pernah menyentuh aplikasi.

## User Stories

1. Sebagai Penonton, saya ingin tombol bayar membuka halaman checkout Xendit (QRIS, e-wallet, Virtual Account) di browser, sehingga saya bisa membayar tiket secara sungguhan, bukan simulasi.
2. Sebagai Penonton, saya ingin kembali ke aplikasi setelah membayar di browser dan melihat status berubah menjadi lunas tanpa melakukan apa pun, sehingga alurnya tidak membingungkan.
3. Sebagai Penonton, saya ingin sisa waktu pembayaran terus berjalan (countdown) saat saya berada di halaman checkout Xendit, sehingga saya tahu berapa lama lagi pesanan saya tertahan.
4. Sebagai Penonton, saya ingin pesanan otomatis dianggap kedaluwarsa ketika waktu bayar habis, sehingga saya tidak menyangka tiket masih ditahan.
5. Sebagai Penonton, saya ingin melihat status kedaluwarsa yang jelas di layar order aktif — bukan pesanan yang menggantung selamanya — sehingga saya bisa mencoba memesan lagi.
6. Sebagai Penonton, saya ingin tetap bisa membatalkan pesanan selama belum lunas, sehingga kuota tiket kembali bila saya berubah pikiran sebelum membayar.
7. Sebagai Penonton, saya ingin melihat status refund yang jelas bila saya membayar pesanan yang sudah kedaluwarsa (late payment), sehingga saya tahu uang saya akan dikembalikan dan tiket tidak terbit.
8. Sebagai Penonton, saya ingin kuitansi pembayaran tetap menampilkan metode dan channel pembayaran sungguhan (mis. QRIS • OVO) setelah lunas via Xendit, sehingga bukti bayar saya sah.
9. Sebagai Penonton, saya ingin diberi pesan yang jelas bila halaman checkout gagal dibuka, sehingga saya tahu pembayaran belum berjalan dan bisa mencoba lagi.
10. Sebagai Penonton, saya ingin tidak ada kunci API atau secret apa pun tersimpan di aplikasi, sehingga keamanan pembayaran sepenuhnya di tangan pemilik platform.
11. Sebagai Pengembang, saya ingin jalur mock-pay tetap tersedia saat backend berjalan dalam mode dev, sehingga saya bisa mengembangkan dan menguji tanpa mengakses akun Xendit.
12. Sebagai Pengembang, saya ingin pemilihan jalur pembayaran ditentukan dari bentuk `payment_url` yang dikirim backend, sehingga aplikasi tidak perlu perubahan kontrak API baru.

## Implementation Decisions

- **Pembagian kerja** (hasil grilling): pemasangan secret key Sandbox Xendit,
  callback token, dan URL webhook di backend Soundtix adalah pekerjaan pemilik
  platform — di luar repo ini. Repo ini murni sisi mobile.
- **Tanpa fase production**: proyek ini sekolah; Sandbox dipakai permanen.
  Tidak ada desain pergantian key production di sisi mobile.
- **Produk Xendit**: Invoice API (hosted checkout) — aplikasi tidak mengintegrasikan
  metode pembayaran satu per satu; semua metode aktif dari satu halaman invoice.
- **Deteksi mode dari bentuk `payment_url`** — tanpa field kontrak baru:
  URL absolut (`http…`, halaman hosted checkout Xendit) → jalur Xendit;
  path relatif (`/payments/mock-pay/…`) → jalur mock-pay yang sudah ada.
- **Pembukaan invoice**: `payment_url` dibuka via `url_launcher` dengan mode
  browser eksternal — tanpa webview in-app, tanpa deep-link kembali; konvergensi
  status murni lewat polling sinkronisasi 10 detik yang sudah berjalan selama
  pesanan pending.
- **Injeksi launcher**: mengikuti pola tombol rute Maps di detail event —
  launcher adalah parameter layar (typedef fungsi `Future<bool> Function(Uri)`),
  produksi memanggil `launchUrl` mode `externalApplication`, test menggantinya
  dengan fake.
- **Gagal buka invoice** → error inline di state `payError` yang sudah ada,
  tanpa navigasi dan tanpa mengubah status pesanan.
- **Status kedaluwarsa**: order aktif kini menangani status `expired` dari
  backend — helper status baru di samping `isPending`/`isPaid`, polling
  berhenti, countdown berhenti, dan layar menampilkan state kedaluwarsa dengan
  label terlokalisasi (mengikuti pola pemetaan status satu titik yang sudah ada,
  termasuk pill varian error).
- **Status refund (Late Payment Path B)**: Penonton yang membayar invoice yang
  sudah kedaluwarsa masuk antrean refund di backend — layar order aktif kini
  menampilkan state `refunded` terlokalisasi, juga menghentikan polling.
- **Kuitansi tidak berubah**: `payment_method`/`payment_channel` tetap
  string bebas dari backend (mis. QRIS, channel e-wallet) dan dirender apa adanya.
- **Tombol dan cancel tidak berubah**: label tombol bayar sama untuk kedua
  jalur; pembatalan saat pending tetap tersedia dan tidak berubah perilakunya.
- **Teks UI baru** (state kedaluwarsa, state refund, gagal buka invoice) masuk
  lewat key ARB — tanpa literal string, konsisten kebijakan l10n.

## Testing Decisions

- Test hanya memverifikasi perilaku eksternal melalui seam publik, bukan detail
  implementasi — test tidak boleh pecah saat refactor internal.
- **Seam tertinggi** (utama): alur widget layar order aktif lewat router penuh
  (`pumpAfterglowApp`) dengan HTTP dipalsukan di satu titik adapter dio —
  memverifikasi: tap bayar dengan `payment_url` absolut memanggil launcher
  terinjeksi (bukan POST mock-pay), state kedaluwarsa tampil dan polling
  berhenti, state refund tampil, dan alur lunas tetap konvergen via sinkronisasi.
- **Seam controller**: `OrderActiveController` lewat adapter HTTP palsu —
  percabangan `pay()` (absolut → launcher; relatif → POST mock-pay), gagal
  launch → `payError` inline, refresh → status terminal `expired`/`refunded`
  menghentikan polling.
- **Prior art**: launcher terinjeksi dari test flow detail event; antrean
  respons terjadwal dari adapter HTTP palsu bersama; fixture order aktif
  yang ada diperluas dengan `payment_url` absolut dan status
  `expired`/`refunded`; urutan panggilan end-to-end di walkthrough diperbarui
  untuk skenario Xendit.
- Launcher asli `url_launcher` tidak pernah dipanggil di host test —
  diganti lewat parameter layar (pola yang sudah mapan).

## Out of Scope

- Semua pekerjaan backend Soundtix: pemasangan secret key Sandbox, callback
  token, konfigurasi URL webhook, pembuatan invoice, dan penanganan Late
  Payment Path B di server — repo pemilik platform.
- Perpindahan ke production / settlement nyata — Sandbox dipakai permanen.
- Webview in-app, deep-link kembali dari browser, dan dukungan iOS.
- Perubahan skema kuitansi, alur admin, atau integrasi metode pembayaran
  per-metode (Direct Payment/VA API) di luar Invoice API.
- Perubahan jalur mock-pay yang sudah berjalan untuk mode dev.

## Further Notes

- Kontrak backend sudah mengenal webhook Xendit (PAID, SETTLED, EXPIRED,
  verifikasi timing-safe `x-callback-token`) dan endpoint sinkronisasi yang
  "memeriksa invoice Xendit secara langsung" — aplikasi hanya mengonsumsi
  status yang sudah dipancarkan kontrak itu.
- Status order yang dikenal kontrak: pending, paid, expired, cancelled,
  refunded — kini seluruhnya punya jalur tampil di aplikasi.
- Kontrak API berdokumen tanpa skema respons terperinci (respons 200 kosong);
  fixture test mobile adalah sumber kebenaran bentuk payload yang dipakai
  aplikasi — fixture diperluas, bukan diganti.
