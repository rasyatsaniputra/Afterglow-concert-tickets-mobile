# Design Tree — Bagian 3: Komponen Mockup (Katalog, Checkout, E-tiket)

> Rekonstruksi interview grilling Bagian 3 (skill `grilling`) — satu sesi
> mega karena deadline Jumat. Mencakup keputusan komponen yang ditunda dari
> bagian 02: kartu katalog, badge, gradient CTA, dan visual e-tiket
> (referensi visual: `docs/color-scheme-reference.jpg`).
> Status: **frontier kosong** — semua cabang dikunjungi dalam satu ronde.

```
Root: Adopsi komponen mockup referensi ke tiga fitur
│
├── [R1] Kartu katalog ── layout mockup + harga dipertahankan
│   ├── Badge kategori (genre) di atas poster, kiri-atas, pill Deep Magenta.
│   ├── CTA "Beli Tiket →" di kartu (gradient, lihat di bawah).
│   ├── Harga tetap tampil di kartu — palet sendiri menyediakan role
│   │   "highlight harga"; harga adalah faktor beli #1.
│   └── [turunan] Kartu menjunjang (tidak lagi 168dp tetap); poster
│       mengikuti tinggi konten.
│
├── [R1] Navigasi kartu ── dua target
│   ├── CTA → langsung checkout (stepper kategori memang tinggal di sana).
│   ├── Ketuk kartu di luar CTA → detail event (perilaku lama tetap).
│   └── [turunan] Event sold-out: CTA disembunyikan, badge "Tiket habis"
│       tampil di atas poster.
│
├── [R1] Badge ── genre dari API
│   └── [turunan] Pill di atas poster menggantikan chip kanan-bawah lama;
│       warna `secondary`/`onSecondary` (kontras 10:1).
│
├── [R1] Gradient CTA ── satu komponen, khusus aksi beli
│   ├── LinearGradient Electric Magenta → Deep Magenta (arah mockup),
│   │   warna dari `primary`/`secondary` tema — tanpa hex literal baru.
│   ├── Label putih tebal 16 + ikon panah (sesuai bagian 02).
│   ├── Dipakai: CTA kartu katalog + tombol checkout.
│   └── [turunan] FilledButton lain (retry, voucher, transfer) tetap solid.
│
├── [R1] Copy CTA ── "Beli Tiket" terpadu
│   ├── "Beli Ticket Sekarang" (ejaan Ticket) dan "Sekarang" ditolak.
│   ├── checkoutPlaceOrder → "Beli Tiket" / "Buy Tickets".
│   ├── eventDetailContinue → "Beli Tiket" / "Buy Tickets".
│   └── [turunan] Tombol lanjut di detail tetap solid primary (bukan bagian
│       cakupan Q4); label saja yang berubah.
│
└── [R1] Visual e-tiket ── tiket mockup, QR tetap fungsional
    ├── Kartu tiket Dark Plum dengan notch punch-hole kiri-kanan (warna
    │   surface latar — otomatis ikut mode).
    ├── Wordmark di atas tiket (AfterglowWordmark, onSurface per mode).
    ├── Info event/kategori/tanggal/venue di dalam kartu tiket.
    ├── QR tetap di panel putih ber-border (scanner butuh latar putih);
    │   barcode mockup ditolak — kalah fungsi.
    └── [turunan] Transfer, QR fullscreen, dan layar daftar tiket tidak
        diubah ronde ini.
    └── [turunan] Blok error transfer di layar lapis dihapus — pesan
        duplikat dengan sheet (satu error dirender dua kali saat error masuk
        viewport); error cukup tampil di sheet, tempat aksinya.
```

**Legenda:**
- `[R1]` = satu ronde mega-interview (deadline Jumat).
- `[turunan]` = keputusan yang menggantung langsung dari keputusan induknya.

## Cakupan yang tetap ditunda

- Hero/vignette di halaman detail event — bukan bagian dari sesi ini
  (sesi berfokus pada kartu, badge, CTA, dan tiket).
- Layar daftar tiket, riwayat, order aktif — pola kartu generik berlaku.

## Kesimpulan

- Sesi mega valid terhadap proses skill `grilling`: satu ronde menuntaskan
  seluruh frontier karena prasyarat lintas fitur sudah lunas di bagian 02.
- Dokumen ini + implementasi landas dari konfirmasi user ("Yes to everything").
