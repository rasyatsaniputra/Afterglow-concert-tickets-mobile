# Referensi Desain — Afterglow Web → Adaptasi Mobile

Screenshot https://afterglow.my.id/ (16 Des 2026, desktop 1280px) sebagai bahan
referensi **desain ulang layar Flutter**, dengan adaptasi mobile.

**Aturan main:** web = sumber ide layout/komponen/mikrocopy, BUKAN mockup 1:1.
Otoritas warna & komponen tetap `docs/spec-afterglow-branding.md` +
`docs/color-scheme-reference.jpg` (dark-first Void Black + Electric Magenta;
web tampil light-first — cerminkan ke palet dark saat implementasi).
Keputusan spec yang menang atas web: QR panel putih menggantikan barcode stub;
copy CTA "Beli Tiket"; tidak ada hero vignette di detail event.

## Prinsip adaptasi desktop → mobile

| Pola web (desktop) | Adaptasi Flutter (mobile) |
|---|---|
| Nav bar atas + dropdown user | Bottom nav 4 tab yang sudah ada (Katalog, Tiket, Riwayat, Akun); item user jadi layar Profil |
| Modal login di tengah layar | Layar penuh `sign_in_screen` / bottom sheet; backdrop blur tetap bisa via `BackdropFilter` |
| Grid 2–4 kolom (kategori, keunggulan) | Single column; grid maksimal 2 kolom; swipe horizontal untuk carousel |
| Hover (foil 3D, sobek stub) | Press-state / animasi tap; flip kartu pakai `AnimatedSwitcher` atau gesture drag |
| Watermark teks raksasa di belakang judul | Pertahankan tapi kecil & clipping aman — `FittedBox`/`ShaderMask` fade, jangan lebari layout |
| Tabel dashboard lebar | Kartu KPI vertikal (sudah di luar scope mobile — hanya untuk konteks) |
| Section full-width dengan scroll panjang | Pecah per layar/tab; `CustomScrollView` + `SliverToBoxAdapter` |
| Tombol "ID/EN" & toggle tema di header | Sudah ditangani `profile_screen` + locale store; jangan duplikasi di tiap layar |

## Peta layar Flutter → referensi + adaptasi

### `splash_screen.dart` ← `00-splash-loader.png`, `home-sec-01.png`
- Web: wordmark huruf menyala bertahap + spotlight beam + progress bar tipis.
- Adaptasi: wordmark asli (aset `afterglow_wordmark.dart`), animasi shimmer
  per-huruf 800–1200ms, satu spotlight radial gradient halus di Void Black,
  progress bar 2px magenta. Tanpa teks loading.

### `sign_in_screen.dart` ← `02-signin-modal.png`
- Web: kartu tengah, eyebrow mono "AKSES GERBANG // PASSWORDLESS", input email
  ikon @, CTA blok, chip akun demo.
- Adaptasi: layar penuh dark; eyebrow mono letterspaced di atas judul display
  uppercase; satu kolom form; chip akun demo jadi baris `Wrap` kecil di bawah
  (hanya build debug); CTA gradien magenta penuh lebar, tinggi min 48.

### `otp_verification_screen.dart` ← `03-otp-modal.png`
- Web: 6 kotak digit, countdown kirim ulang 60 detik.
- Adaptasi: 6 `TextField` maxlength=1 (atau `PinCodeTextField` pola lokal)
  auto-advance + paste; kotak fokus border magenta; kirim ulang sebagai
  text-button dengan countdown mono "KIRIM ULANG 60s"; keyboard numeric.

### `catalog_screen.dart` ← `katalog-01..03.png`, `home-sec-02.png`
- Web: header "JADWAL & TIKET KONSER" + watermark "TOUR 2026", search, filter
  dropdown, chip genre bernomor 01–07, kartu event (poster, badge promotor,
  status, bar % sold, "Mulai Dari" harga).
- Adaptasi: `SliverAppBar` collapse dengan judul display + watermark kecil;
  search bar sticky; filter genre jadi `SingleChildScrollView` horizontal chip
  bernomor mono; dropdown kota/urutan → `BottomSheet` filter; kartu event
  full-width: poster kiri sesuai spec branding (badge genre di atas poster,
  harga magenta, CTA gradien "Beli Tiket" langsung checkout). Bar % sold web
  boleh diadopsi sebagai indikator tipis di bawah poster (label "95% TERJUAL").

### `event_detail_screen.dart` ← `event-detail-01..03.png`
- Web: hero gambar + judul besar, breadcrumb, pill status + Simpan, bar okupansi,
  tab Line-up / Syarat & Fasilitas / Lokasi & Peta.
- Adaptasi: tanpa breadcrumb (navigasi = back button); hero gambar tinggi
  ~40% layar dengan gradient fade ke Void Black (bukan vignette — di luar
  scope); pill "HABIS TERJUAL"/`IconButtons` simpan mengambang di atas hero;
  tab web → `TabBar` di bawah hero; okupansi jadi bar tipis + label mono
  "OKUPANSI 95%"; Google Maps link → `url_launcher`; CTA beli sticky bawah.

### `checkout_screen.dart` + `order_active_screen.dart` ← `checkout-01..02.png`
- Web: kartu QRIS, countdown 15:00 monospace, ringkasan order, toast
  "RESERVASI KUOTA AKTIF" dengan aksi Lanjut Bayar/Batalkan.
- Adaptasi: stepper ringkas (Pilih Pass → Bayar); total bayar menonjol sebelum
  CTA (user story 18); countdown 15:00 mono merah saat <5 menit; order aktif =
  banner kartu di layar tiket dengan pill status + tombol "Lanjut Bayar"
  gradien / "Batalkan" text-button.

### `checkout_success_screen.dart` ← `tiket-01.png`
- Web: konfirmasi langsung menampilkan pass tiket aktif.
- Adaptasi: layar sukses singkat (check + "Tiket Siap") lalu CTA "Lihat Tiket"
  menuju `ticket_detail` — pass QR jangan diperlihatkan penuh di sini.

### `ticket_list_screen.dart` ← `tiket-01..04.png`
- Web: segmen filter "Siap Masuk / Sudah Dipindai / Dibatalkan"; kartu pass:
  gambar, pill hijau "TIKET AKTIF // SIAP MASUK", kode e-tiket mono, tombol
  BUKA QR PASS + TRANSFER TIKET, footer link Rute/Kalender/Kuitansi.
- Adaptasi: `TabBar` 3 segmen; kartu pass full-width gaya stub (notch kiri-
  kanan sesuai spec e-ticket); kode e-tiket mono; aksi utama "Tampilkan QR" →
  `ticket_detail`; Transfer & Kuitansi sebagai icon-button sekunder; link
  rute/kalender di dalam detail, bukan di list.

### `ticket_detail_screen.dart` ← `tiket-02..04.png`
- Web: kartu flip 3D — depan detail event, belakang QR dinamis (berganti 15s,
  anti-screenshot), stub barcode.
- Adaptasi: QR SELALU di panel putih ber-border di sisi depan kartu (keputusan
  spec — barcode ditolak); flip opsional untuk info belakang, tapi QR tidak
  pernah tersembunyi di balik gesture; indikator "QR BERGANTI 15s" mono +
  progress tipis; blokir screenshot via `FLAG_SECURE` (sudah fitur app) —
  pertahankan.

### `history_list_screen.dart` / `refund_list_screen.dart` ← `akun-riwayat-01..02.png`
- Web: tab order dengan baris status colored, total, aksi refund.
- Adaptasi: list baris kartu: tanggal mono, nama event, pill status
  (selesai/diproses/refund — warna dari ThemeExtension success/warning),
  total magenta; refund list layar terpisah dengan pill status refund;
  pola kartu generik sesuai spec (penataan ulang riwayat di luar scope —
  cukup samakan bahasa visual).

### `history_detail_screen.dart` (kuitansi) ← `akun-riwayat-02.png`, `tiket-03.png`
- Web: kuitansi resmi — kop platform, item, fee layanan 5%, subtotal.
- Adaptasi: kartu "kuitansi" dengan perforasi tengah (CustomPainter notch),
  kop wordmark kecil, baris item + fee + total; tombol bagikan (PDF/gambar)
  di bawah.

### `bookmark_list_screen.dart` ← `akun-riwayat-01.png`, `katalog-02.png`
- Adaptasi: reuse kartu katalog persis (user story 16) dengan icon hapus;
  empty-state pakai pola `placeholder_screen`.

### `profile_screen.dart` ← `akun-riwayat-01.png`
- Web: tab akun dengan avatar inisial, form nama, bahasa, tema.
- Adaptasi: header avatar inisial + email; section: Nama (inline edit),
  Bahasa (ID/EN segmented), Tema (sistem/terang/gelap), lalu aksi keluar.

### `placeholder_screen.dart` ← `empty-404-01..02.png`
- Web: eyebrow "ERROR 404 // PROMOTOR TIDAK DITEMUKAN", judul display besar,
  dua tombol aksi.
- Adaptasi: pola ini jadi template semua empty/error state: eyebrow mono +
  judul display + 1 CTA gradien + 1 text-button.

## Referensi sekunder (inspirasi komponen, bukan layar target)

- `home-sec-03.png` — kartu kategori stub sobek → ide kartu genre di katalog.
- `home-sec-04.png` — timeline 3 langkah → onboarding/kosong riwayat.
- `home-sec-05.png` — mock QR dinamis "VOID STAGE '26" → gaya kartu tiket.
- `home-sec-06.png` — stub tiket 3D → referensi notch/perforasi kuitansi.
- `home-sec-07.png` — CTA penutup fullscreen → latar kosong + ajakan beli.
- `organizer-*.png`, `scanner-*.png`, `admin-*.png` — role lain, di luar scope app.
- `faq-*.png`, `terms-*.png`, `privacy-*.png` — layar konten statis (bila ditambahkan).

## Aturan kontras saat mengadaptasi (dari spec branding)

- Judul display: Soft White di Void Black. Label eyebrow: Muted Gray mono.
- Magenta HANYA untuk: harga, CTA, indikator aktif, pill status — tidak untuk
  teks isi di permukaan terang.
- Label CTA putih tebal 16 di atas gradien magenta (AA-large).
- Status: hijau mint = sukses/aktif, oranye = pending, dari ThemeExtension.
