---
tags: [seed-hunt, balance]
---
	# Balance — Ekonomi Game

> Diisi dari hasil Anti-Gravity (`imports/review/antigravity-balance-20261227.md`) berdasarkan `src/shared/Config.lua`.

## Tabel Balance 7 Bibit

| Bibit | Rarity | Harga Beli | Waktu Tumbuh | Harga Jual | ROI | Koin/Menit (1 petak) | Kapan Unlock / Terbuka |
|---|---|---:|---:|---:|---:|---:|---|
| Wortel | Biasa | 15 | 30 dtk | 22 | 1,47× | 14,0 | Awal main (3 gratis, stok selalu ≥ 3) |
| Tomat | Biasa | 40 | 60 dtk | 70 | 1,75× | 30,0 | Awal main (peluang toko 100%) |
| Jagung | Biasa | 90 | 120 dtk | 170 | 1,89× | 40,0 | ~Menit 1–2 (koin ≥ 90, peluang 100%) |
| Stroberi | Langka | 400 | 5 mnt | 1.100 | 2,75× | 140,0 | Setelah upgrade 1 / ~menit 6–10 (peluang 50%) |
| Labu | Langka | 900 | 10 mnt | 2.600 | 2,89× | 170,0 | ~Menit 12–20 (peluang 50%) |
| Semangka | Epik | 2.500 | 30 mnt | 11.000 | 4,40× | 283,3 | ~Menit 30–45 (peluang 25%) |
| Cabai | Legenda | 20.000 | 2 jam | 180.000 | 9,00× | 1.333,3 | Mid-game (peluang 5%) |

- **Simulasi 5 menit awal:** 50 koin + 3 Wortel → tanam 6 Wortel sekaligus → ~84 koin/mnt (ditambah Tomat & jaminan mutasi Basah ×2 di panen ke-5) → tembus **> 300 koin dalam ~3,5–4,5 menit**.
- **Catatan Wortel:** `22/15 = 1,47×`; jika ingin ROI tepat ≥ 1,50× di `Config.lua`, ubah `sell = 23` (`1,53×`, `16 koin/mnt`).

## Harga Upgrade Kapasitas (Level 0 → 10)

Rumus `Config.lua`: `CapFor(l) = 6 + 4l` (maks 78 di level 18), `CapCost(l) = floor(300 × 1.5^(l-1))`.

| Level | Kapasitas | Biaya (Koin) |
|---:|---:|---:|
| 0 → 1 | 6 → 10 | 300 |
| 1 → 2 | 10 → 14 | 450 |
| 2 → 3 | 14 → 18 | 675 |
| 3 → 4 | 18 → 22 | 1.012 |
| 4 → 5 | 22 → 26 | 1.518 |
| 5 → 6 | 26 → 30 | 2.278 |
| 6 → 7 | 30 → 34 | 3.417 |
| 7 → 8 | 34 → 38 | 5.125 |
| 8 → 9 | 38 → 42 | 7.688 |
| 9 → 10 | 42 → 46 | 11.533 |

## Target Diamond Gratis (±20/hari) & Rebirth

- **Login harian (streak 7 hari):** `2, 2, 3, 3, 4, 4, 7` = 25/minggu (~3,6/hari)
- **3 Misi harian:** 3 × 4 💎 = 12/hari
- **Achievement & Seed Index:** ~4–5/hari rata-rata minggu pertama
- **Penyerap Fase 2:** Skip restock `15 💎`, pupuk mutasi `10–25 💎`, paket Legenda `50–80 💎`
- **Rebirth:** +10% pengali jual per rebirth
