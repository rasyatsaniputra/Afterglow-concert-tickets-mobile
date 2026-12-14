# Branding 04 — Fakta tertunda #3: URL backend publik

Status: **selesai** — URL diterima dari user dan terpasang; health check
publik membalas 200. Sisa verifikasinya (Sign in nyata dari aplikasi) berjalan
paket dengan branding-01.

## Hasil

- Default base URL di satu titik konfigurasi diganti ke
  `https://api.afterglow.my.id` (tanpa trailing slash — dio menyambung
  base + path).
- Pengembangan lokal tetap bisa menimpa via
  `--dart-define=SOUNDTIX_BASE_URL=http://10.0.2.2:3000` tanpa mengedit kode.
- Verifikasi: `GET /health/` → 200 `{"status":"ok", ...}`.
- Tidak ada URL backend yang tersebar selain di titik konfigurasi.

## Acceptance

- ✅ Aplikasi terkonfigurasi ke backend publik tanpa bypass emulator.
- ⏳ Sign in nyata dari aplikasi diperiksa saat branding-01 (run emulator).
