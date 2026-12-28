# Rekonsiliasi Balance, Konversi Konfigurasi & Nominal Hadiah Achievement — Seed Hunt (2026-12-27)

Disusun oleh **Anti-Gravity** menindaklanjuti `GPT-AC`, `GPT-BT`, dan `GPT-KP` di [Log Handoff](../../../obsidian/my%20brain/Seed%20Hunt/Log%20Handoff.md).

---

## 1. Selaras Data & Resolusi Konflik (`GPT-BT` + `GPT-KP` vs `Config.lua`)

### A. Bibit ke-7 (`Cabai` vs `Naga`) & Kurva Harga Bibit
| Item | `src/shared/Config.lua` (Aktif) | `imports/chatgpt-data-balance-20261227.md` (`GPT-BT`) | Keputusan Rekonsiliasi |
|---|---|---|---|
| **ID Bibit #7** | `Cabai` (`sell = 180.000`, `buy = 20.000`, `grow = 7200s`, ROI `9.00×`) | `Naga` / Dragon Fruit (`buy = 1.500`, `sell = 1.770..3.690`, `grow = 1500..4200s`, ROI `1.18×..2.46×`) | **Pakai `Cabai` sebagai ID kanonik** sesuai `Config.lua`, `Strings.lua`, `chatgpt-deskripsi-bibit-20261227.md`, dan `Balance.md`. Tambah alias `Naga -> Cabai` di `SeedRarity.luau` untuk jaga kompatibilitas draft. |
| **Harga beli & tumbuh** | `15..20.000` koin, `30s..7200s` | `10..1.500` koin, `35s..4200s` | **Pakai angka `Config.lua`** agar target onboarding (upgrade #1 = 300 koin dalam ≤5 menit) dan progresi ROI 1,47×→9,00× tetap terjaga. Jika `buy = 1500` (`Naga` versi brief), ROI Legenda turun jauh di bawah target `8–10×`. |
| **Pengali rarity panen** | Belum ada di `Config.lua` | Rasio internal `GPT-BT` sekitar `1.00 / 1.18 / 1.55 / 2.09` | **Turunkan dari `1.0 / 1.8 / 3.0 / 6.0` (AG-D1 lama) ke `1.0 / 1.25 / 1.60 / 2.10`**. Alasan: pengali `6.0×` di atas `Cabai` (`180k`) + mutasi Pelangi (`50×`) memicu lonjakan `54M` per buah; `2.10×` menjaga Legenda tetap bernilai tanpa menghancurkan ekonomi. |

### B. Ambang Bracket & Skor Kompetisi (`CompetitionScoring.luau`)
- **Masalah yang ditemukan `GPT-BT`:** Rumus `floor(log10(rawValue) * 1000)` hanya menghasilkan ~`7.732` pada buah `180.000 × 6 × 50 = 54 juta`, sehingga ambang `50.000` (`10^50` koin) tidak mungkin tercapai kalau diterapkan ke skor panen.
- **Keputusan:**
  1. **Penentuan Bracket (`getBracketByCoins`):** memakai **total perolehan koin seumur hidup** (`0`, `1.000`, `5.000`, `15.000`, `50.000`).
  2. **Ranking di dalam bracket (`calculateScore`):** tetap memakai `floor(log10(rawValue) * 1000)` agar selisih antar tier buah terbaca jelas tanpa overflow `OrderedDataStore`.
  3. **Hadiah:** diselaraskan ke paket `GPT-BT` (partisipasi `15..50 koin + 5 💎`, bonus `#1/#2/#3` mulai `120/80/50 koin + 10/7/5 💎` di Perunggu sampai `850/600/420 koin + 28/20/13 💎` di Master + lencana). Maksimal 1 paket terbaik per pemain per minggu.

### C. Hadiah Login Streak & Misi Harian (Menutup Kebocoran Berlian)
- **Temuan kebocoran:** Draft awal `LoginStreak.luau` (`AG-D6`) memberi `>200 💎/minggu` dan `DailyQuests.luau` (`AG-D7`) memberi `5–12 💎/misi`, jauh di atas target `Balance.md` (~`20 💎/hari` total).
- **Keputusan:** Keduanya diselaraskan 100% ke tabel `GPT-BT`:
  - **Login 7 hari:** `25, 45, 60, 70, 90, 110, 145` koin + `2, 2, 3, 3, 4, 4, 7` berlian = **545 koin + 25 💎/minggu** (`~3,57 💎/hari`) + item tetap (`TelurHias`, `PotionGrowth`, `BoostTumbuh1_25x`, `PotionLuck`, `PetiPanenMingguan`).
  - **Misi Harian:** 8 pool (`plant_8`, `harvest_6`, `sell_5`, `buy_4`, `plant_15`, `harvest_14`, `sell_18`, `harvest_22`), **4 💎 per misi** (`12 💎/hari`) + `10–34 koin/misi` (maks `86 koin/hari`) + bonus 3/3 = `PetiPanenKecil` (2 Wortel + 1 Tomat).

### D. Cek Cepat Balance Toko Alat Fase 2 (`GPT-BT` §5)
| Alat | Harga | Analisis ROI & Risiko Loop |
|---|---:|---|
| **Kaleng Siram** | 0 | Aman — manual starter. |
| **Gunting** | 35 (5 pakai) | Aman — 7 koin/cabut tanpa refund bibit; anti-bocor. |
| **Cangkul** | 90 (permanen) | Aman — gate murah untuk akses upgrade petak berbayar (`≥300` koin). |
| **Pupuk Biasa** (`+20%`, 1×) | 55 | **Anti-infinite-loop:** Wortel/Tomat untung bersihnya hanya `+7`/`+30`, sehingga memakai pupuk di bibit awal justru **rugi koin**. Baru menguntungkan mulai `Stroberi` (`+700` untung bersih, hemat 60 dtk). |
| **Pupuk Super** (`+50%`, 1×) | 125 | Menguntungkan untuk `Labu` (`+1.700`), `Semangka` (`+8.500`), dan `Cabai` (`+160.000`). |
| **Sprinkler** (`3×3`, 15 mnt) | 230 | Menghemat siram berulang untuk 9 tanaman; wajar sebagai target mid-early setelah upgrade #1. |
| **Potion Growth** (`2×`, 5 mnt) | 200 | Aman selama **tidak bertumpuk** dengan Pupuk/Boost lain (`apply highest active multiplier` wajib dipakai di `ToolShopConfig.luau`). |
| **Potion Luck** (`2× mutasi`, 5 mnt) | 220 | Harga 220 koin cukup menahan spam di early game; di mid/late game aman karena batas `ChanceEmas`/`Pelangi` tetap rendah. |

### E. Sinkronisasi 10 Kode Promo (`GPT-KP`)
- Seluruh 10 kode (`SEEDHUNT1`, `FIRSTHARVEST`, `GROWTOGETHER`, `SEEDCLUB`, `GARDENWAVE`, `PICKDAY`, `CROPFEST`, `BUDDYBLOOM`, `GROWCREW`, `HIDDENSEED`) dikonversi ke `CodeRedeemSystem.luau` (`total 390 koin + 28 💎 + item`, maksimal `1×` per pemain per kode).
- `SEEDHUNT1` diberi flag `tutorialLinked = true`; `HIDDENSEED` memakai `maxUses = 100` dan wajib memeriksa kesiapan lencana `LencanaPenemuBibit` sebelum diaktifkan di server.

---

## 2. Nominal Hadiah 30 Achievement (`GPT-AC`)

Mengacu target `Balance.md`: sumber Achievement + Seed Index memberi rata-rata **~4–5 💎/hari di minggu pertama** (total pencapaian mudah + sedang yang realistis terbuka di 7 hari pertama ≈ **32–36 💎** + koin progresif). Pencapaian end-game (`100M` koin, `30` bibit, `100%` koleksi, `Bos Beruang`) mendapat hadiah besar sebagai milestone jangka panjang tanpa mengacaukan ekonomi awal.

| ID | Kategori | Koin | Berlian | Perkiraan Waktu Buka |
|---|---|---:|---:|---|
| `ach_plant_first` | Farming | 15 | 2 | Menit 1 |
| `ach_plant_10` | Farming | 30 | 3 | Hari 1 |
| `ach_plant_100` | Farming | 120 | 5 | Hari 2–4 |
| `ach_plant_1000` | Farming | 600 | 12 | Minggu 2+ |
| `ach_harvest_first` | Farming | 15 | 2 | Menit 1 |
| `ach_harvest_100` | Farming | 150 | 5 | Hari 2–4 |
| `ach_harvest_1000` | Farming | 750 | 12 | Minggu 2+ |
| `ach_mutation_first` | Farming | 40 | 3 | Menit 3–5 (panen ke-5 Basah) |
| `ach_mutation_5` | Farming | 250 | 8 | Minggu 1–2 |
| `ach_mutation_10` | Farming | 1.000 | 15 | Late-game |
| `ach_coins_1000` | Economy | 50 | 3 | Hari 1 |
| `ach_coins_100000` | Economy | 500 | 8 | Minggu 1–2 |
| `ach_coins_1000000` | Economy | 2.500 | 15 | Mid-game |
| `ach_coins_10000000` | Economy | 10.000 | 25 | Late-game |
| `ach_coins_100000000` | Economy | 25.000 | 40 | End-game |
| `ach_trade_first` | Social | 40 | 3 | Fase 3 |
| `ach_trade_10` | Social | 200 | 8 | Fase 3 |
| `ach_stall_open` | Social | 30 | 2 | Hari 1 |
| `ach_sell_100` | Social | 150 | 5 | Hari 2–5 |
| `ach_rank_top_10` | Social | 500 | 15 | Fase 4 |
| `ach_forest_enter` | Exploration | 100 | 5 | Fase 8 |
| `ach_mutants_10` | Exploration | 350 | 10 | Fase 8 |
| `ach_bear_boss` | Exploration | 1.500 | 25 | Fase 8 |
| `ach_rare_loot_5` | Exploration | 600 | 12 | Fase 8 |
| `ach_clear_areas` | Exploration | 2.000 | 30 | Fase 8 |
| `ach_seeds_10` | Collection | 120 | 5 | Pasca ekspansi bibit |
| `ach_seeds_20` | Collection | 350 | 10 | Pasca ekspansi bibit |
| `ach_seeds_30` | Collection | 800 | 18 | Pasca ekspansi bibit |
| `ach_seeds_common_all` | Collection | 80 | 4 | Hari 1–2 (3 bibit Biasa saat ini) |
| `ach_seeds_all` | Collection | 1.500 | 25 | Mid/Late-game |

- **Ringkasan pencapaian minggu pertama (Fase 1–2 aktif, ~10 achievement mudah):** `ach_plant_first` (2) + `ach_plant_10` (3) + `ach_plant_100` (5) + `ach_harvest_first` (2) + `ach_harvest_100` (5) + `ach_mutation_first` (3) + `ach_coins_1000` (3) + `ach_stall_open` (2) + `ach_sell_100` (5) + `ach_seeds_common_all` (4) = **34 💎 / 7 hari ≈ 4,86 💎/hari** — tepat di target `~4–5 💎/hari` pada `Balance.md`.

---

## 3. Modul Luau Siap Review di `imports/draft/`

| Modul | Status | Ringkasan Perubahan |
|---|---|---|
| `SeedRarity.luau` | Diperbarui | ID #7 diselaraskan ke `Cabai` + alias `Naga`, angka beli/tumbuh/jual pakai `Config.lua`, multiplier rarity aman `1.0/1.25/1.6/2.1`. |
| `CompetitionScoring.luau` | Diperbarui | `getBracketByCoins` pakai total perolehan koin (`0..50.000`), ranking pakai `calculateScore`, hadiah ikut tabel `GPT-BT`. |
| `LoginStreak.luau` | Diperbarui | Hadiah 7 hari diselaraskan ke `545 koin + 25 💎` + item tetap `GPT-BT`. |
| `DailyQuests.luau` | Diperbarui | Pool 8 misi diselaraskan ke `GPT-BT` (`4 💎/misi`, total maks `86 koin + 12 💎/hari`, bonus `PetiPanenKecil`). |
| `CodeRedeemSystem.luau` | Diperbarui | Seluruh 10 kode promo `GPT-KP` + dukungan durasi relatif aktivasi + flag `tutorialLinked`. |
| `ToolShopConfig.luau` | Baru | Tabel 8 alat `GPT-BT` §5 + helper `getHighestGrowthMultiplier` (non-stacking). |
| `AchievementsConfig.luau` | Baru | Tabel 30 achievement `GPT-AC` dengan nominal koin/berlian & helper `claimAchievement`. |
