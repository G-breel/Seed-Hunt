# Balance Ekonomi 7 Bibit & Upgrade Petak — Seed Hunt (2026-12-27)

Disusun oleh **Antigravity** (Tugas A / Tugas 5 di `imports/tugas-berikutnya.md`), mengacu pada angka dasar di [Config.lua](../../src/shared/Config.lua) dan target di [RENCANA-GAME.md](../../RENCANA-GAME.md).

---

## 1. Tabel Balance 7 Bibit

Angka sesuai `Config.Seeds` saat ini (untuk ROI murni 1 buah tanpa mutasi/berat):

| Bibit | Rarity | Harga Beli | Waktu Tumbuh | Harga Jual | Untung Bersih | ROI (Jual/Beli) | Koin/Menit (1 petak) | Kapan Unlock / Terbuka |
|---|---|---:|---:|---:|---:|---:|---:|---|
| **Wortel** | Biasa | 15 | 30 dtk | 22 | +7 | 1,47× | 14,0 | Awal main (3 gratis, selalu stok ≥3) |
| **Tomat** | Biasa | 40 | 60 dtk | 70 | +30 | 1,75× | 30,0 | Awal main (muncul di Toko, peluang 100%) |
| **Jagung** | Biasa | 90 | 120 dtk | 170 | +80 | 1,89× | 40,0 | Mulai ~menit 1–2 (saat koin ≥ 90, peluang 100%) |
| **Stroberi** | Langka | 400 | 300 dtk (5 mnt) | 1.100 | +700 | 2,75× | 140,0 | Setelah upgrade 1 / ~menit 6–10 (peluang toko 50%) |
| **Labu** | Langka | 900 | 600 dtk (10 mnt) | 2.600 | +1.700 | 2,89× | 170,0 | ~menit 12–20 (peluang toko 50%) |
| **Semangka** | Epik | 2.500 | 1.800 dtk (30 mnt) | 11.000 | +8.500 | 4,40× | 283,3 | ~menit 30–45 (peluang toko 25%) |
| **Cabai** | Legenda | 20.000 | 7.200 dtk (2 jam) | 180.000 | +160.000 | 9,00× | 1.333,3 | Fase mid-game (peluang toko 5%) |

### Catatan Verifikasi Target
- **ROI per tier:**
  - *Biasa* (30 dtk–2 mnt): 1,47× – 1,89× (catatan: Wortel `22/15 = 1,467×`; jika ingin tepat ≥ 1,50× di `Config.lua`, ubah `sell = 23` → ROI `1,53×`, untung `16 koin/mnt`).
  - *Langka* (5–15 mnt): 2,75× – 2,89× (masuk rentang 2,5–3×).
  - *Epik* (30–60 mnt): 4,40× (masuk rentang 4–5×).
  - *Legenda* (2–4 jam): 9,00× (masuk rentang 8–10×).
- **Simulasi 5 menit pertama (6 petak awal, modal 50 koin + 3 Wortel gratis):**
  - `0:00`: Beli 3 Wortel (`3 × 15 = 45`, sisa 5 koin), tanam 6 Wortel.
  - `0:30`: Panen & jual 6 Wortel = `+132` → saldo **137 koin**. Putar ke Tomat (kalau stok ada) + Wortel.
  - `1:00–4:30`: Dengan 6 petak Wortel saja = `6 × 14 = 84 koin/mnt` (~420 koin/5 mnt). Ditambah Tomat (`30/mnt/petak`) dan jaminan mutasi Basah (`×2`) pada panen ke-5, saldo mencapai **> 300 koin dalam 3,5–4,5 menit**. Upgrade pertama (`300 koin`) tercapai ≤ 5 menit.
- **Catatan stok toko & anti-exploit:** Karena `Config.StockFor` sudah memakai seed jendela 5 menit (`Config.RestockSeconds = 300`) dan `Wortel` selalu ≥ 3, pemain tidak bisa kehabisan modal maupun melompat server untuk farming bibit Langka/Epik/Legenda.

---

## 2. Tabel Harga Upgrade Kapasitas Kebun (Level 0 → 10)

Rumus aktif di `Config.lua`:
- `CapFor(level) = 6 + 4 × level` (`StartCap = 6`, `CapStep = 4`, `MaxCapLevel = 18` → maks 78 tanaman).
- `CapCost(level) = floor(300 × 1.5 ^ (level - 1))`.

| Level Upgrade | Kapasitas | Biaya Upgrade (Koin) | Estimasi Kecepatan Farming (Biasa→Epik) | Perkiraan Waktu Farming per Level |
|---:|---:|---:|---|---|
| 0 → 1 | 6 → 10 | **300** | ~84–140 koin/mnt (Wortel/Tomat) | ~3–4 menit (target ≤ 5 mnt tercapai) |
| 1 → 2 | 10 → 14 | **450** | ~200–350 koin/mnt (Tomat/Jagung) | ~2 menit |
| 2 → 3 | 14 → 18 | **675** | ~450–600 koin/mnt (Jagung + Stroberi) | ~1,5–2 menit |
| 3 → 4 | 18 → 22 | **1.012** | ~700–1.500 koin/mnt (Stroberi mulai panen) | ~1–2 menit |
| 4 → 5 | 22 → 26 | **1.518** | ~1.500–2.500 koin/mnt (Stroberi/Labu) | ~1–2 menit (atau 1× panen Labu mutasi) |
| 5 → 6 | 26 → 30 | **2.278** | ~2.500–4.000 koin/mnt (Labu) | ~1–2 menit |
| 6 → 7 | 30 → 34 | **3.417** | ~4.000–5.500 koin/mnt (Labu + mutasi) | ~1–3 menit |
| 7 → 8 | 34 → 38 | **5.125** | ~5.500–8.000 koin/mnt (campur Semangka) | ~2–4 menit |
| 8 → 9 | 38 → 42 | **7.688** | ~8.000–12.000 koin/mnt (Semangka) | ~3–5 menit |
| 9 → 10 | 42 → 46 | **11.533** | ~12.000+ koin/mnt (Semangka + mutasi) | ~5–8 menit (1–2× panen Semangka) |

*(Catatan desain: di `RENCANA-GAME.md` Fase 1 tertulis upgrade awal "6→8 petak ≈ 300 koin", sedangkan implementasi tanam bebas di `Config.lua` sudah memakai langkah `+4` sehingga upgrade ke-1 menjadi `6→10` seharga `300` koin.)*

---

## 3. Target Pemasukan Diamond Gratis (±20 Diamond / Hari)

Sumber diamond harian (untuk Fase 2 + Fase 3/7):

| Sumber | Rincian | Rata-rata / Hari |
|---|---|---:|
| **Login Harian (Streak 7 Hari)** | Hari 1–7: `2, 2, 3, 3, 4, 4, 7` (total 25/minggu) | **~3,6 💎** |
| **3 Misi Harian (Daily Quests)** | 3 misi × `4 💎` (mis. tanam 15, panen 10, jual 1×) | **12 💎** |
| **Achievement / Milestone Seed Index** | Rata-rata 1 pencapaian per 1–2 hari (hadiah 5–10 💎) | **~4–5 💎** |
| **Total rata-rata harian** | | **~19,6–20,6 💎/hari** |

Penyerap diamond (Fase 2) yang seimbang terhadap 20 💎/hari:
- **Skip restock toko:** `15 💎` (bisa dipakai 1× sehari dari hasil misi harian).
- **Pupuk / Item peluang mutasi:** `10–25 💎`.
- **Paket Bibit Legenda (peluang ditampilkan):** `50–80 💎` (butuh 3–4 hari menabung gratis).
