# 03: Status tiket & order terlokalisasi konsisten

**What to build:** Penonton selalu melihat status e-tiket dan order dalam bahasa aktif, dengan kebijakan seragam untuk status tak dikenal, dan tiket yang sudah terpakai mendapat pesan khusus (bukan hint umum).

Konteks temuan audit: di layar detail tiket, cabang "Sudah dipakai" dibandingkan dengan string hasil terjemahan (`l10n.ticketsStatusUsed == ticket.status`) sehingga tidak pernah true — tiket berstatus `used` menampilkan hint generik yang salah. Getter status (`isUsed`, dst) sudah tersedia di model. Selain itu tiga layar (`order_active_screen`, `ticket_detail_screen`, `ticket_list_screen`) menampilkan status mentah server sebagai fallback, sementara history memakai label "tidak dikenal" — dua kebijakan berbeda untuk data yang sama.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [ ] Detail tiket memakai pemeriksaan field status (bukan perbandingan dengan label terjemahan) — tiket `used` menampilkan pesan "sudah dipakai" di kedua bahasa
- [ ] Fallback status tak dikenal di daftar tiket, detail tiket, dan order aktif mengikuti pola history (label terlokalisasi, bukan string mentah)
- [ ] Pemetaan status tidak diduplikasi lintas layar (satu titik pemetaan per modul seperti pola `history_status`)
- [ ] Widget/flow test ID + EN untuk tiket `used`, `cancelled`, dan status tak dikenal; analyze bersih + test lama hijau
