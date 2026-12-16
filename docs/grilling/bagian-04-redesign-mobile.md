# Design Tree — Bagian 4: Redesign Mobile dari Referensi Web Afterglow

> Rekonstruksi interview grilling Bagian 4 (skill `grilling`). Sumber visual:
> screenshot https://afterglow.my.id/ di `docs/design-reference/afterglow-web/`
> (44 gambar + README adaptasi). Fakta teknis digali sub-agen: app tanpa font
> kustom, branding sudah terpasang (`90b5f19`..`6e65507`), `occupancy_percent`
> & status tiket tersedia API, QR statis, lineup/fasilitas belum di-parse.
> Status: **frontier kosong** — keputusan terkonfirmasi user ("Ya semua").

```
Root: Desain ulang 16 layar Flutter memakai referensi web yang DIADAPTASI
│
├── [R1] Cakupan ── semua layar pembeli existing
│   ├── 16 layar: splash, sign-in, OTP, katalog, detail event, bookmark,
│   │   checkout, sukses, order aktif, daftar tiket, detail tiket, riwayat,
│   │   kuitansi, refund, profil, placeholder.
│   ├── Role console (organizer/scanner/admin) di luar cakupan.
│   └── [turunan] Tidak ada layar baru: FAQ/S&K/Privasi tetap di web (Q5).
│
├── [R1] Otoritas ── dua sumber, dua wilayah
│   ├── spec-afterglow-branding.md + color-scheme-reference.jpg menang untuk
│   │   warna, komponen, kontras (dark-first Void Black + Electric Magenta).
│   ├── README adaptasi menang untuk layout, struktur, mikrocopy.
│   └── [turunan] Klausul "out of scope" spec lama (riwayat, kuitansi,
│       order aktif) DICABUT untuk proyek ini (Q2).
│   └── [turunan] Light mode = cerminan nuansa bone web (Q3).
│
├── [R1] Motif tiket ── intensitas dua tingkat (Q4)
│   ├── Agresif di layar momen: splash, detail tiket, kuitansi, checkout.
│   └── Moderat di layar fungsional: form, list, profil.
│
├── [R2] Proses ── tiket per alur, bukan per layar
│   ├── 7 tiket redesign-01..07 (Q7); urutan Q8: katalog → tiket+QR →
│   │   riwayat+kuitansi → checkout → detail event → auth →
│   │   profil/splash/placeholder.
│   ├── Definisi selesai per tiket (Q9): test hijau + Key dipertahankan +
│   │   asersi walkthrough disesuaikan + shots_light/shots_dark
│   │   ter-regenerate + review gate user.
│   ├── Satu kommit per tiket "Redesign-NN — …" mengikuti pola Branding (Q26).
│   └── [turunan] Fondasi (font + 4 komponen inti) dibangun di dalam
│       redesign-01, bukan tiket ke-0 terpisah (Q27).
│
├── [R2] Motion ── ringan, nol dependensi (Q10, Q25)
│   ├── Boleh: press-state, entrance fade/slide, shimmer splash, countdown.
│   ├── Ditolak: flip 3D kartu tiket, badge bundar berputar.
│   └── [turunan] Hanya implicit animation + TweenAnimationBuilder —
│       tanpa paket animasi baru.
│
├── [R2] Mikrocopy ── nada, bukan kutipan (Q11)
│   ├── Gaya eyebrow/label mono & kapitalisasi web diadopsi; wording
│   │   disesuaikan konteks mobile; semua teks informatif lewat ARB ID/EN.
│   ├── Watermark ("TOUR 2026" style) & cap dekoratif (AGW-xxxx) bukan
│   │   l10n + excludeSemantics (Q18).
│   └── [turunan] Copy CTA "Beli Tiket" spec tetap menang atas "WAR TIKET
│       SEKARANG" web.
│
├── [R3] Tipografi ── font kustom dibundel (Q13, Q14, Q19)
│   ├── pubspec fonts (offline, OFL): Anton (display kondensed, fallback
│   │   wrap: Archivo Black) + JetBrains Mono (label/eyebrow/countdown/kode).
│   ├── fontFamily di-set terpusat di app_theme.dart — bukan per widget.
│   ├── Peran: display HANYA judul/hero uppercase; mono untuk label kecil;
│   │   teks isi tetap font platform.
│   └── [turunan] Tweak copyWith per-role di app_theme, bukan TextStyle
│       literal tersebar.
│
├── [R3] Komponen ── 4 inti terpusat di lib/core/presentation (Q12, Q15)
│   ├── TicketStubCard: diangkat dari _NotchCircle privat ticket_detail;
│   │   dipakai tiket, kuitansi, checkout; varian lewat parameter, bukan fork.
│   ├── EyebrowLabel (mono letterspaced) · StatusPill · WatermarkTitle.
│   └── [turunan] GradientCta, wordmark, shell bottom-nav tidak direfactor.
│
├── [R4] Keputusan berbasis data
│   ├── Bar okupansi HANYA di detail event — occupancy_percent sudah ada;
│   │   CatalogEvent tidak memilikinya, tanpa request tambahan (Q20).
│   ├── EventDetail DIPERLUAS: parse lineup, rundown, facilities, rules,
│   │   koordinat GPS dari GET /events/{id} (sudah dikirim backend, belum
│   │   di-parse) + fixture test; detail event mengadopsi tab Line-up /
│   │   Syarat & Fasilitas / Lokasi dengan fallback rapi saat kosong (Q21).
│   ├── Daftar tiket: TabBar 3 segmen Siap Masuk / Sudah Dipindai /
│   │   Dibatalkan — refunded digabung ke Dibatalkan; status tersedia API (Q22).
│   ├── QR: TIDAK ada indikator rotasi 15s — payload statis dari API,
│   │   klaim web tidak jujur; hint statis + panel putih sesuai spec (Q23).
│   └── Order aktif: payment_expires_at jadi countdown tick-per-detik mono
│       (warning, merah <5 menit); polling 10s pembayaran tidak berubah (Q24).
│
└── [R4] Regresi
    ├── Semua Key komponen dipertahankan; asersi teks walkthrough
        ('Masuk', 'Tiket', …) disesuaikan copy baru (Q17).
    └── Walkthrough widget (test/walkthrough_test.dart) + integration
        (walkthrough_visual.dart) dua arah sebagai bukti review gate.
```

**Legenda:**
- `[R1..R4]` = ronde interview; `[turunan]` = keputusan yang menggantung dari induknya.

## Kesimpulan

- Sesi 4 ronde, 27 pertanyaan, seluruhnya dikonfirmasi "Ya" oleh user.
- Eksekusi: 7 tiket `docs/tickets/redesign-01..07`, mulai dari redesign-01
  (fondasi + katalog). Dokumen ini + README referensi adalah spec-nya.
