# Spec — Branding & Color Scheme Final Afterglow

> Spec ini disusun dari sesi interview grilling bagian 02 (color scheme) dan
> bagian 03 (komponen mockup), lihat `docs/grilling/bagian-02-color-scheme.md`
> dan `docs/grilling/bagian-03-komponen.md`.
> Status: **ready-for-agent**

---

## Problem Statement

Aplikasi Afterglow sudah fungsional secara end-to-end — Sign in, katalog,
checkout, pembayaran, e-tiket, riwayat — tetapi identitas visualnya belum ada:
warna masih palet placeholder (ungu), splash menampilkan wordmark teks generik,
launcher icon placeholder, dan komponen-komponennya belum mencerminkan desain
referensi "Afterglow Concert Tickets" yang sudah ditetapkan user. Penonton tidak
melihat brand yang konsisten dengan nama aplikasinya sendiri.

## Solution

Instalasi color scheme final dari color scheme referensi — atmosfer gelap
"afterglow" sebagai default desain dengan fallback terang — beserta aset
branding final dari user (wordmark + icon mark), lalu adopsi komponen-komponen
kunci dari mockup referensi: kartu katalog dengan badge di atas poster dan CTA
beli langsung, tombol CTA gradien khusus aksi pembelian, dan e-tiket bergaya
tiket fisik dengan QR yang tetap fungsional. Semua warna mengalir dari satu
titik tema dan mengikuti bahasa aktif (ID/EN).

## User Stories

1. Sebagai Penonton, saya ingin aplikasi tampil dalam atmosfer gelap dengan latar Void Black dan aksen magenta, sehingga aplikasi terasa seperti energi panggung konser.
2. Sebagai Penonton, saya ingin aplikasi mengikuti pengaturan tema perangkat saya (desain dark-first, tersedia light), sehingga nyaman dibaca di kondisi cahaya apa pun.
3. Sebagai Penonton, saya ingin aksi beli berupa tombol gradien magenta dengan label putih tebal "Beli Tiket", sehingga tombol utama langsung terlihat dan jelas fungsinya.
4. Sebagai Penonton, saya ingin harga tiket disorot warna magenta pada kartu, sehingga faktor penentu beli langsung terbaca.
5. Sebagai Penonton, saya ingin kategori/genre event tampil sebagai badge di atas poster, sehingga saya bisa memilah konser sekilas tanpa masuk detail.
6. Sebagai Penonton, saya ingin event yang sold-out menampilkan badge "Tiket habis" menggantikan tombol beli, sehingga saya tidak mencoba membeli tiket yang buntu.
7. Sebagai Penonton, saya ingin menekan tombol beli di kartu langsung membuka checkout, sehingga saya bisa membeli tanpa mampir ke halaman detail.
8. Sebagai Penonton, saya ingin menekan kartu di luar tombol tetap membuka detail event, sehingga informasi lengkap tidak hilang dari jangkauan.
9. Sebagai Penonton, saya ingin splash screen menampilkan wordmark Afterglow asli, sehingga identitas brand hadir sejak detik pertama.
10. Sebagai Penonton, saya ingin launcher icon berisi mark Afterglow final, sehingga aplikasi terlihat asli di home screen perangkat saya.
11. Sebagai Penonton, saya ingin e-tiket tampil seperti tiket fisik — kartu ber-notch dengan wordmark dan info event, sehingga momen memiliki tiket terasa khusus.
12. Sebagai Penonton, saya ingin QR tetap berada di panel putih yang mudah dipindai, sehingga pemeriksaan tiket di gerbang tidak gagal karena gaya tampilan.
13. Sebagai Penonton, saya ingin semua label — termasuk label CTA — mengikuti bahasa aktif (Indonesia/English), sehingga aplikasi tetap bilingual tanpa teks terkunci.
14. Sebagai Penonton, saya ingin warna merek tidak pernah dipakai sebagai teks isi di permukaan terang, sehingga tidak ada teks yang sulit dibaca.
15. Sebagai Penonton, saya ingin pesan error transfer hanya muncul sekali di sheet transfer, sehingga tidak ada pesan ganda yang membingungkan.
16. Sebagai Penonton, saya ingin daftar event tersimpan memakai kartu yang sama dengan aksi hapus yang tetap ada, sehingga pengelolaan bookmark terasa konsisten.
17. Sebagai Penonton, saya ingin kartu katalog tetap menampilkan tanggal dan venue dengan ikon, sehingga info kunci terbaca sekilas.
18. Sebagai Penonton, saya ingin total bayar di checkout tetap menonjol sebelum saya menekan beli, sehingga saya tahu persis nilai pesanan saya.

## Implementation Decisions

- Semua warna aplikasi mengalir dari satu titik tema; palet final dipakai
  verbatim dari referensi dan dipetakan ke role Material yang diisi eksplisit
  untuk kedua brightness — pola `fromSeed` digugurkan karena regenerasi tonal
  membuang surface Void Black/Dark Plum.
- Pemetaan utama: Electric Magenta = primary, Deep Magenta = secondary,
  Void Black = surface (dark) & inverseSurface (light), Dark Plum =
  surfaceContainer, Soft White = onSurface, Muted Gray = onSurfaceVariant;
  light mode dicerminkan dengan Light BG/Card/Text/Muted.
- Kebijakan kontras: warna tidak diubah demi AA — perannya yang dibatasi.
  Magenta tidak pernah menjadi teks isi di permukaan terang; label CTA putih
  tebal 16 agar lolos AA-large di atas magenta.
- ColorScheme tidak memiliki role success/warning — keduanya ditempatkan pada
  ThemeExtension agar disiplin "ambil warna dari tema" tetap berlaku; role gap
  lain (error, outline, surface pressed, disabled 38%) diturunkan dari keluarga
  plum dan disetujui per-role.
- Mode default: aplikasi mengikuti setting sistem (MaterialApp tanpa themeMode
  eksplisit) dengan desain dark-first.
- Wordmark: sumber putih-di-atas-hitam dari user dikonversi luminance→alpha
  oleh skrip generator menjadi putih-di-atas-transparan; runtime mewarnainya
  per tema (BlendMode.srcIn) mengikuti onSurface — Soft White di dark, Light
  Text di light.
- Icon mark: dirender 1:1 dari SVG final (viewBox 32) ke PNG full-bleed dan
  foreground adaptif 66% di atas background adaptif Void Black — satu-satunya
  warna tanpa jahitan dengan disc fill mark.
- Kartu katalog: poster kiri dengan badge genre di atasnya (pill Deep Magenta),
  ikon tanggal & venue, harga magenta tebal yang dipertahankan, dan CTA
  gradien yang langsung membuka checkout; ketuk kartu di luar tombol tetap
  membuka detail; event sold-out menampilkan badge menggantikan CTA.
- Gradient CTA satu komponen terpusat khusus aksi pembelian (kartu + tombol
  checkout); semua FilledButton lain tetap solid primary. Keputusan
  redesign-06 (tiket `docs/tickets/redesign-06-auth.md`, rujukan
  `02-signin-modal.png`): CTA blok Masuk Sign in ikut memakai gradien —
  tombol verifikasi OTP dan tombol sekunder lain tetap FilledButton solid.
- Copy CTA terpadu "Beli Tiket"/"Buy Tickets" — ejaan "Ticket" dari mockup dan
  kata "Sekarang" ditolak.
- E-tiket: surface container ber-notch punch-hole (warna latar, ikut mode),
  wordmark di atas, info event/kategori/tanggal/venue di dalam kartu, dan QR
  di panel putih ber-border — barcode mockup ditolak karena kalah fungsi.
- Pesan error transfer hanya tampil di sheet transfer; blok error di layar
  lapis dihapus karena merender pesan yang sama dua kali.
- Sumber aset branding (screenshot wordmark, SVG icon) disimpan di repo
  bersama skrip generator agar regenerasi aset deterministik.

## Testing Decisions

- Hanya perilaku eksternal yang diuji, bukan detail implementasi internal.
- Satu seam: HTTP seam yang sudah ada — adapter palsu + router penuh + i18n —
  dipakai seluruh flow test dan walkthrough light/dark sebagai prior art.
  Tidak ada seam baru.
- Kunci (Key) semua komponen dipertahankan saat visual berubah, sehingga alur
  lama tetap terverifikasi; brightness per mode diverifikasi di walkthrough.
- Penyesuaian test yang dibenarkan mengikuti keputusan desain: urutan asersi
  menyesuaikan layout baru (scroll sebelum kartu di bawah tiket), asersi
  label i18n dialihkan ke teks yang masih ada, dan asersi tipe widget CTA
  mengikuti komponen gradien.
- Skrip generator aset branding diverifikasi dengan menjalankannya dan
  meregenerasi mipmap launcher — bukan lewat seam test.

## Out of Scope

- Hero & vignette panggung di halaman detail event.
- Penataan ulang layar riwayat, kuitansi, dan order aktif — pola kartu
  generik berlaku.
- Barcode pada e-tiket (kalah fungsi dari QR).
- Penyesuaian hex demi kepatuhan AA (kebijakan: pembatasan role).
- Fakta tertunda #3: URL backend publik — menunggu backend di-hosting.

## Further Notes

- Referensi visual otoritatif: `docs/color-scheme-reference.jpg`.
- Keputusan terinci dan arah cabangnya: `docs/grilling/bagian-02-color-scheme.md`
  dan `docs/grilling/bagian-03-komponen.md`.
- Angka kontras pengambil keputusan: magenta vs Void Black ≈ 4,9:1 (AA teks
  normal), vs Dark Plum ≈ 4,4:1 (marginal), vs Light BG ≈ 3,8:1 (gagal teks
  normal), putih vs magenta ≈ 4,05:1 (AA-large saja).
- Seluruh suite (221 test) hijau setelah implementasi sesi ini.
