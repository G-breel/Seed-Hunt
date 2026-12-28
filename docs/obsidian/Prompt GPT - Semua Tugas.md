---
tags: [seed-hunt, delegasi, prompt-gpt]
---
# Prompt GPT — SEMUA Tugas GPT (Fase 0–9)

> Paste "Skill - Codebase Reference.md" dulu di awal sesi, baru paste ini.
> Semua output taruh di `imports/`. Format: `imports/chatgpt-<nama>-<tanggal>.md`

---

## Batch CC-GPT: Tugas CC yang Didelegasikan ke GPT

> CC cuma review. GPT bikin semua content/data-nya.

### CC-1c: Ikon Upload Plan
**File:** `imports/chatgpt-icon-upload-plan-20261228.md`

Scan `imports/ikon/` (31 PNG). Bikin tabel lengkap:
| File | Display Name | Category | Upload As | Used In (module/UI) |
Kategori: Seed, Mutation, Tool, UI, Badge

### CC-1n: Colorblind Check Ikon Mutasi
**File:** `imports/chatgpt-colorblind-check-20261228.md`

Analisis 10 ikon mutasi di `imports/ikon/` (basah, beku, listrik, bintang, emas, pelangi, dll):
- Warna dominan per ikon
- Simulasi deuteranopia + protanopia (describe which pairs look similar)
- Kalau ada yang mirip → suggest shape/pattern overlay per ikon

### CC-5b: Daftar Audio ID
**File:** `imports/chatgpt-audio-ids-20261228.md`

Cari di Roblox Creator Store (atau suggest search terms). List audio per area:
| Area | Jenis | Mood | Suggested Audio Name | Duration |
|---|---|---|---|---|
| Kebun | BGM | Cheerful, farm | — | 2-3 min loop |
| Toko | BGM | Upbeat, shop | — | 1-2 min loop |
| Hutan | BGM | Mysterious, tense | — | 2-3 min loop |
| Combat | BGM | Action, intense | — | 1-2 min loop |
| Panen | SFX | Pop, satisfying | — | <1s |
| Koin | SFX | Ching, coin | — | <1s |
| Mutasi | SFX | Magic, sparkle | — | <1s |
| Cuaca hujan | Ambient | Rain loop | — | loop |
| Cuaca panas | Ambient | Crickets, heat | — | loop |

---

## Batch 1: Data Tables (PRIORITAS PERTAMA)

### GPT-AM: Asset Mapping Table
**File:** `imports/chatgpt-asset-mapping-20261228.md`

Tabel mapping 36 model → penggunaan in-game:

| Model Name | Asset ID | Kategori | Dipakai di Module | Dipakai di Workspace | Notes |
|---|---|---|---|---|---|
| sv-petak-tanah | (dari asset-ids.json) | Kebun | MapLayout, Garden | workspace.Lahan1-6 | Plot tanaman utama |
| ...dst semua 36 |

Kategori: Kebun, Toko, Hutan, Senjata, Dekorasi, Lencana, Mutan, Alat

Referensi asset ID: `imports/model/asset-ids.json`
Model list: sv-akar, sv-batu, sv-batu-lumut, sv-bos-beruang, sv-bunga, sv-gerbang-hutan, sv-jamur, sv-kaleng-siram, sv-kios, sv-laba-laba-mutan, sv-lapak, sv-lencana-berlian, sv-lencana-emas, sv-lencana-master, sv-lencana-perak, sv-lencana-perunggu, sv-pagar, sv-palu, sv-papan-nama, sv-papan-ranking, sv-pedang, sv-petak-spesial, sv-petak-tanah, sv-podium, sv-pohon-hutan-1, sv-pohon-hutan-2, sv-pohon-hutan-3, sv-pohon-kebun, sv-potion, sv-pupuk, sv-semak, sv-semak-duri, sv-serigala-mutan, sv-sprinkler, sv-tongkat, sv-ular-mutan

### GPT-GP: GamePass & DevProduct Master List
**File:** `imports/chatgpt-gamepass-devproduct-20261228.md`

Scan semua draft module untuk menemukan semua GamePass dan DevProduct yang dibutuhkan:
- `GamePassHandler.luau` — GamePass list
- `ReceiptHandler.luau` — DevProduct list  
- `DiamondEconomy.luau` — Diamond packages
- `GiftingSystem.luau` — Gift wrapping?

Format:

**GamePass:**
| Nama | Harga Robux (suggested) | Efek | Dipakai di Module | Permanent? |
|---|---|---|---|---|
| VIP | 499 | 2x koin, petak spesial bonus | GamePassHandler | Ya |
| Auto Harvest | 299 | Panen otomatis saat matang | GamePassHandler | Ya |
| Extra Plots | 199 | +2 lahan | GamePassHandler, Garden | Ya |
| ...dst |

**DevProduct (bisa beli berkali-kali):**
| Nama | Harga Robux (suggested) | Reward | Dipakai di Module |
|---|---|---|---|
| 100 Diamond | 49 | 100 diamond | ReceiptHandler, DiamondEconomy |
| 500 Diamond | 199 | 500 diamond | ReceiptHandler, DiamondEconomy |
| Skip Restock | 25 | Reset timer toko | ReceiptHandler, SeedShop |
| ...dst |

### GPT-PF: Proofread All Strings
**File:** `imports/chatgpt-proofread-20261228.md`

Review semua string di:
1. `src/shared/Strings.lua` (existing, 90+ key ID+EN)
2. `imports/draft/LocalizationEntries.luau` (170+ entry ID+EN)
3. Semua `imports/chatgpt-strings-*.md` files

Checklist:
- Typo bahasa Indonesia dan Inggris
- Konsistensi tone (casual, cocok anak 10-15 tahun, kayak game Roblox)
- Placeholder `%s`, `%d`, `{variable}` konsisten format
- Nama bibit konsisten (Wortel = Carrot, bukan Carrot/carrots/CARROT)
- Nama mutasi konsisten
- Tidak ada string yang kehilangan terjemahan (ID ada tapi EN tidak, atau sebaliknya)

Output: list koreksi per file, format:
```
File: Strings.lua
Key: err_notready
ID sekarang: "Data belum siap, tunggu sebentar"
ID fix: — (ok)
EN sekarang: "Data not ready, please wait"
EN fix: — (ok)
```

---

## Batch 2: UI & UX Content

### GPT-UI: UI Copy Lengkap Semua Screen
**File:** `imports/chatgpt-ui-copy-semua-20261228.md`

Tulis semua teks/label/button/tooltip untuk setiap screen UI game. Format per screen:

**Toko Alat:**
| Element | Key | ID | EN |
|---|---|---|---|
| Title | toolshop_title | Toko Alat | Tool Shop |
| Sprinkler name | tool_sprinkler | Sprinkler | Sprinkler |
| Sprinkler desc | tool_sprinkler_desc | Siram 4 petak sekaligus (5 menit) | Waters 4 plots at once (5 min) |
| ...dst |

Screens yang butuh copy:
1. Toko Alat — 4 alat: Sprinkler, Pupuk, Potion, Kaleng Siram
2. Trade UI — semua status, konfirmasi, warning
3. Leaderboard/Ranking — tab names, timer, header
4. Achievement popup — nama + deskripsi per achievement
5. Login streak — day labels, reward descriptions
6. Daily quest — 10+ template quest description
7. GamePass shop — nama + deskripsi per pass
8. Gift UI — kirim/terima/inbox labels
9. Redeem code UI — labels, success/error messages
10. Report/block UI — konfirmasi, reason options
11. Hutan UI — HP, loot, zone names
12. PvP UI — challenge, countdown, result
13. Event banner — per event (Ramadan, Halloween, Natal)

### GPT-NPC2: NPC Dialog Lengkap
**File:** `imports/chatgpt-npc-dialog-lengkap-20261228.md`

Extend `imports/chatgpt-npc-dialog-20261227.md`. Tambah dialog untuk:
1. **Pak Tani** (tutorial guide) — dialog per tutorial step (8 steps), plus idle chatter (5 random)
2. **Penjaga Toko** — greeting, stok habis, restock soon, rare seed available
3. **Penjaga Lapak** — greeting, encourage selling, congratulate big sale
4. **Penjaga Hutan** — warning sebelum masuk, tip combat, congratulate kill
5. **NPC Event** — dialog per event season

Format per NPC:
| Trigger | ID | EN |
|---|---|---|
| FirstVisit | Selamat datang di Kebun Mutan! Aku Pak Tani. | Welcome to Seed Hunt! I'm Farmer Joe. |
| IdleChat1 | Cuaca hari ini cerah, cocok buat nanam! | Nice weather today, perfect for planting! |
| ...dst |

---

## Batch 3: Achievement & Quest Data

### GPT-ACH: Achievement Master List
**File:** `imports/chatgpt-achievements-20261228.md`

List semua achievement (30+), grouped by fase:

| ID | Nama (ID) | Nama (EN) | Deskripsi (ID) | Deskripsi (EN) | Kondisi | Reward | Badge ID |
|---|---|---|---|---|---|---|---|
| ach_first_plant | Petani Pemula | Beginner Farmer | Tanam bibit pertamamu | Plant your first seed | plants >= 1 | 10 koin | TODO |
| ach_first_harvest | Panen Pertama | First Harvest | Panen hasil pertama | Harvest your first crop | harvests >= 1 | 25 koin | TODO |
| ach_rich | Kaya Raya | Filthy Rich | Kumpulkan 100.000 koin | Collect 100,000 coins | coins_total >= 100000 | 1000 koin | TODO |
| ach_rainbow | Pemburu Pelangi | Rainbow Hunter | Dapatkan tanaman pelangi | Get a rainbow plant | has_rainbow == true | 500 diamond | TODO |
| ...dst 30+ achievement |

Kategori: Pemula, Kebun, Mutasi, Kompetisi, Ekonomi, Hutan, Koleksi, Sosial

### GPT-QST: Daily Quest Templates
**File:** `imports/chatgpt-quests-20261228.md`

15+ template quest yang di-random setiap hari:

| ID | Deskripsi (ID) | Deskripsi (EN) | Kondisi | Reward |
|---|---|---|---|---|
| q_plant_5 | Tanam 5 bibit | Plant 5 seeds | plant_count >= 5 | 50 koin |
| q_harvest_10 | Panen 10 tanaman | Harvest 10 plants | harvest_count >= 10 | 100 koin |
| q_sell_1000 | Jual panen senilai 1000 koin | Sell harvest worth 1000 coins | sell_value >= 1000 | 200 koin |
| q_mut_any | Dapatkan 1 tanaman bermutasi | Get 1 mutated plant | mut_count >= 1 | 50 diamond |
| ...dst 15+ template |

### GPT-STR: Login Streak Rewards
**File:** `imports/chatgpt-streak-rewards-20261228.md`

| Hari | Reward | Deskripsi (ID) | Deskripsi (EN) |
|---|---|---|---|
| 1 | 50 koin | 50 koin | 50 coins |
| 2 | 100 koin | 100 koin | 100 coins |
| 3 | 1 Stroberi seed | Bibit Stroberi gratis! | Free Strawberry seed! |
| 4 | 200 koin | 200 koin | 200 coins |
| 5 | 1 Potion | Potion gratis! | Free Potion! |
| 6 | 500 koin | 500 koin | 500 coins |
| 7 | 50 diamond + 1 Semangka seed | Jackpot! 50 diamond + bibit Semangka | Jackpot! 50 diamonds + Watermelon seed |

### GPT-KP2: Kode Promo Lengkap
**File:** `imports/chatgpt-kode-promo-lengkap-20261228.md`

Extend `imports/chatgpt-kode-promo-20261227.md`. Tambah:
- 10 kode launch (LAUNCH2027, SEEDHUNT, dll)
- 5 kode event per season (RAMADAN2027, HALLOWEEN2027, NATAL2027)
- 3 kode kolaborasi (placeholder)
- Format: | Kode | Reward | Max Uses | Expire |

---

## Batch 4: Marketing & Publish

### GPT-MKT: Marketing Copy
**File:** `imports/chatgpt-marketing-lengkap-20261228.md`

1. **Game description (ID + EN)** — 1000 karakter untuk Roblox game page. Fun, hook anak 10-15 tahun.
2. **Social media posts** — 5 tweet/post untuk launch (ID + EN)
3. **Update log template** — Format per update: "Apa yang baru di Seed Hunt v0.X"
4. **Grup Roblox description** — Deskripsi grup

### GPT-ICON: Ikon & Thumbnail Spec
**File:** `imports/chatgpt-icon-spec-20261228.md`

Kalau belum pernah bikin (cek `imports/ikon/`):
1. **Game icon 512x512** — Deskripsi visual detail untuk DALL-E: tanaman cerah, stud-voxel style, logo "Seed Hunt"
2. **3 Thumbnail 1920x1080** — Per thumbnail: scene description untuk DALL-E
3. **Badge icons per achievement** — Deskripsi visual 30+ badge

Kalau sudah ada di `imports/ikon/`: skip, bilang sudah ada.

---

## Batch 5: Balance & Testing

### GPT-BAL: Balance Audit
**File:** `imports/chatgpt-balance-audit-20261228.md`

Review semua angka ekonomi dari `Config.lua` + draft modules:
1. **Koin flow**: income per jam per tier pemain (pemula/mid/end). Apakah ada bottleneck?
2. **Diamond flow**: sumber (streak, quest, achievement) vs penyerap (shop, skip, cosmetic). Surplus atau deficit?
3. **Tool ROI**: Harga alat vs tambahan income. Worth it?
4. **GamePass value**: Harga Robux vs keuntungan in-game. Fair?
5. **Trade exploit**: Bisa transfer koin via trade? Bisa dupe item?
6. **Red flags**: Infinite money loop? Dead-end player state?

### GPT-TST: Test Scenario Master List
**File:** `imports/chatgpt-test-scenarios-20261228.md`

Extend `imports/chatgpt-test-cases-20261227.md`. Tambah test per fase:

| Fase | Test | Expected | Edge Case |
|---|---|---|---|
| 1 | Plant seed on full garden | Error "Kebun penuh" | Try plant saat exactly at cap |
| 2 | Buy seed with 0 coins | Error "Koin tidak cukup" | Buy saat exactly equal |
| 3 | Trade with yourself | Tidak bisa | Trade saat partner disconnect |
| ...dst per sistem per fase |

---

## Urutan Kerja

1. **Sekarang**: Batch 1 (asset mapping, gamepass list, proofread)
2. **Lalu**: Batch 2 (UI copy, NPC dialog)
3. **Lalu**: Batch 3 (achievements, quests, streak, promo codes)
4. **Lalu**: Batch 4 (marketing, icon spec)
5. **Terakhir**: Batch 5 (balance audit, test scenarios)

**Report progress**: Setelah selesai tiap batch, bilang ke user untuk di-forward ke CC.
