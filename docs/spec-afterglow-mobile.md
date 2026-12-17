# Spec — Afterglow (Aplikasi Mobile Pemesanan Tiket Konser)

> Spec ini disusun dari hasil diskusi & interview grilling pada sesi perancangan.
> Backend **Soundtix API v1.0.0** sudah tersedia dan terdokumentasi (OpenAPI) di folder `docs/`.
> Status: **ready-for-agent**

---

## Problem Statement

Penonton ingin membeli tiket konser secara digital, tetapi belum ada aplikasi mobile
yang menghubungkan mereka dengan platform Soundtix. Proses pembelian tiket konser
biasanya melibatkan antrean fisik atau transfer manual tanpa bukti transaksi yang rapi,
dan e-tiket harus ditukar secara manual di gerbang. Penonton butuh satu aplikasi yang
membuat seluruh proses — menjelajah konser, memilih kategori tiket, membayar, dan
menunjukkan e-tiket ber-QR — terjadi di dalam satu genggaman.

## Solution

Sebuah aplikasi Flutter untuk Android bernama **Afterglow** — client resmi
platform Soundtix untuk Penonton. Aplikasi mencakup: autentikasi berbasis OTP, katalog
konser dengan bookmark, checkout dengan voucher, pembayaran — checkout
Xendit Sandbox di browser untuk mode sandbox backend, jalur mock untuk mode
dev — dengan sinkronisasi status, e-tiket ber-QR code yang bisa ditransfer, serta riwayat order
dan refund. Aplikasi mendukung tema light/dark dan bilingual (Indonesia default,
English opsional). Terbagi menjadi 7 modul yang dikerjakan berurutan:

1. Fondasi aplikasi (arsitektur, theme, network, i18n, router)
2. Autentikasi & profil
3. Katalog konser & bookmark
4. Checkout & voucher
5. Pembayaran
6. E-tiket
7. Riwayat order & refund

## User Stories

### Autentikasi & Profil

1. Sebagai Penonton, saya ingin memulai sesi hanya dengan alamat email dan Nama tampilan opsional, sehingga tidak perlu memilih alur masuk yang berbeda.
2. Sebagai Penonton, saya ingin menerima kode OTP lewat email dan memasukkannya, sehingga Akun saya terverifikasi dan Home terbuka.
3. Sebagai Penonton, saya ingin melihat pesan error yang jelas bila permintaan atau verifikasi gagal, sehingga saya tahu harus mencoba apa.
4. Sebagai Penonton, saya ingin meminta ulang kode OTP, sehingga saya tidak terkunci jika kode belum sampai atau kedaluwarsa.
5. Sebagai Penonton, saya ingin tetap dalam kondisi Sign in saat membuka aplikasi lagi, sehingga saya tidak perlu mengulang OTP setiap kali.
6. Sebagai Penonton, saya ingin melihat data profil saya (Nama tampilan, email), sehingga saya tahu Akun apa yang sedang aktif.
7. Sebagai Penonton, saya ingin mengubah data profil saya, sehingga informasi Akun selalu akurat.
8. Sebagai Penonton, saya ingin logout, sehingga sesi saya berakhir di perangkat tersebut.
9. Sebagai Penonton, saya ingin access token diperbarui otomatis saat kedaluwarsa, sehingga saya tidak tiba-tiba keluar di tengah proses checkout.

### Katalog Konser & Bookmark

11. Sebagai Penonton, saya ingin melihat daftar konser beserta poster, nama, tanggal, dan venue, sehingga saya bisa menjelajah event yang tersedia.
12. Sebagai Penonton, saya ingin melihat statistik event (misal jumlah terjual), sehingga saya bisa menilai seberapa populer sebuah konser.
13. Sebagai Penonton, saya ingin melihat halaman detail event yang lengkap, sehingga saya bisa memutuskan apakah membeli tiket.
14. Sebagai Penonton, saya ingin melihat profil organizer penyelenggara, sehingga saya yakin event tersebut resmi.
15. Sebagai Penonton, saya ingin mencari event dengan kata kunci, sehingga saya cepat menemukan konser tertentu.
16. Sebagai Penonton, saya ingin memfilter daftar event, sehingga hasil yang tampil relevan dengan minat saya.
17. Sebagai Penonton, saya ingin bookmark (menyimpan) sebuah event, sehingga saya bisa kembali ke event yang diminati.
18. Sebagai Penonton, saya ingin melihat daftar bookmark saya, sehingga event favorit mudah diakses.
19. Sebagai Penonton, saya ingin menghapus bookmark, sehingga daftar favorit saya tetap bersih.

### Checkout & Voucher

20. Sebagai Penonton, saya ingin melihat kategori tiket per event (nama, harga, kuota tersisa), sehingga saya bisa memilih sesuai budget.
21. Sebagai Penonton, saya ingin memilih jumlah tiket per kategori, sehingga saya bisa membeli untuk lebih dari satu orang.
22. Sebagai Penonton, saya ingin memasukkan kode voucher dan melihat potongan harganya, sehingga saya bisa berhemat.
23. Sebagai Penonton, saya ingin melakukan checkout dan menerima kode order, sehingga pesanan saya tercatat resmi.
24. Sebagai Penonton, saya ingin melihat order aktif (belum dibayar) milik saya, sehingga saya tidak membuat pesanan ganda.
25. Sebagai Penonton, saya ingin membatalkan order sebelum dibayar, sehingga saya tidak terikat pesanan yang salah.

### Pembayaran

26. Sebagai Penonton, saya ingin menyelesaikan pembayaran langsung dari aplikasi — mock untuk mode dev, halaman checkout Xendit Sandbox di browser untuk mode sandbox — sehingga tiket saya terbit tanpa proses manual.
27. Sebagai Penonton, saya ingin melihat status pembayaran (pending/paid/failed) secara jelas, sehingga saya tahu kondisi transaksi saya.
28. Sebagai Penonton, saya ingin sinkronisasi ulang status pembayaran, sehingga status yang tampil selalu akurat.
29. Sebagai Penonton, saya ingin melihat kuitansi pembayaran, sehingga saya punya bukti transaksi.

### E-Tiket

30. Sebagai Penonton, saya ingin melihat daftar tiket yang saya miliki, sehingga semua tiket mudah diakses.
31. Sebagai Penonton, saya ingin melihat detail tiket lengkap dengan QR code, sehingga saya bisa menunjukkannya di gerbang konser.
32. Sebagai Penonton, saya ingin mentransfer tiket ke pengguna lain, sehingga saya bisa memberikan tiket ke teman yang akan datang.

### Riwayat Order & Refund

33. Sebagai Penonton, saya ingin melihat riwayat seluruh order saya, sehingga saya bisa menelusuri pembelian yang pernah saya buat.
34. Sebagai Penonton, saya ingin membuka detail order lama beserta kuitansinya, sehingga arsip transaksi saya lengkap.
35. Sebagai Penonton, saya ingin meminta pengiriman ulang e-tiket ke email, sehingga tiket tidak hilang.
36. Sebagai Penonton, saya ingin melihat status refund untuk event yang dibatalkan, sehingga saya tahu kapan uang saya kembali.

### Pengalaman Aplikasi (Fondasi)

37. Sebagai Penonton, saya ingin berpindah bahasa antara Indonesia dan English, sehingga aplikasi nyaman saya gunakan.
38. Sebagai Penonton, saya ingin aplikasi mengikuti tema light/dark dari setting perangkat, sehingga nyaman dilihat kapan pun.
39. Sebagai Penonton, saya ingin melihat splash screen dengan branding Afterglow, sehingga aplikasi terasa profesional.
40. Sebagai Penonton, saya ingin melihat pesan error yang jelas ketika server gagal atau tidak terjangkau, sehingga saya tahu apa yang harus dilakukan.
41. Sebagai Penonton, saya ingin indikator loading saat data diambil, sehingga aplikasi tidak terasa "menggantung".

## Implementation Decisions

### Stack & Arsitektur

- **Flutter (Android saja)** — target preview/demo adalah Android emulator; effort iOS tidak dikeluarkan.
- **Riverpod** sebagai state management — seluruh modul memakai pola provider yang sama.
- **go_router** untuk navigasi — alur dalam (Sign in → katalog → detail → checkout → pembayaran → e-tiket) dikelola secara declarative dengan shell untuk bottom navigation.
- **dio** sebagai HTTP client, dengan **interceptor Bearer token** dan **auto-refresh** saat access token kedaluwarsa (401 → refresh → retry).
- **Arsitektur feature-first**: satu folder per fitur (`auth`, `catalog`, `checkout`, `order_active`, `e_ticket`, `history`) berisi data & UI masing-masing; pembayaran (Xendit/mock), sinkronisasi status, dan kuitansi hidup di `order_active` (tidak ada folder `payment` tersendiri); kode lintas-fitur (network, theme, config, router, i18n) berada di layer core.
- **Codegen model**: `freezed` + `json_serializable` untuk parsing JSON; model dibuat per-modul saat modul dikerjakan, bukan sekaligus di awal.

### Fondasi (Modul 1)

- **Base URL API dikonfigurasi di satu tempat** dengan nilai default backend publik `https://api.afterglow.my.id` (Fakta tertunda #3 terlunasi); pengembangan lokal tetap bisa menimpa via `--dart-define` tanpa mengedit kode.
- **Token disimpan di flutter_secure_storage** (terenkripsi), bukan shared_preferences.
- **Tema light + dark**: semua warna wajib diambil dari `Theme.of(context)`; palet placeholder terpusat di satu konstanta tema dan nanti ditukar dengan color scheme final dari user tanpa refactor.
- **i18n**: Indonesia sebagai default, English sebagai pilihan manual via toggle; memakai `intl` + file `.arb`. Semua teks UI wajib lewat key, dilarang literal string.
- **Branding**: nama aplikasi "Afterglow"; logo dan launcher icon berupa placeholder yang dibuat otomatis, mudah diganti.
- **Smoke test fondasi**: satu halaman tes yang memanggil endpoint health Soundtix untuk memastikan konektivitas dari emulator.

### Kontrak API (Soundtix)

- Autentikasi: satu alur Sign in — request-OTP (email + Nama tampilan opsional) dan verifikasi OTP, refresh, logout, profil (`/users/me` GET/PATCH). Satu-satunya pintu masuk Penonton adalah Sign in; backend tidak menyediakan kata sandi maupun alur pendaftaran terpisah.
- Katalog: daftar event + stats, detail event, detail organizer, bookmark/unbookmark, daftar bookmark.
- Checkout: kategori tiket per event, validasi voucher, checkout order, order aktif, pembatalan order.
- Pembayaran: mock-pay (dev), checkout Xendit Sandbox di browser (lihat `docs/spec-afterglow-xendit-sandbox.md`), sinkronisasi status, kuitansi.
- E-tiket: daftar tiket, detail tiket (basis QR code), transfer kepemilikan tiket.
- Riwayat: daftar order, detail order, kuitansi order, resend e-tiket, daftar refund, pembatalan event.

Detail kontrak lengkap mengikuti spesifikasi OpenAPI Soundtix yang ada di `docs/`.

### Prioritas Ketika Waktu Mepet

Jika timeline (1–2 minggu) menipis di akhir, **kelengkapan 7 modul fitur diutamakan
di atas polish tema/animasi**. Tema light+dark dan bilingual tetap disiplinkan sejak
awal karena murah kalau disiplin, mahal kalau ditunda.

## Testing Decisions

### Karakteristik test yang baik

- Test hanya menguji **perilaku dari luar** (hasil yang terlihat user / kontrak provider), bukan detail implementasi internal (misal struktur internal repository).
- Tidak memanggil jaringan sungguhan dan tidak bergantung pada backend yang hidup.

### Seam utama (satu-satunya seam baru)

- **Seam berada di boundary HTTP**: dio dibungkus sehingga `HttpClientAdapter` bisa
  ditukar dengan adapter palsu yang mengembalikan respons contoh dari spesifikasi API.
  Dengan satu seam ini, semua test berjalan "setinggi mungkin": repository, interceptor
  refresh-token, provider Riverpod, dan widget ikut ter-exercise tanpa mock per-layer.
- Seam lain yang muncul kemudian tetap diikat aturan yang sama: launcher browser terinjeksi (spec Xendit Sandbox) masuk lewat override provider controller, bukan mock per-layer.
- Test dijalankan melalui override provider Riverpod + widget test untuk alur kunci.

### Cakupan test (minimal, sesuai timeline)

- **API client**: parsing response, interceptor refresh token, penanganan error HTTP.
- **Logika krusial**: validasi voucher dan perhitungan checkout (potongan harga, total).
- Sisanya diuji manual di emulator; backend punya kredensial uji (Penonton uji tersedia dari seed database Soundtix).

### Prior art

- Belum ada test yang ada di codebase (proyek masih template) — pola test pertama yang
  dibuat di modul fondasi akan menjadi pola yang diikuti modul-modul berikutnya.

## Out of Scope

- **Role Admin, Organizer, dan Crew Gate** (dashboard, payout, verifikasi event, scan gerbang) — backend sudah menyediakan endpoint-nya, tetapi untuk aplikasi terpisah; aplikasi ini murni client Penonton.
- **Settlement production Xendit** — pembayaran memakai Sandbox permanen; checkout Xendit di browser kini di dalam cakupan (lihat `docs/spec-afterglow-xendit-sandbox.md`). Webhook dan settlement berada di sisi backend.
- **Push notification** (FCM) — pengingat dan resend e-tiket cukup via in-app + email dari backend.
- **Rilis ke Play Store / CI/CD** — targetnya demo di emulator.
- **Dukungan iOS** — tidak diuji di iOS untuk fase ini.
- **Coverage test menyeluruh** (unit + widget untuk semua modul) — hanya cakupan minimal sesuai keputusan timeline.

## Further Notes

- **Color scheme final** belum ditentukan — user akan menyediakannya; untuk itu palet
  placeholder sengaja terpusat di satu titik agar penukaran tidak menyentuh kode lain.
- **Logo & launcher icon** berupa placeholder buatan, akan diganti bila user punya aset final.
- **Backend di-deploy nanti**: cukup ubah base URL di satu tempat konfigurasi; tidak ada
  perubahan kode lain yang dibutuhkan.
- Proyek ini untuk **UKK Kelas 12**; spesifikasi backend menyebut `bun run db:seed`
  menghasilkan akun uji (Penonton: `buyer@soundtix.id`) yang bisa dipakai untuk demo.
- Pembagian kerja mengikuti 7 modul dengan urutan pengerjaan: fondasi → auth → katalog
  → checkout → pembayaran → e-tiket → riwayat, karena setiap modul bergantung pada
  modul sebelumnya.
- Modul 1–3 saja sudah layak demo (Sign in + katalog); modul 4–6 adalah inti pemesanan;
  modul 7 pelengkap.
