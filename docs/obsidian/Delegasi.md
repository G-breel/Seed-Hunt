---
tags: [seed-hunt, delegasi]
---
# Delegasi — Tugas Lengkap AG & GPT

> Paste konteks proyek dulu di awal sesi mereka. Ada di `docs/panduan-delegasi.md` bagian "Konteks proyek".
> Aturan: sampai Ronde 10, **hanya Claude Code yang edit file di `src/`**. Mulai Ronde 11 (atas perintah user), AG yang edit `src/`. GPT taruh hasil di `imports/`.

## Tools yang Dipakai

| AI | Tool | Detail |
|---|---|---|
| **Anti-Gravity (Gemini)** | **Blender CLI** headless | `F:\apk\blender\blender.exe --background --python script.py` · Blender 5.3.1 · Script Python + export FBX |
| **Anti-Gravity** | **Code review** manual | Baca file `src/`, tulis temuan di markdown |
| **Anti-Gravity** | **Balance design** | Spreadsheet/tabel di markdown |
| **ChatGPT Plus** | **DALL-E** (image gen) | Generate ikon PNG 512×512, latar transparan |
| **ChatGPT Plus** | **Copywriting** | Tulis strings UI, deskripsi, marketing dalam tabel markdown |
| **Claude Code** | **Roblox Studio MCP** | Edit kode, import aset ke Studio, playtest |
| **Claude Code** | **ForgeGUI MCP** | Bikin UI (HUD, toko, inventori) |
| **Claude Code** | **Git** | Commit, branch, PR |

---

## Sisa Tugas

### Anti-Gravity
| ID | Tugas | Fase | Status |
|---|---|---|---|
| AG-SV | Bikin ulang SEMUA model stud-voxel (Ronde 2) | 1–8 | ✅ 36 GLB di imports/model/ |
| AG-D1 | Draft Luau: kelangkaan bibit config table | 1 | ✅ imports/draft/SeedRarity.luau |
| AG-D2 | Draft: compile LocalizationTable dari string GPT | 1 | ✅ imports/draft/LocalizationEntries.luau |
| AG-D3 | Draft Luau: sistem mutasi module | 3 | ✅ imports/draft/MutationSystem.luau |
| AG-D4 | Draft Luau: cuaca acak server module | 3 | ✅ imports/draft/WeatherSystem.luau |
| AG-D5 | Draft: rumus skor + bracket tier kompetisi | 4 | ✅ imports/draft/CompetitionScoring.luau |
| AG-D6 | Draft Luau: login streak 7 hari | 7 | ✅ imports/draft/LoginStreak.luau |
| AG-D7 | Draft Luau: misi harian module | 7 | ✅ imports/draft/DailyQuests.luau |
| AG-D8 | Draft Luau: sistem kode redeem | 7 | ✅ imports/draft/CodeRedeemSystem.luau |
| AG-D9 | Draft Luau: toko bibit (stok rotasi 5–10 mnt, seed global) | 2 | ✅ imports/draft/SeedShop.luau |
| AG-D10 | Draft Luau: toko alat (sprinkler, pupuk, potion, kaleng) | 2 | ✅ imports/draft/ToolShop.luau |
| AG-D11 | Draft Luau: anti-macet (koin < termurah → bibit gratis) | 2 | ✅ imports/draft/SafetyNet.luau |
| AG-D12 | Draft Luau: ProcessReceipt idempotent | 2 | ✅ imports/draft/ReceiptHandler.luau |
| AG-D13 | Draft Luau: PolicyService cek item acak + tampilkan peluang | 2 | ✅ imports/draft/PolicyCheck.luau |
| AG-D14 | Draft Luau: sumber & penyerap diamond | 2 | ✅ imports/draft/DiamondEconomy.luau |
| AG-D15 | Draft Luau: trade 2 pihak (konfirmasi, ID unik, cooldown) | 3 | ✅ imports/draft/TradeSystem.luau |
| AG-D16 | Draft Luau: visual mutasi (warna, size, ParticleEmitter) | 3 | ✅ imports/draft/MutationVisuals.luau |
| AG-D17 | Draft Luau: highlight hover/pegang (batas ±31/client) | 3 | ✅ imports/draft/HighlightManager.luau |
| AG-D18 | Draft Luau: OrderedDataStore + MemoryStore leaderboard | 4 | ✅ imports/draft/LeaderboardStore.luau |
| AG-D19 | Draft Luau: penjurian mingguan (lock, finalisasi, hadiah) | 4 | ✅ imports/draft/WeeklyJudging.luau |
| AG-D20 | Draft Luau: GamePass + DevProduct handler | 6 | ✅ imports/draft/GamePassHandler.luau |
| AG-D21 | Draft Luau: gifting system (hadiah tertunda) | 6 | ✅ imports/draft/GiftingSystem.luau |
| AG-D22 | Draft Luau: TextChatService + filter | 7 | ✅ imports/draft/ChatSetup.luau |
| AG-D23 | Draft Luau: report/block pemain | 7 | ✅ imports/draft/ReportBlock.luau |
| AG-D24 | Draft Luau: analytics ScriptContext.Error logging | 7 | ✅ imports/draft/AnalyticsLogger.luau |
| AG-D25 | Draft Luau: matchmaking hutan (MemoryStore + ReserveServer) | 8 | ✅ imports/draft/ForestMatchmaking.luau |
| AG-D26 | Draft Luau: bibit liar per zona + respawn | 8 | ✅ imports/draft/WildSeeds.luau |
| AG-D27 | Draft Luau: combat mutan + bos (melee kartun) | 8 | ✅ imports/draft/CombatSystem.luau |
| AG-D28 | Draft Luau: PvP zona aman, bracket ±1, cooldown | 8 | ✅ imports/draft/PvPSystem.luau |
| AG-D29 | Draft Luau: server validasi (kecepatan, jarak, serangan) | 8 | ✅ imports/draft/ServerValidation.luau |
| AG-D30 | Draft Luau: event mingguan + bibit musiman | 9 | ✅ imports/draft/EventSystem.luau |
| AG-T1 | Unit test tiap draft module (TestEZ) | all | ✅ 32 test di imports/draft/tests/ |
| AG-T2 | Rojo project.json: tambah semua module baru | 1 | ✅ imports/draft/rojo-additions.json |
| AG-T3 | Integration glue: RemoteEvent/Function daftar per module | all | ✅ imports/draft/RemoteRegistry.luau |
| AG-T4 | Map layout script: posisi semua model di workspace | 1 | ✅ imports/draft/MapLayout.luau |
| AG-T5 | selene.toml + .stylua.toml config | 0 | ✅ imports/draft/selene.toml + .stylua.toml |
| AG-T6 | Cari audio ID dari Creator Store per area (kebun, toko, hutan, bos) | 5 | ✅ imports/draft/AudioAssets.luau |
| AG-T7 | Balance audit: semua angka ekonomi dalam 1 spreadsheet | 2 | ✅ imports/draft/BalanceSheet.luau |
| AG-T8 | Upgrade semua draft: ganti placeholder comment → real require path | all | ✅ wiring selesai di semua 36 module |
| AG-R1 | Review kode Fase 1 | 1 | ⏳ nunggu CC Fase 1 |
| AG-N | Review balance Fase 2 | 2 | 🔒 nunggu CC Fase 2 |
| AG-R2 | Review kode Fase 2 | 2 | 🔒 |
| AG-R3 | Review kode Fase 3 | 3 | 🔒 |
| AG-R4 | Review kode Fase 4 | 4 | 🔒 |
| AG-R5 | Review kode Fase 5 | 5 | 🔒 |
| AG-R8 | Review kode Fase 8 | 8 | 🔒 |

### ChatGPT Plus
| ID | Tugas | Fase | Status |
|---|---|---|---|
| GPT-IK | Ikon mutasi (DALL-E, 64×64, buta warna friendly) | 2 | ✅ 10 ikon di imports/ikon/ |
| GPT-ON | String onboarding / tutorial step-by-step | 1 | ✅ chatgpt-strings-onboarding |
| GPT-DA | Deskripsi alat (tooltip sprinkler, pupuk, potion, dll) | 2 | ✅ chatgpt-strings-deskripsi-alat |
| GPT-AC | Achievement names & descriptions | 4 | ✅ chatgpt-strings-achievement |
| GPT-BT | Data tables: kelangkaan bibit, reward streak/quest/bracket | 1 | ✅ chatgpt-data-balance |
| GPT-KP | Daftar kode promo + reward per kode | 7 | ✅ chatgpt-kode-promo |
| GPT-TR | String trade UI (konfirmasi, peringatan, status) | 3 | ✅ chatgpt-strings-lanjutan |
| GPT-CU | String cuaca (pengumuman, efek, transisi) | 3 | ✅ chatgpt-strings-lanjutan |
| GPT-KO | String kompetisi detail (bracket, penjurian, hadiah) | 4 | ✅ chatgpt-strings-lanjutan |
| GPT-EF | String efek polish (panen pop, combo, mutasi langka) | 5 | ✅ chatgpt-strings-lanjutan |
| GPT-GP | String Game Pass & Dev Product (nama, deskripsi, konfirmasi beli) | 6 | ✅ chatgpt-strings-lanjutan |
| GPT-GF | String gifting (kirim hadiah, terima, notifikasi) | 6 | ✅ chatgpt-strings-lanjutan |
| GPT-HT | String hutan (zona, mutan, bos, loot, PvP) | 8 | ✅ chatgpt-strings-lanjutan |
| GPT-EV | String event musiman (Ramadan, Halloween, Natal, mingguan) | 9 | ✅ chatgpt-strings-lanjutan |
| GPT-IC | Ikon game 512×512 + 3 thumbnail (DALL-E) | 7 | ✅ imports/ikon/ |
| GPT-SU | String suara/musik (nama track, deskripsi mood per area) | 5 | ✅ chatgpt-strings-lanjutan |
| GPT-LT | LocalizationTable CSV (siap import, bukan markdown) | 1 | ✅ selesai |
| GPT-US | UI spec detail per screen (ukuran, warna, posisi, ForgeGUI-ready) | 5 | ✅ chatgpt-ui-spec |
| GPT-TC | Test case checklist per sistem (happy path + edge case) | all | ✅ selesai |
| GPT-EB | Edge case & bug list per sistem (apa yg bisa salah) | all | ✅ selesai |
| GPT-NP | NPC dialog: pedagang toko, penjaga hutan, narrator tutorial | 1 | ✅ chatgpt-npc-dialog |
| GPT-PF | Proofread semua string | 5 | ✅ draf ditinjau; cek UI setelah integrasi |

### Semua model Blender Fase 1–4 dan string GPT Fase 1–4+7 sudah ✅.

---

## Ronde 2 — Bikin Ulang Semua Model (pakai LihFolk Stud-Voxel Skill)

> Semua model Ronde 1 **jauh dari style**. Bikin ulang pakai skill `lihfolk-stud-voxel` supaya style-nya kayak GAG (Grow A Garden): stud-voxel, blocky, ada studs, detail tinggi.

---

### Setup untuk Anti-Gravity

Skill folder: `C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel\`

1. Baca `SKILL.md` di folder itu
2. Lihat contoh di `examples/previews/` untuk referensi visual
3. Copy contoh terdekat dari `examples/brick/`, edit sesuai kebutuhan
4. Run: `powershell -File "<skill>\scripts\run_brick.ps1" <file.py>`
5. Export: otomatis ke `out_<file>/` (sheet.png + .glb)
6. Pindahkan hasil ke `imports/model/`

**Stud texture:** `<skill>\assets\roblox_square_studs.png` (set `STUD_PNG` di setiap file)

**Blender:** `F:\apk\blender\blender.exe` (headless only, `--background`)

---

### Prompt untuk Anti-Gravity (copy semua di bawah ini)

```
BIKIN ULANG SEMUA MODEL — PAKAI LIHFOLK STUD-VOXEL SKILL

Semua model sebelumnya TIDAK cocok dengan style game.
Bikin ulang SEMUA pakai skill LihFolk Stud-Voxel.

=== SKILL ===
Folder skill: C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel\
Baca SKILL.md di folder itu dulu. Lihat contoh di examples/previews/ untuk referensi visual.
Blender: F:\apk\blender\blender.exe
Stud texture: <skill>\assets\roblox_square_studs.png

=== STYLE TARGET ===
Stud-voxel seperti Grow A Garden (GAG): blocky, ada studs di permukaan, detail tinggi, warna cerah.
BUKAN smooth low-poly. BUKAN chibi. Stud-voxel = setiap permukaan punya studs kotak Roblox.

=== PIPELINE PER TIPE MODEL ===

BANGUNAN → copy dari examples/brick/shop_brick.py (atau gate_brick.py / tower_brick.py)
- Pakai bld.Grid, R=3 fine bricks
- Plinth + walls (pat='stone'/'plank'/'log') + roof (shingle, overhang)
- Window = recessed glow pane + frame + mullion + sill
- Door ≥ 8 studs tinggi x 5 lebar
- Detail di fine bricks: trims, roof rows, door planks, props
- Run: powershell -File "<skill>\scripts\run_brick.ps1" <file.py>

PROPS/DEKORASI → copy dari examples/brick/props_brick.py
- Pohon = tapered trunk + root flare + bark rows + leaf clumps (blob, shaded dark underside -> light top)
- Batu = blob lumpy, bukan smooth sphere
- Semua duduk di mossy base disc (grass_base)
- Items kecil (alat, senjata) = blob / fshape / traced
- Run: powershell -File "<skill>\scripts\run_brick.ps1" <file.py> -- render <Prop>

CREATURE/MUTAN → copy dari examples/brick/ (closest match)
- Serigala → copy war_rhino_brick.py atau swamp_croc_brick.py
- Laba-laba → copy scorpion_king atau venom_widow
- Ular → copy swamp_croc
- Bos beruang → copy frost_mammoth (heavy boss)
- Sculpt anatomy: sd_ell + smin, stepped bricks
- Eyes: recessed, flush, glowing, ONE flat glow colour
- Always rigged (brick_rig.py)
- Run: powershell -File "<skill>\scripts\run_brick.ps1" <file.py>

=== PALET WARNA GAME ===
| Nama | Hex | Pakai di |
|---|---|---|
| Tanah | #6B4423 | Petak, jalanan |
| Tanah gelap | #52341A | Garis petak |
| Rumput | #7CC35A | Tepi petak, lantai kebun |
| Daun | #4CAF50 | Semak, daun tanaman |
| Kayu | #B07A4A | Pagar, meja, tiang |
| Krem | #FFF4DC | Papan nama, sign |
| Oranye | #FF9A3C | Aksen, wortel |
| Merah tua | #C0392B | Atap lapak |
| Hijau tua | #2E7D32 | Atap toko |
| Batu abu | #808080 | Batu dekorasi |
| Emas | #FFD23F | Bunga, aksen |
| Hutan gelap | #3E2723 | Batang pohon hutan |
| Hutan daun | #1B5E20 | Daun pohon hutan |
| Neon hijau | #76FF03 | Jamur, laba-laba accent |
| Mutan abu | #37474F | Serigala mutan |
| Mutan ungu | #4A148C | Laba-laba mutan |
| Mutan merah | #F44336 | Mata mutan, luka |
| Kristal biru | #42A5F5 | Tongkat sihir |
| Potion biru | #A8E6FF | Botol potion |

Gunakan ≤16 warna per model (aturan skill). Ambil dari palet di atas, tambah tones (gelap/terang) sesuai kebutuhan.

=== DAFTAR MODEL (36 file) ===

Semua output ke imports/model/ — timpa file lama.
Nama file script: imports/model/sv-[nama].py (prefix "sv" = stud-voxel)
Output GLB: out_sv-[nama]/sv-[nama]_rig.glb (otomatis dari skill)
Sheet preview: out_sv-[nama]/sheet.png

--- BANGUNAN (copy shop_brick.py / gate_brick.py) ---

1. sv-lapak — Lapak jual (selling stall)
   Copy: shop_brick.py, skala lebih kecil
   - ±15×12 studs footprint, ±10 studs tinggi
   - Meja kayu (#B07A4A), atap merah tua (#C0392B) shingle + overhang
   - Counter depan, papan krem (#FFF4DC) + coin ring emas
   - Barrel dan crate props di samping
   - 2 lantern posts di depan (glow warm)

2. sv-kios — Kios toko bibit (seed shop)
   Copy: shop_brick.py
   - ±20×15 studs footprint, ±12 studs tinggi
   - Rangka kayu (#B07A4A), atap hijau tua (#2E7D32) shingle
   - Rak 3 tingkat di belakang counter
   - Window glow (warm), papan nama krem + sign
   - Flower boxes di depan jendela

3. sv-gerbang-hutan — Gerbang hutan (locked gate)
   Copy: gate_brick.py
   - ±20 studs lebar, ±15 studs tinggi
   - Kayu gelap (#5D4037) + stone base (#808080)
   - Palang silang + rantai + gembok
   - Ivy/tanaman merambat (#1B5E20) di sisi
   - Misterius tapi tetap blocky/stud-voxel
   - Glow: mata di celah (subtle, hijau)

4. sv-papan-ranking — Papan peringkat 3D
   Copy: shop_brick.py (simpler)
   - ±25×20 studs, papan besar
   - Rangka kayu (#B07A4A), permukaan krem (#FFF4DC)
   - 3 slot atas: emas/perak/perunggu frame
   - Glow pada slot #1 (emas)

--- PROPS KEBUN (copy props_brick.py) ---

5. sv-petak-tanah — Petak tanah 4×4 stud (10×10 fine bricks)
   - Tanah (#6B4423) dengan tepi rumput (#7CC35A)
   - Grid garis gelap (#52341A)
   - Duduk di grass base tipis

6. sv-pagar — Pagar lahan (segment 1 sisi, 29 studs = ±12 units)
   - Tiang kayu (#B07A4A) setiap 4 studs, 2 rel horizontal
   - Modular: buat 1 segment lurus + 1 corner piece
   - Gap pintu di tengah

7. sv-papan-nama — Papan nama lahan
   - Tiang kayu + papan krem (#FFF4DC)
   - ±7 studs tinggi, sign ±7×3 studs
   - Grass base

8. sv-podium — Podium 3 tingkat
   - Gold (#FFD700) / Silver (#C0C0C0) / Bronze (#CD7F32)
   - ±10 studs lebar, ±5 studs tinggi
   - Grass base

9. sv-petak-spesial — Petak kompetisi
   - Seperti petak biasa + ring emas (#FFD700) + glow subtle
   - Sedikit lebih tinggi

10. sv-batu — Batu dekorasi
    - Abu (#808080), lumpy blob + moss (#7CC35A) di atas
    - ±5 studs, grass base

11. sv-semak — Semak
    - 2-3 leaf clumps (#4CAF50 shaded), grass base
    - ±4 studs

12. sv-bunga — Bunga
    - Batang hijau + kelopak kuning (#FFD23F), ±2.5 studs
    - Grass base

13. sv-pohon-kebun — Pohon kebun (1 oak style)
    - Copy oak() dari props_brick.py
    - Pakai palet game: bark (#B07A4A), leaf (#4CAF50 → #7CC35A → #2E7D32)
    - ±15 studs tinggi

--- ALAT (copy props_brick.py, kecil) ---

14. sv-sprinkler — Sprinkler
    - Tiang abu (#808080) + kepala penyiram, ±4 studs tinggi
    - Blob atau fshape

15. sv-pupuk — Karung pupuk
    - Blob cokelat (#B07A4A) + label hijau (#4CAF50), ±2.5 studs

16. sv-potion — Botol potion
    - Biru muda (#A8E6FF), tutup kayu (#B07A4A), ±4 studs tinggi
    - Glow subtle pada cairan

17. sv-kaleng-siram — Kaleng siram
    - Hijau (#4CAF50), bentuk gemuk + corong, ±5 studs

--- LENCANA (copy props_brick.py, traced atau fshape, 5 file) ---

18. sv-lencana-perunggu — Shield shape, #CD7F32, ±2.5 studs
19. sv-lencana-perak — Shield + star, #C0C0C0
20. sv-lencana-emas — Shield + 2 stars, #FFD700, glow subtle
21. sv-lencana-berlian — Crystal/diamond shape, #7FDBFF, glow
22. sv-lencana-master — Crown shape, #FF4D6D, glow strong

--- POHON HUTAN (copy props_brick.py tree functions) ---

23. sv-pohon-hutan-1 — Lebar, batang (#3E2723), daun (#1B5E20), ±20 studs
24. sv-pohon-hutan-2 — Ramping tinggi, daun ungu (#4A148C), ±25 studs
25. sv-pohon-hutan-3 — Bengkok pendek, daun merah (#B71C1C), ±15 studs

--- DEKORASI HUTAN (copy props_brick.py) ---

26. sv-jamur — Neon (#76FF03), glow, topi lebar, ±2 studs
27. sv-akar — Cokelat gelap (#3E2723), melintang, ±10 studs
28. sv-batu-lumut — Abu (#616161) + hijau (#2E7D32), ±5 studs
29. sv-semak-duri — Hijau tua (#1B5E20) + duri, ±4 studs

--- CREATURE MUTAN (copy closest brick example, RIGGED) ---

30. sv-serigala-mutan
    Copy: war_rhino_brick.py atau swamp_croc_brick.py
    - Abu gelap (#37474F), mata merah glow (#F44336)
    - ±7.5 studs panjang, proportional wolf anatomy
    - Rig: root, body, head, jaw, 4 legs, tail

31. sv-laba-laba-mutan
    Copy: venom_widow_brick.py atau scorpion_king_brick.py
    - Ungu (#4A148C), kaki neon (#76FF03)
    - ±5 studs, 8 kaki
    - Rig: root, body, head, 8 legs

32. sv-ular-mutan
    Copy: swamp_croc_brick.py (panjang)
    - Hijau gelap (#1B5E20), sisik emas (#FFD23F)
    - ±10 studs panjang
    - Rig: root, body segments (chain), head, jaw

33. sv-bos-beruang
    Copy: frost_mammoth_brick.py (heavy boss)
    - BESAR: ±15 studs tinggi (berdiri)
    - Hitam (#212121), bekas luka merah (#F44336), mata kuning glow (#FFEB3B)
    - Menacing stance, bukan chibi
    - Rig: root, body, head, jaw, 4 legs, 2 arms

--- SENJATA (copy props_brick.py, traced atau fshape) ---

34. sv-pedang — Kayu (#B07A4A) + blade abu (#9E9E9E), ±7.5 studs
35. sv-palu — Kepala batu (#808080) + gagang kayu, ±6 studs
36. sv-tongkat — Kayu gelap (#5D4037) + kristal biru glow (#42A5F5), ±9 studs

Perangkap skip — bikin dari Part di Studio lebih gampang.

=== WORKFLOW ===
1. Baca SKILL.md
2. Lihat examples/previews/ untuk referensi look
3. Per model: copy contoh terdekat, edit, run, cek sheet.png
4. Kalau bisa paralel: 1 background agent per model (lihat SKILL.md "Many models")
5. Setelah semua: pindahkan .glb dan sheet.png ke imports/model/
6. Laporkan: nama file, sheet path, score /10, kekurangan

=== URUTAN PRIORITAS ===
Kerjain yang Fase 1 dulu (1–13), lalu Fase 2 (14–17), Fase 4 (18–22), terakhir Fase 8 (23–36).
Kalau bisa paralel, jalankan beberapa sekaligus.
```

---

## Ronde 2.5 — AG: Draft Luau Modules

> AG bikin draft module Luau, taruh di `imports/draft/`. CC review + pindah ke `src/`.
> AG TIDAK edit `src/` langsung. Semua draft pakai `--!strict`.

### Prompt untuk Anti-Gravity — Draft Modules (copy semua di bawah ini)

```
DRAFT LUAU MODULES — SEED HUNT

Kamu bikin draft module Luau untuk game Seed Hunt.
ATURAN: taruh semua file di imports/draft/, JANGAN edit src/.
CC (Claude Code) yang review dan integrasikan ke src/.
Semua module pakai --!strict, type annotations, return table.

Referensi arsitektur:
- Data player: ProfileStore (sudah setup di src/server/ProfileManager)
- Config: ConfigService (sudah setup di src/shared/Config)
- Remotes: src/shared/Remotes (sudah ada pattern)

=== AG-D1: Kelangkaan Bibit Config ===
File: imports/draft/SeedRarity.luau

Tabel config 7 bibit × 4 tier rarity:
| Bibit | Biasa % | Langka % | Epik % | Legenda % |
|---|---|---|---|---|
| Wortel | 60 | 25 | 12 | 3 |
| Tomat | 55 | 28 | 13 | 4 |
| Jagung | 50 | 30 | 15 | 5 |
| Stroberi | 45 | 30 | 18 | 7 |
| Semangka | 40 | 30 | 20 | 10 |
| Labu | 35 | 30 | 22 | 13 |
| Naga | 25 | 30 | 28 | 17 |

Include: nama ID+EN, harga jual base per rarity, waktu tumbuh (detik),
fungsi rollRarity(seedName) → rarity string.

=== AG-D2: LocalizationTable Compiler ===
File: imports/draft/LocalizationEntries.luau

Compile semua string dari imports/chatgpt-strings-*.md ke format:
{ {Key, Source (EN), id (ID), Values = {}} }
Siap di-insert ke LocalizationTable via script.

=== AG-D3: Sistem Mutasi ===
File: imports/draft/MutationSystem.luau

10 mutasi: Gigantisme, Kerdil, Bercahaya, Beracun, Kristal, Api, Es, Emas, Bayangan, Pelangi.
Per mutasi: nama, multiplier harga, chance (%), visual hint (warna, particle, size scale).
Multi-mutasi: max 3, chance berkurang 50% per stack.
Fungsi: rollMutation(seedName, luckMultiplier) → {mutations}, getTotalMultiplier(mutations) → number.

=== AG-D4: Cuaca Server ===
File: imports/draft/WeatherSystem.luau

3 cuaca: Hujan (+20% growth), Badai (-10% growth +2x mutasi), Meteor (1 petak random bonus).
Cycle: 5 menit per cuaca, transisi 30 detik, announce sebelum ganti.
Fungsi: getCurrentWeather(), getNextWeather(), getTimeRemaining().
Server-side only, broadcast ke client via remote.

=== AG-D5: Skor Kompetisi + Bracket ===
File: imports/draft/CompetitionScoring.luau

Skor = floor(log10(hargaJual * rarityMultiplier * mutationMultiplier) * 1000).
5 bracket: Perunggu(<1000), Perak(1000-4999), Emas(5000-14999), Berlian(15000-49999), Master(50000+).
Hadiah partisipasi + ranking top 3 per bracket.
Fungsi: calculateScore(harvest), getBracket(score), getRewards(bracket, rank).

=== AG-D6: Login Streak ===
File: imports/draft/LoginStreak.luau

7 hari streak, miss = reset. Reward per hari: [1000 coin, 50 gem, 1 egg, 1 potion, 2x speed 24h, 150 gem, 1 Royal Chest].
Cek lastLoginDate vs hari ini (UTC).
Fungsi: checkStreak(profile) → {day, reward, isReset}, claimReward(profile).

=== AG-D7: Misi Harian ===
File: imports/draft/DailyQuests.luau

Pool 8 misi, pick 3 random per hari (seed = date).
Reward per misi: coin + gem. Bonus clear 3: 1 egg.
Fungsi: getDailyQuests(date), checkProgress(quest, profile), claimQuest(questId, profile).

=== AG-D8: Sistem Kode Redeem ===
File: imports/draft/CodeRedeemSystem.luau

Tabel kode: {code, reward, maxUses, expiresAt}.
Cek valid, belum expired, belum max, player belum redeem.
Fungsi: redeemCode(player, code) → {success, reward, error}.
Simpan redeemed di profile data.

=== OUTPUT ===
Semua file ke imports/draft/.
--!strict, type annotations, documented return type.
Jangan import dari src/ — pakai placeholder "-- INTEGRATION: connect to ProfileStore here".
```

---

### Prompt AG — Draft Modules Lanjutan (D9–D30)

```
DRAFT LUAU MODULES LANJUTAN — SEED HUNT

Sama seperti sebelumnya: imports/draft/, --!strict, jangan edit src/.

=== AG-D9: Toko Bibit (rotasi) ===
File: imports/draft/SeedShop.luau
- Stok 4-6 bibit, berganti tiap 5-10 menit
- Seed global (semua pemain lihat stok sama)
- Harga dari SeedRarity config
- Fungsi: getStock(), buySeedd(player, seedName), restockTimer()

=== AG-D10: Toko Alat ===
File: imports/draft/ToolShop.luau
- Jual: sprinkler (500), pupuk biasa (100), pupuk super (300), potion luck (200), potion growth (200), kaleng siram (gratis), gunting (50), cangkul (150)
- Beberapa sekali pakai, beberapa permanent
- Fungsi: getTools(), buyTool(player, toolName)

=== AG-D11: Anti-Macet ===
File: imports/draft/SafetyNet.luau
- Cek: kalau koin < harga bibit termurah DAN inventori kosong → kasih 1 bibit gratis (Wortel)
- Max 1x per 10 menit, total max 5x per session
- Fungsi: checkSafetyNet(player) → bool, grantFreeSeeed(player)

=== AG-D12: ProcessReceipt Idempotent ===
File: imports/draft/ReceiptHandler.luau
- MarketplaceService.ProcessReceipt handler
- Idempotent: cek receipt sudah diproses via ProfileStore
- Handle: diamond packs, potion packs, game pass activation
- Fungsi: handleReceipt(receiptInfo) → Enum.ProductPurchaseDecision

=== AG-D13: PolicyService Cek ===
File: imports/draft/PolicyCheck.luau
- Cek PolicyService:GetPolicyInfoForPlayerAsync
- Kalau item acak berbayar: tampilkan peluang % di UI
- Block paid random items kalau policy tidak izinkan
- Fungsi: canBuyRandomItem(player) → bool, getOddsDisplay(itemPool) → string

=== AG-D14: Sumber & Penyerap Diamond ===
File: imports/draft/DiamondEconomy.luau
- Sumber: login harian, achievement, milestone, pembelian Robux
- Penyerap: skip restock (50), paket Legenda (500), kosmetik (100-1000)
- Fungsi: grantDiamonds(player, amount, source), spendDiamonds(player, amount, sink) → bool

=== AG-D15: Trade System ===
File: imports/draft/TradeSystem.luau
- 2 pihak, kedua harus konfirmasi
- ID unik per trade, timeout 60 detik
- Cooldown 3 detik setelah trade selesai
- Max 6 item per sisi
- Fungsi: createTrade(p1, p2), addItem(tradeId, player, item), confirm(tradeId, player), execute(tradeId)

=== AG-D16: Visual Mutasi (client) ===
File: imports/draft/MutationVisuals.luau
- Per mutasi: warna tint, size scale, ParticleEmitter config
- Gigantisme: 1.5x size, Kerdil: 0.6x, Bercahaya: glow particle, dll
- Fungsi: applyVisuals(model, mutations), removeVisuals(model)
- Client-side only

=== AG-D17: Highlight Hover ===
File: imports/draft/HighlightManager.luau
- Max 31 Highlight per client (Roblox limit)
- Pool: reuse highlights, prioritas by distance
- Hover = outline hijau, Selected = outline kuning
- Fungsi: setHover(instance), setSelected(instance), clearAll()

=== AG-D18: Leaderboard DataStore ===
File: imports/draft/LeaderboardStore.luau
- OrderedDataStore untuk persistent ranking
- MemoryStore SortedMap untuk real-time (update tiap 60 dtk)
- 3 kategori: Coin, Panen, Waktu Main
- Fungsi: updateScore(player, category, score), getTop(category, count), getPlayerRank(player, category)

=== AG-D19: Penjurian Mingguan ===
File: imports/draft/WeeklyJudging.luau
- Senin 00:00 UTC: lock petak kompetisi
- Hitung skor semua peserta, rank per bracket
- Distribute hadiah via ProfileStore
- Reset petak kompetisi
- Fungsi: lockCompetition(), judgeAll(), distributeRewards(), resetPlots()

=== AG-D20: GamePass + DevProduct ===
File: imports/draft/GamePassHandler.luau
- GamePass: Petak Ekstra (ID TBD), 2x Speed (ID TBD), Sprinkler VIP (ID TBD)
- DevProduct: Diamond 100 (ID TBD), Diamond 500 (ID TBD), Potion Pack (ID TBD)
- Cache UserOwnsGamePassAsync + retry on fail
- Fungsi: ownsPass(player, passName) → bool, getPassBenefits(player) → {}

=== AG-D21: Gifting ===
File: imports/draft/GiftingSystem.luau
- Pembeli bayar DevProduct, item masuk "pending gifts" penerima
- Penerima claim gift saat login
- Notifikasi via chat system
- Fungsi: sendGift(sender, receiver, itemId), claimGifts(player), getPendingGifts(player)

=== AG-D22: Chat System ===
File: imports/draft/ChatSetup.luau
- TextChatService setup (bukan legacy Chat)
- Custom commands: /trade, /gift
- Filter via TextService:FilterStringAsync
- Fungsi: setupChat(), registerCommands()

=== AG-D23: Report/Block ===
File: imports/draft/ReportBlock.luau
- Report: kirim ke analytics, simpan di DataStore
- Block: hide player dari view, mute chat
- Fungsi: reportPlayer(reporter, target, reason), blockPlayer(player, target), unblockPlayer(player, target)

=== AG-D24: Analytics Logging ===
File: imports/draft/AnalyticsLogger.luau
- Wrap AnalyticsService calls
- LogEconomyEvent tiap sumber/penyerap koin & diamond
- ScriptContext.Error → custom event
- Fungsi: logEconomy(player, type, amount, source), logError(script, message, stack)

=== AG-D25: Matchmaking Hutan ===
File: imports/draft/ForestMatchmaking.luau
- MemoryStore queue, max 12 pemain per server
- ReserveServer + TeleportAsync
- Bracket-based: match pemain level ±2
- Fungsi: joinQueue(player, level), findMatch(), teleportGroup(players, placeId)

=== AG-D26: Bibit Liar ===
File: imports/draft/WildSeeds.luau
- Per zona: pool bibit + rarity
- Respawn tiap 2-5 menit per spot
- First-come-first-serve (server validates)
- Fungsi: spawnWildSeed(zone), harvestWild(player, seedInstance), getZonePool(zoneName)

=== AG-D27: Combat System ===
File: imports/draft/CombatSystem.luau
- Melee kartun: pedang (fast, low dmg), palu (slow, area), tongkat (medium, slow effect)
- Mutan HP + attack patterns (sederhana: chase + attack cooldown)
- Bos: 3 fase HP, attack pattern berubah
- Fungsi: attack(player, weapon, target), takeDamage(entity, amount), defeatEntity(entity) → loot

=== AG-D28: PvP System ===
File: imports/draft/PvPSystem.luau
- Zona aman (spawn, dekat gerbang) vs zona PvP
- Bracket ±1 level untuk fairness
- Cooldown 30 detik setelah kalah
- Drop 10% coin on death (bukan item)
- Fungsi: canAttackPlayer(attacker, target) → bool, pvpDeath(player), isInSafeZone(player) → bool

=== AG-D29: Server Validasi ===
File: imports/draft/ServerValidation.luau
- Cek kecepatan gerak (max 50 studs/sec + tolerance)
- Cek jarak serangan (max weapon range + 5 studs)
- Cek cooldown serangan
- Kick setelah 3 violations
- Fungsi: validateMovement(player, newPos, dt), validateAttack(player, target, weapon), flagViolation(player)

=== AG-D30: Event System ===
File: imports/draft/EventSystem.luau
- Event mingguan: diskon 20% toko, mutasi khusus 2x chance, bibit terbatas (1 bibit baru per minggu)
- Event musiman: config table {eventName, startDate, endDate, bonuses, specialSeeds}
- Fungsi: getCurrentEvent(), getEventBonuses(), isEventActive(eventName) → bool

=== OUTPUT ===
Semua 22 file ke imports/draft/.
--!strict, type annotations.
Jangan import dari src/ — pakai placeholder comments.
```

---

### Prompt GPT — String Lanjutan (Ronde 4)

```
STRING UI LANJUTAN — SEED HUNT

Bikin semua string UI yang belum ada. Bahasa Indonesia, kasual, friendly.
Format: tabel markdown (Key | ID | EN).
Simpan SEMUA di 1 file: imports/chatgpt-strings-lanjutan-20261227.md

=== TRADE (GPT-TR) ===
- Judul panel, tombol Decline/Accept
- "Kedua pemain harus klik Accept"
- Konfirmasi: "Yakin tukar [item] dengan [item]?"
- Status: "Menunggu...", "Trade berhasil!", "Trade dibatalkan"
- Error: "Pemain offline", "Inventori penuh", "Cooldown 3 detik"

=== CUACA (GPT-CU) ===
- Pengumuman: "Hujan akan datang dalam 30 detik!"
- Deskripsi efek: "Hujan: tanaman tumbuh 20% lebih cepat"
- Transisi: "Cuaca berubah..."
- 3 cuaca: Hujan, Badai, Meteor

=== KOMPETISI DETAIL (GPT-KO) ===
- Bracket names: Perunggu/Perak/Emas/Berlian/Master
- "Petak kompetisi dikunci untuk penjurian"
- "Selamat! Kamu peringkat #X di bracket [nama]"
- Hadiah notifikasi per bracket

=== EFEK POLISH (GPT-EF) ===
- Combo: "Combo x2!", "Combo x5!", "MEGA COMBO x10!"
- Panen: "Panen berhasil! +[coin] koin"
- Mutasi langka: "⚡ MUTASI LANGKA! [nama] mendapat [mutasi]!"
- Achievement unlock: "[nama achievement] tercapai!"

=== GAME PASS & DEV PRODUCT (GPT-GP) ===
- Nama + deskripsi tiap Game Pass:
  - Petak Ekstra: +2 petak bonus
  - 2x Kecepatan: semua tanaman tumbuh 2x lebih cepat
  - Sprinkler VIP: sprinkler area 5x5 (bukan 3x3)
- Nama + deskripsi tiap Dev Product:
  - Diamond 100/500/1000/5000
  - Potion Pack (3 potion random)
- Konfirmasi beli: "Beli [item] seharga [harga] Robux?"

=== GIFTING (GPT-GF) ===
- "Kirim hadiah ke [pemain]?"
- "Kamu menerima hadiah dari [pemain]!"
- "[item] masuk ke inventori"
- Error: "Pemain tidak ditemukan", "Kamu tidak punya item ini"

=== HUTAN (GPT-HT) ===
- Zona names: Pinggir Hutan, Hutan Dalam, Gua Bos
- Mutan names + deskripsi singkat: Serigala, Laba-laba, Ular
- Bos: "Beruang Raksasa" + intro dialog
- Loot: "Kamu mendapat [item]!"
- PvP: "Kamu memasuki zona PvP!", "Zona aman"
- Death: "Kamu kalah! -[coin] koin", "Respawn dalam 5 detik..."

=== EVENT MUSIMAN (GPT-EV) ===
- Event mingguan: "Event Minggu Ini: [nama]"
- Ramadan: "Marhaban ya Ramadan! Bonus 2x mutasi!"
- Halloween: "Spooky Harvest! Bibit Labu Hantu tersedia!"
- Natal: "Winter Harvest! Bibit Salju terbatas!"
- Generic: "Diskon 20% di toko minggu ini!"

=== IKON GAME (GPT-IC) ===
Bikin prompt DALL-E untuk:
1. Ikon game 512×512: tanaman lucu + koin emas + background hijau cerah, text "SEED HUNT"
2. Thumbnail 1: gameplay kebun (bird view)
3. Thumbnail 2: mutasi langka + efek kilat
4. Thumbnail 3: hutan misterius + mutan
Style: blocky/voxel, cerah, eye-catching

=== MUSIK MOOD (GPT-SU) ===
Deskripsi mood per area untuk cari di Creator Store Audio:
- Kebun: cheerful, acoustic guitar, light
- Toko: upbeat, cash register sfx
- Kompetisi: intense, drums
- Hutan: mysterious, dark ambient
- Bos fight: epic, orchestra
- Menu: calm, piano

Simpan semua di: imports/chatgpt-strings-lanjutan-20261227.md
```

---

## Ronde 5 — AG: Infrastructure & Testing

> AG bikin config, test, glue code, dan layout. Biar CC tinggal paste + fix.

### Prompt AG — Infra & Test (copy semua)

```
INFRASTRUCTURE & TESTING — SEED HUNT

=== AG-T1: Unit Test per Module (TestEZ) ===
File: imports/draft/tests/ (1 file per module)

Bikin unit test pakai TestEZ untuk SEMUA 32 module di imports/draft/.
Format: imports/draft/tests/SeedShop.spec.luau, dst.

Tiap test file:
- require module pakai mock (jangan require real service)
- Test happy path + 1-2 edge case per fungsi public
- Pakai describe/it/expect pattern TestEZ
- Mock ProfileStore, DataStoreService, Players pakai table sederhana

Contoh:
```lua
return function()
    local SeedShop = require(script.Parent.Parent.SeedShop)
    describe("getStock", function()
        it("should return 4-6 items", function()
            local stock = SeedShop.getStock()
            expect(#stock).to.be.gte(4)
            expect(#stock).to.be.lte(6)
        end)
    end)
end
```

=== AG-T2: Rojo project.json ===
File: imports/draft/rojo-additions.json

Bikin snippet Rojo paths untuk semua module:
{
  "ReplicatedStorage": {
    "Shared": {
      "SeedRarity": { "$path": "src/shared/SeedRarity.luau" },
      ...semua shared modules
    }
  },
  "ServerScriptService": {
    "Server": {
      "SeedShop": { "$path": "src/server/SeedShop.luau" },
      ...semua server modules
    }
  },
  "StarterPlayer": {
    "StarterPlayerScripts": {
      "Client": {
        "MutationVisuals": { "$path": "src/client/MutationVisuals.luau" },
        "HighlightManager": { "$path": "src/client/HighlightManager.luau" }
      }
    }
  }
}

Klasifikasi tiap module: server/client/shared berdasarkan isinya.

=== AG-T3: Integration Glue ===
File: imports/draft/RemoteRegistry.luau

Bikin 1 file yang mendaftarkan SEMUA RemoteEvent dan RemoteFunction yang dipakai semua module:
- Scan semua 32 module, list setiap remote yang mereka butuhkan
- Bikin registry table: { name = "BuySeed", type = "RemoteFunction", from = "SeedShop" }
- Fungsi: setupRemotes() yang bikin semua RemoteEvent/Function di ReplicatedStorage
- Fungsi: getRemote(name) → Instance

=== AG-T4: Map Layout Script ===
File: imports/draft/MapLayout.luau

Script yang menempatkan semua model di workspace:
- Referensi: 36 model di imports/model/sv-*.glb
- Layout kebun: 6 petak tanah (2 baris × 3), jarak 20 stud
- Toko bibit: depan, kiri (kios)
- Toko alat: depan, kanan (lapak)
- Papan ranking: tengah belakang
- Gerbang hutan: belakang
- Dekorasi: pohon, semak, batu tersebar
- Output: table of { modelName, position = Vector3, rotation = CFrame }

=== AG-T5: Linter Config ===
File: imports/draft/selene.toml + imports/draft/.stylua.toml

selene.toml:
- std = "roblox"
- Roblox globals allowed
- Warn on unused variables, shadowing

.stylua.toml:
- indent_type = "Tabs" (atau Spaces, cek existing code)
- indent_width = 4
- column_width = 120
- quote_style = "AutoPreferDouble"

=== AG-T6: Audio Asset IDs ===
File: imports/draft/AudioAssets.luau

Cari dari Creator Store / Toolbox audio yang cocok:
- Kebun BGM: cheerful, acoustic (3 track options)
- Toko BGM: upbeat, casual (2 options)
- Kompetisi BGM: intense, competitive (2 options)
- Hutan BGM: mysterious, dark (3 options)
- Bos fight: epic, orchestra (2 options)
- Menu: calm, piano (2 options)
- SFX: panen, koin, combo, mutasi, trade, cuaca (rain, storm, meteor)

Format:
local AudioAssets = {
    BGM = {
        Kebun = { primary = "rbxassetid://XXXXX", alt = "rbxassetid://XXXXX" },
        ...
    },
    SFX = {
        Harvest = "rbxassetid://XXXXX",
        ...
    }
}

Kalau ga bisa akses Toolbox langsung, tulis placeholder ID + deskripsi biar CC cari.

=== AG-T7: Balance Spreadsheet ===
File: imports/draft/BalanceSheet.luau

Semua angka ekonomi dalam 1 config table:
- Harga bibit per rarity (Common → Legenda)
- Harga alat
- Waktu tumbuh per bibit
- Harga jual per bibit × mutasi multiplier
- Diamond sources: login streak rewards, achievement rewards, milestone rewards
- Diamond sinks: skip restock, paket, kosmetik
- Koin per menit rata-rata per tier pemain (newbie, mid, pro)
- Break-even analysis: kapan pemain bisa beli item tier X

=== AG-T8: Upgrade Drafts (Real Paths) ===
TUNGGU AG-T2 selesai dulu.

Setelah AG-T2 (Rojo paths) selesai:
- Scan semua 32 draft module
- Ganti semua "-- INTEGRATION: connect to X here" dengan real require():
  - ProfileStore → require(ServerScriptService.Server.ProfileStore)
  - RemoteRegistry → require(ReplicatedStorage.Shared.RemoteRegistry)
  - Config tables → require(ReplicatedStorage.Shared.SeedRarity) dll
- Jangan edit src/ — tetap di imports/draft/

=== OUTPUT ===
Semua file ke imports/draft/ (dan imports/draft/tests/).
--!strict tetap.
```

---

## Ronde 6 — GPT: Prep Docs

> GPT bikin dokumen persiapan biar CC tinggal copy-paste.

### Prompt GPT — Prep Docs (copy semua)

```
PREPARATION DOCS — SEED HUNT

=== GPT-LT: LocalizationTable CSV ===
File: imports/chatgpt-localization-table.csv

Compile SEMUA string dari semua file chatgpt-strings-*.md jadi 1 CSV:
Format header: Key,Source,Context,Example,id,en

- Key = key dari tabel (trade_title, wx_announce_rain, dll)
- Source = "chatgpt-strings"
- Context = section (Trade, Cuaca, Kompetisi, dll)
- Example = contoh teks dengan placeholder diisi contoh
- id = teks Indonesia
- en = teks English

Ini file yang perlu dicompile:
- chatgpt-strings-lengkap-20261227.md
- chatgpt-strings-fase2-toko-20261227.md
- chatgpt-strings-mutasi-cuaca-20261227.md
- chatgpt-strings-kompetisi-20261227.md
- chatgpt-strings-onboarding-20261227.md
- chatgpt-strings-achievement-20261227.md
- chatgpt-strings-deskripsi-alat-20261227.md
- chatgpt-strings-lanjutan-20261227.md

Pastikan TIDAK ada key duplikat. Total harus 200+ entries.

=== GPT-US: UI Spec per Screen ===
File: imports/chatgpt-ui-spec-20261227.md

Bikin spec detail per screen buat ForgeGUI. Referensi: style pet simulator (rounded corners, gradient, neon glow).

Per screen, tulis:
- Ukuran frame (UDim2)
- Background color + gradient
- Font (GothamBold / SourceSans)
- Warna text
- Tombol: ukuran, warna, corner radius
- Layout: apa di mana (top bar, side panel, center, bottom)

Screens yang perlu:
1. HUD (coins, diamonds, level, minimap)
2. Toko Bibit (grid 3×2, item card, harga, tombol Beli)
3. Toko Alat (list view, icon + nama + harga + tombol)
4. Inventori (grid, filter tabs, item tooltip)
5. Ranking/Leaderboard (top 10 list, bracket tabs)
6. Trade (2 panel kiri-kanan, item slots, Accept/Decline)
7. Kompetisi (petak view, skor, timer, hadiah)
8. Settings (toggle list, slider volume)
9. Tutorial/Onboarding (step indicator, text box, arrow pointing)
10. Kode Redeem (input field, tombol Submit, response text)
11. Login Streak (7 day calendar, claim button)
12. Daily Quests (3 quest cards, progress bar, claim)
13. Achievement (badge grid, locked/unlocked, progress)
14. Game Pass Shop (card per pass, harga Robux, tombol Beli)
15. Gifting (player picker, item picker, Send button)
16. Cuaca (small notification banner, icon + text)
17. Mutasi popup (center popup, efek, nama mutasi)

Pakai format:
### [Screen Name]
- Size: UDim2.new(0.8, 0, 0.7, 0)
- Background: Color3.fromRGB(30, 30, 50), gradient to (50, 50, 80)
- Corner: UICornerRadius 12px
- Title: GothamBold 24px, white
- [Layout description]
- [Component list with sizes]

=== GPT-TC: Test Case Checklist ===
File: imports/chatgpt-test-cases-20261227.md

Per sistem, tulis checklist QA:

Format:
### [System Name]
- [ ] Happy path: [deskripsi]
- [ ] Edge: [deskripsi]
- [ ] Error: [deskripsi]
- [ ] Concurrency: [deskripsi]

Sistem:
1. Toko bibit (beli saat stok habis, beli saat uang pas, restock timing)
2. Toko alat (beli permanent, beli consumable, beli duplikat)
3. Anti-macet (trigger condition, cooldown, max usage)
4. Mutasi (double mutasi, triple stack, weight calc)
5. Cuaca (transition overlap, buff timing, server restart)
6. Trade (timeout, disconnect mid-trade, inventory full)
7. Kompetisi (scoring tie, judging during maintenance, bracket edge)
8. Diamond economy (source/sink balance, negative balance attempt)
9. GamePass (purchase fail, ownership cache stale)
10. Gifting (self-gift, offline recipient, item already traded)
11. Chat (filter bypass attempt, command in filter)
12. Report/block (self-report, report offline player)
13. Login streak (miss day, timezone edge, server restart)
14. Daily quests (complete after reset, partial progress)
15. Code redeem (expired, already used, case sensitivity)
16. Hutan matchmaking (queue timeout, disconnect during teleport)
17. Combat (hit registration, boss phase transition, loot distribution)
18. PvP (safe zone boundary, bracket edge, death respawn)
19. Event (start/end timing, overlap events, seasonal date)

=== GPT-EB: Edge Case & Bug Prediction ===
File: imports/chatgpt-edge-cases-20261227.md

Per sistem, list top 3 "paling mungkin jadi bug":
1. Apa yang bisa salah
2. Kenapa bisa terjadi
3. Cara prevent

Format:
### [System]
⚠️ **[Bug title]**: [description]. Penyebab: [cause]. Solusi: [prevention].

Fokus: race conditions, data loss, exploit, timing bugs.

=== GPT-NP: NPC Dialog ===
File: imports/chatgpt-npc-dialog-20261227.md

Dialog untuk 4 NPC:

1. **Pak Tani** (pedagang toko bibit)
   - Greeting: 3 variasi
   - Saat beli: 2 variasi
   - Saat ga punya uang: 2 variasi
   - Restock: "Stok baru datang!"
   - Farewell: 2 variasi

2. **Bu Alat** (pedagang toko alat)
   - Greeting: 3 variasi
   - Saat beli: 2 variasi
   - Recommend: "Coba pupuk super, hasilnya 2x!"
   - Farewell: 2 variasi

3. **Penjaga Hutan** (NPC di gerbang hutan)
   - Warning: "Hutan berbahaya! Siapkan senjata."
   - Level check: "Kamu belum cukup kuat. Level [min] dulu."
   - Entry: "Hati-hati di dalam sana..."
   - Return: "Selamat datang kembali!"

4. **Narrator** (tutorial guide, invisible)
   - Step 1-10 tutorial text (sesuai GPT-ON onboarding)
   - Tips saat idle: 5 variasi random tips

Bahasa Indonesia, kasual, friendly. Tiap NPC punya personality.

Simpan semua di file masing-masing di imports/.
```

---

## Ronde 3 — GPT: Tugas Baru + CC: UI (ForgeGUI)

> UI dihandle **Claude Code pakai ForgeGUI** — bukan GPT.
> Referensi style: `imports/referensi-ui/` (14 screenshot game sejenis).

> UI dihandle **Claude Code pakai ForgeGUI** — bukan GPT.
> Referensi style: `imports/referensi-ui/` (14 screenshot game sejenis).
> GPT fokus: ikon, string, copywriting.

### Prompt GPT — Ikon Mutasi (Tugas GPT-IK)

```
IKON MUTASI UNTUK SEED HUNT

Bikin ikon 64×64 PNG, latar transparan, untuk setiap mutasi bibit.
Style: flat bold, outline tebal hitam, warna saturated.
WAJIB buta warna friendly — jangan hanya bedakan lewat warna hijau/merah,
tambahkan bentuk/simbol yang beda per mutasi.

Daftar mutasi (1 ikon per mutasi):
1. Gigantisme — bibit raksasa, panah ke atas
2. Kerdil — bibit mini, panah ke bawah
3. Bercahaya — bibit + efek sinar/glow kuning
4. Beracun — bibit + tengkorak kecil / tetesan hijau
5. Kristal — bibit transparan / faceted
6. Api — bibit + api kecil oranye
7. Es — bibit + kristal es biru
8. Emas — bibit emas metalik
9. Bayangan — bibit hitam + mata merah
10. Pelangi — bibit warna-warni / striped

Simpan: imports/ikon/chatgpt-ikon-mutasi-[nama].png
```

---

### Prompt GPT — String Onboarding (Tugas GPT-ON)

```
STRING ONBOARDING / TUTORIAL SEED HUNT

Tulis teks tutorial step-by-step untuk pemain baru. Bahasa Indonesia, kasual, lucu.
Karakter pemandu: "Pak Tani" (NPC tua lucu).

Steps:
1. Selamat datang — intro singkat game
2. Ini lahan kamu — tunjuk ke lahan kosong
3. Beli bibit pertama — arahkan ke toko
4. Tanam bibit — klik petak kosong
5. Siram tanaman — pakai kaleng siram
6. Tunggu tumbuh — jelaskan timer
7. Panen! — klik tanaman matang
8. Jual hasil — arahkan ke lapak
9. Beli bibit lebih — cycle selesai
10. Quest harian — tunjukkan quest panel
11. Kode promo — kasih kode pertama (SEEDHUNT1)

Per step: { id, teks_dialog, highlight_elemen, posisi_arrow, bisa_skip }
Format: tabel markdown
Simpan: imports/chatgpt-strings-onboarding-20261227.md
```

---

### Prompt GPT — Deskripsi Alat (Tugas GPT-DA)

```
DESKRIPSI ALAT & TOOLTIP SEED HUNT

Tulis deskripsi singkat (1 kalimat) + tooltip (2-3 kalimat) untuk setiap alat.
Bahasa Indonesia, kasual, informatif.

Alat:
1. Kaleng Siram — siram tanaman manual
2. Sprinkler — siram otomatis area 3×3
3. Pupuk Biasa — percepat tumbuh 20%
4. Pupuk Super — percepat tumbuh 50%
5. Potion Luck — naikkan chance mutasi 2x, 5 menit
6. Potion Growth — percepat semua tanaman 2x, 5 menit
7. Gunting — cabut tanaman yang tidak diinginkan
8. Cangkul — upgrade petak tanah
9. Pedang — senjata untuk hutan (damage biasa)
10. Palu — senjata untuk hutan (damage area)
11. Tongkat Sihir — senjata untuk hutan (damage + slow)

Format: tabel markdown (Nama | Deskripsi Singkat | Tooltip Lengkap | Rarity)
Simpan: imports/chatgpt-strings-deskripsi-alat-20261227.md
```

---

### Prompt GPT — Achievement (Tugas GPT-AC)

```
ACHIEVEMENT NAMES & DESCRIPTIONS SEED HUNT

Bikin nama + deskripsi achievement. Bahasa Indonesia, kreatif, lucu.
Nama = judul pendek catchy, Deskripsi = 1 kalimat syarat unlock.

Kategori:
FARMING (10):
- Tanam pertama, 10 tanaman, 100 tanaman, 1000 tanaman
- Panen pertama, 100 panen, 1000 panen
- Dapat mutasi pertama, kumpulkan 5 mutasi berbeda, 10 mutasi
ECONOMY (5):
- Dapat 1K coin, 100K, 1M, 10M, 100M
SOCIAL (5):
- Trade pertama, 10 trade, buka lapak, jual 100 item, top 10 leaderboard
EXPLORATION (5):
- Masuk hutan, kalahkan 10 mutan, kalahkan bos beruang, kumpulkan 5 loot langka, clear semua area
COLLECTION (5):
- Koleksi 10 bibit unik, 20, 30, semua bibit biasa, semua bibit (100%)

Format: tabel (ID | Nama | Deskripsi | Kategori | Reward)
Simpan: imports/chatgpt-strings-achievement-20261227.md
```

---

### Prompt GPT — Data Tables Balance (Tugas GPT-BT)

```
DATA TABLES BALANCE SEED HUNT

Bikin tabel data balance untuk game Seed Hunt. Format: markdown table.
AG (Gemini) akan convert tabel ini ke Luau module.

=== 1. KELANGKAAN BIBIT ===
7 bibit × 4 rarity. Per entry:
- Nama (ID + EN)
- Chance % per rarity (Biasa/Langka/Epik/Legenda, total 100%)
- Harga jual base per rarity (coin)
- Waktu tumbuh (detik)
- Bibit mahal = chance Legenda lebih tinggi tapi tumbuh lebih lama

Bibit: Wortel, Tomat, Jagung, Stroberi, Semangka, Labu, Naga
Harga beli: 10, 25, 50, 100, 250, 500, 1500

=== 2. REWARD LOGIN STREAK 7 HARI ===
Day 1–7, makin bagus tiap hari. Day 7 = jackpot.
Tipe reward: coin, gem, egg, potion, speed boost, chest.
Jangan terlalu murah (gak worth login) atau terlalu mahal (inflasi).

=== 3. REWARD QUEST HARIAN ===
8 misi pool, pick 3 per hari. Per misi:
- Deskripsi singkat (ID)
- Target (angka)
- Reward (coin + gem)
- Difficulty: mudah/sedang/susah
Bonus clear 3: egg atau chest kecil.

=== 4. REWARD BRACKET KOMPETISI ===
5 bracket: Perunggu, Perak, Emas, Berlian, Master.
Per bracket: skor minimum, hadiah partisipasi, hadiah rank 1/2/3.
Hadiah: coin + gem + item spesial per tier.

=== 5. HARGA TOKO ALAT ===
Per alat: nama, harga coin, durasi/uses, efek.
Alat: Kaleng Siram (gratis), Sprinkler, Pupuk Biasa, Pupuk Super,
Potion Luck, Potion Growth, Gunting, Cangkul.

Simpan: imports/chatgpt-data-balance-20261227.md
Pastikan ekonomi TIDAK bocor: total income harian < total spending yang diinginkan.
```

---

### Prompt GPT — Kode Promo (Tugas GPT-KP)

```
DAFTAR KODE PROMO SEED HUNT

Bikin 10 kode promo untuk launch game. Format tabel markdown.
Per kode: code (huruf besar, 6-12 char), reward, max uses, durasi berlaku.

Kategori:
- 2 kode launch (besar, 1x per player)
- 3 kode social media (medium, unlimited, 30 hari)
- 2 kode event (kecil, 1000 uses, 7 hari)
- 2 kode kolaborasi (medium, unlimited, 14 hari)
- 1 kode rahasia (besar, 100 uses, permanent)

Reward types: coin, gem, egg, potion, speed boost, exclusive badge.
Kode harus mudah diingat, relate ke game (SEEDHUNT, HARVEST, dll).

Simpan: imports/chatgpt-kode-promo-20261227.md
```

---

## Ronde 1 ✅ (diganti Ronde 2 — semua model dibikin ulang)

| AI | Tugas | Hasil |
|---|---|---|
| GPT | 7 ikon bibit | `imports/ikon/chatgpt-ikon-bibit-*.png` |
| GPT | Strings UI lengkap | `imports/chatgpt-strings-lengkap-20261227.md` |
| GPT | 6 ikon UI | `imports/ikon/chatgpt-ikon-*.png` |
| GPT | Lokalisasi Fase 2 | `imports/chatgpt-lokalisasi-fase2-20261227.md` |
| AG | Review kode src/ | `imports/review/antigravity-review-src-20261227.md` → 6 bug, semua di-fix |
| AG | Balance 7 bibit | `imports/review/antigravity-balance-20261227.md` |
| AG | Admin module draft | `imports/review/antigravity-admin-draft-20261227.lua` |
| AG | Sprinkler FBX | `imports/model/blender-sprinkler.fbx` (670 tri) |
| AG | Podium FBX | `imports/model/blender-podium.fbx` (156 tri) |

---

## Anti-Gravity — Tugas Lengkap

> **Tool:** Blender CLI headless — `F:\apk\blender\blender.exe --background --python script.py`
> **Versi:** Blender 5.3.1
> Script Python simpan di `imports/model/`, FBX export ke folder yang sama.
> Gaya: low-poly kartun berfaset, warna solid tanpa tekstur foto.
> Skala: 1 Blender unit = 1 Roblox stud.
> **Jangan pakai** Roblox generate_mesh — semua 3D lewat Blender.

### Palet Warna

| Nama | Hex | Pakai di |
|---|---|---|
| Tanah | #6B4423 | Petak, jalanan |
| Tanah gelap | #52341A | Garis petak |
| Rumput | #7CC35A | Tepi petak, lantai |
| Daun | #4CAF50 | Semak, daun tanaman |
| Kayu | #B07A4A | Pagar, meja, tiang |
| Krem | #FFF4DC | Papan nama, sign |
| Oranye | #FF9A3C | Aksen, wortel |
| Merah tua | #C0392B | Atap lapak |
| Hijau tua | #2E7D32 | Atap toko |
| Batu abu | #808080 | Batu dekorasi |
| Emas | #FFD23F | Bunga, aksen emas |
| Perunggu | #CD7F32 | Lencana |
| Perak | #C0C0C0 | Lencana |
| Emas lencana | #FFD700 | Lencana |

### Fase 1 — Model Kebun (prioritas tinggi)

```
TUGAS D — Petak Tanah (Soil Plot)
Kotak tanah 4×4 stud tempat menanam, dengan tepi rumput.
- Kotak tanah (#6B4423) 4×4×0.3 stud
- Tepi rumput (#7CC35A) tipis di sekeliling
- Garis-garis petak gelap (#52341A) membagi jadi grid 4×4
- ≤200 tri
- Script: imports/model/blender-petak-tanah.py
- Export: imports/model/blender-petak-tanah.fbx

TUGAS E — Pagar Lahan (Farm Fence)
Pagar kayu mengelilingi satu lahan 29×21 stud.
- Tiang kayu (#B07A4A) setiap 4 stud, tinggi 2.5 stud, tebal 0.4
- 2 rel horizontal di ketinggian 0.8 dan 1.8
- 4 sisi (depan, belakang, kiri, kanan)
- Buka pintu di tengah sisi depan (gap 4 stud, tanpa tiang/rel)
- ≤600 tri
- Script: imports/model/blender-pagar.py
- Export: imports/model/blender-pagar.fbx

TUGAS F — Papan Nama Lahan (Farm Sign)
Papan kecil menampilkan nama pemain di depan lahannya.
- Tiang kayu (#B07A4A) tinggi ±3 stud
- Papan horizontal krem (#FFF4DC), lebar ±3 stud, tinggi ±1 stud
- Tepi papan kayu
- ≤100 tri
- Script: imports/model/blender-papan-nama.py
- Export: imports/model/blender-papan-nama.fbx

TUGAS G — Lapak Jual (Selling Stall)
Meja tempat pemain menjual panenan.
- Lebar ±6 stud, tinggi ±4 stud, dalam ±3 stud
- Meja kayu (#B07A4A) dengan 4 kaki
- Atap segitiga kecil, warna merah tua (#C0392B)
- Papan depan krem (#FFF4DC) untuk tulisan "JUAL"
- ≤500 tri
- Script: imports/model/blender-lapak.py
- Export: imports/model/blender-lapak.fbx

TUGAS H — Kios Toko Bibit (Seed Shop)
Kios/booth tempat pemain membeli bibit.
- Lebar ±8 stud, tinggi ±5 stud, dalam ±4 stud
- Rangka kayu (#B07A4A) dengan 4 tiang
- Atap segitiga kayu hijau tua (#2E7D32)
- Counter/meja di depan
- Rak kecil di belakang (3 tingkat) untuk display bibit
- Papan nama krem (#FFF4DC) di atas
- ≤800 tri
- Script: imports/model/blender-kios.py
- Export: imports/model/blender-kios.fbx

TUGAS I — Set Dekorasi (3 objek terpisah)
1. Batu besar — abu (#808080), bentuk tidak beraturan, ±2 stud, ≤80 tri
2. Semak — hijau (#4CAF50), bola gepeng, ±1.5 stud, ≤60 tri
3. Bunga — batang hijau + mahkota kuning (#FFD23F), tinggi ±1 stud, ≤40 tri

Simpan 1 script: imports/model/blender-dekorasi.py
Export terpisah:
- imports/model/blender-batu.fbx
- imports/model/blender-semak.fbx
- imports/model/blender-bunga.fbx

TUGAS J — Gerbang Hutan (Locked Gate)
Gerbang besar yang masih tertutup, teaser untuk Fase 8.
- Lebar ±8 stud, tinggi ±6 stud
- Rangka kayu gelap (#5D4037) dengan palang silang
- Rantai/gembok di tengah (kayu + abu metalik #808080)
- Tanaman merambat hijau tua di sisi-sisi
- ≤500 tri
- Script: imports/model/blender-gerbang-hutan.py
- Export: imports/model/blender-gerbang-hutan.fbx
```

### Fase 2 — Model Alat & Toko

```
TUGAS K — Pupuk (Fertilizer Bag)
Karung kecil cokelat (#B07A4A) dengan label hijau, ±1 stud.
- ≤100 tri
- Script: imports/model/blender-pupuk.py
- Export: imports/model/blender-pupuk.fbx

TUGAS L — Potion
Botol kaca biru muda (#A8E6FF) dengan tutup kayu, ±1.5 stud tinggi.
- ≤120 tri
- Script: imports/model/blender-potion.py
- Export: imports/model/blender-potion.fbx

TUGAS M — Kaleng Siram (Watering Can)
Kaleng siram klasik hijau (#4CAF50), ±2 stud.
- ≤150 tri
- Script: imports/model/blender-kaleng-siram.py
- Export: imports/model/blender-kaleng-siram.fbx
```

Sprinkler sudah ada ✅ dari Ronde 1.

### Fase 2 — Balance Review

```
TUGAS N — Review Balance Fase 2
Setelah Claude Code implementasi toko alat + stok berganti:
- Cek apakah ekonomi bocor (infinite money loop)
- Cek apakah pupuk/potion ROI masuk akal
- Cek harga alat vs income per menit
- Simpan: imports/review/antigravity-balance-fase2-YYYYMMDD.md
```

### Fase 4 — Kompetisi

```
TUGAS O — Papan Peringkat 3D (Leaderboard Board)
Papan kayu besar untuk menampilkan ranking mingguan.
- Lebar ±10 stud, tinggi ±8 stud
- Rangka kayu (#B07A4A), permukaan krem (#FFF4DC)
- 3 slot teratas dihias emas/perak/perunggu
- ≤800 tri
- Script: imports/model/blender-papan-ranking.py
- Export: imports/model/blender-papan-ranking.fbx

TUGAS P — Petak Spesial (Competition Plot)
Seperti petak biasa tapi dengan alas bercahaya.
- 4×4×0.4 stud, tanah (#6B4423) + ring emas (#FFD700) di tepi
- Sedikit lebih tinggi dari petak biasa
- ≤250 tri
- Script: imports/model/blender-petak-spesial.py
- Export: imports/model/blender-petak-spesial.fbx

TUGAS Q — Lencana Bracket (5 tier)
Masing-masing ikon medali/shield kecil, ±1 stud:
1. Perunggu (#CD7F32)
2. Perak (#C0C0C0)
3. Emas (#FFD700)
4. Berlian (#7FDBFF)
5. Master (#FF4D6D)
- ≤60 tri per lencana
- Script: imports/model/blender-lencana.py
- Export: imports/model/blender-lencana-[nama].fbx (5 file)
```

Podium sudah ada ✅ dari Ronde 1.

### Fase 8 — Model Hutan & Pertempuran

```
TUGAS V — Set Pohon Hutan (3 variasi)
Pohon gelap untuk hutan misterius, gaya low-poly berfaset.
- Variasi 1: Tinggi ±8 stud, batang gelap (#3E2723), daun hijau tua (#1B5E20), bentuk lebar
- Variasi 2: Tinggi ±10 stud, batang abu gelap (#4E342E), daun ungu tua (#4A148C), bentuk ramping
- Variasi 3: Tinggi ±6 stud, batang cokelat (#5D4037), daun merah gelap (#B71C1C), batang bengkok
- Masing-masing ≤400 tri
- Script: imports/model/blender-pohon-hutan.py
- Export: imports/model/blender-pohon-hutan-1.fbx, -2.fbx, -3.fbx

TUGAS V2 — Dekorasi Hutan (4 objek)
1. Jamur bercahaya — hijau neon (#76FF03), topi lebar, tinggi ±0.8 stud, ≤60 tri
2. Akar besar — cokelat gelap (#3E2723), melintang di tanah, panjang ±4 stud, ≤80 tri
3. Batu lumut — abu (#616161) + hijau (#2E7D32) di atas, ±2 stud, ≤100 tri
4. Semak berduri — hijau tua (#1B5E20) + duri cokelat, ±1.5 stud, ≤80 tri
- Script: imports/model/blender-dekorasi-hutan.py
- Export: imports/model/blender-jamur.fbx, blender-akar.fbx, blender-batu-lumut.fbx, blender-semak-duri.fbx

TUGAS W — Binatang Mutan (3 tipe + 1 bos)
Basis: hewan Quaternius Ultimate Animated Animals, diberi warna mutan.
Kalau tidak bisa edit model Quaternius, bikin dari nol low-poly.

1. Serigala Mutan — abu gelap (#37474F) + mata merah (#F44336), ±3 stud panjang, ≤500 tri
2. Laba-laba Mutan — ungu gelap (#4A148C) + kaki hijau neon (#76FF03), ±2 stud, ≤400 tri
3. Ular Mutan — hijau gelap (#1B5E20) + sisik emas (#FFD23F), ±4 stud panjang, ≤350 tri
4. BOS: Beruang Raksasa — hitam (#212121) + bekas luka merah (#F44336) + mata kuning (#FFEB3B), ±6 stud tinggi, ≤800 tri

- Script: imports/model/blender-mutan.py
- Export: imports/model/blender-serigala-mutan.fbx, blender-laba-laba-mutan.fbx, blender-ular-mutan.fbx, blender-bos-beruang.fbx

TUGAS X — Senjata Kartun (3 tipe + 1 perangkap)
Gaya kartun berfaset, bukan realistis. Rating 9+ (tidak ada darah/gore).

1. Pedang kayu — kayu (#B07A4A) + guard abu (#9E9E9E), panjang ±3 stud, ≤100 tri
2. Palu — kepala batu (#808080) + gagang kayu (#B07A4A), panjang ±2.5 stud, ≤120 tri
3. Tongkat — kayu gelap (#5D4037) + kristal biru (#42A5F5) di ujung, panjang ±3.5 stud, ≤100 tri
4. Perangkap — rangka kayu (#B07A4A) + tali krem (#FFF4DC), lebar ±2 stud, taruh di tanah, ≤150 tri

- Script: imports/model/blender-senjata.py
- Export: imports/model/blender-pedang.fbx, blender-palu.fbx, blender-tongkat.fbx, blender-perangkap.fbx
```

### Setelah Tiap Fase — Code Review

```
TUGAS REVIEW (berulang)
Setiap kali Claude Code selesai implementasi 1 fase:
- Review semua file baru/berubah di src/
- Cari: race condition, memory leak, exploit, strict typing error
- Format: tabel Temuan | Severity | File:Line | Saran
- Simpan: imports/review/antigravity-review-faseX-YYYYMMDD.md
```

---

## ChatGPT Plus — Tugas Lengkap

> **Tool ikon:** DALL-E (bawaan ChatGPT Plus) — generate image langsung di chat.
> **Tool teks:** Copywriting — tulis tabel markdown langsung di chat.
> Semua ikon: gaya low-poly 3D kartun berfaset, warna cerah, latar transparan, TANPA teks.
> Format: PNG 512×512.
> Simpan di `imports/ikon/` dengan nama `chatgpt-ikon-[nama]-YYYYMMDD.png`.
> Teks/strings simpan di `imports/` sebagai `.md`.

### Fase 1 — Ikon UI Navigasi

```
TUGAS 3 — Ikon UI Navigasi (4 ikon)
1. Tutup (X) — lingkaran merah dengan X putih di tengah
2. Toko — kios/booth kecil dengan atap hijau
3. Tas/Inventori — tas kain cokelat (#B07A4A) agak terbuka, ada sayuran mengintip
4. Pengaturan/Gear — roda gigi abu-abu metalik

Simpan: chatgpt-ikon-tutup, chatgpt-ikon-toko, chatgpt-ikon-tas, chatgpt-ikon-gear
Taruh di folder imports/ikon/
```

### Fase 1 — Deskripsi & String Tambahan

```
TUGAS 4 — Deskripsi Singkat 7 Bibit (tooltip)
Tulis deskripsi 1 kalimat per bibit. Nada: ceria, informatif, ramah anak 9+.

| key | ID | EN |
|---|---|---|
| desc_Wortel | ... | ... |
| desc_Tomat | ... | ... |
| desc_Jagung | ... | ... |
| desc_Stroberi | ... | ... |
| desc_Labu | ... | ... |
| desc_Semangka | ... | ... |
| desc_Cabai | ... | ... |

Juga:
| key | ID | EN |
|---|---|---|
| rarity_Biasa | Biasa | Common |
| rarity_Langka | Langka | Rare |
| rarity_Epik | Epik | Epic |
| rarity_Legenda | Legenda | Legendary |
| shop_seed_info | {time} · Jual {sell} koin | {time} · Sells for {sell} coins |

Simpan: chatgpt-deskripsi-bibit-YYYYMMDD.md
```

### Fase 2 — String Toko Alat & Ekonomi

```
TUGAS 5 — String Toko Alat Detail
Yang BELUM ada (cek imports/chatgpt-strings-lengkap-*.md dan imports/chatgpt-lokalisasi-fase2-*.md dulu, jangan ulangi):

| key | ID | EN |
|---|---|---|
| restock_timer | Stok baru dalam {time} | New stock in {time} |
| restock_now | Stok baru sekarang! | New stock now! |
| skip_restock | Lewati waktu — 15 💎 | Skip timer — 15 💎 |
| buy_confirm | Beli {item} seharga {cost}? | Buy {item} for {cost}? |
| sell_confirm | Jual semua seharga {total} koin? | Sell all for {total} coins? |
| antilock_free | Kamu dapat 1 {seed} gratis! | You got 1 free {seed}! |
| cap_warn | Inventori hampir penuh ({n}/500) | Inventory almost full ({n}/500) |
| upgrade_confirm | Tambah {n} petak seharga {cost} koin? | Add {n} plots for {cost} coins? |
| upgrade_done | Sekarang punya {cap} petak! | Now you have {cap} plots! |

Simpan: chatgpt-strings-fase2-toko-YYYYMMDD.md
```

### Fase 3 — String Mutasi & Cuaca

```
TUGAS 6 — String Mutasi & Cuaca Lengkap
Belum ada di file sebelumnya:

| key | ID | EN |
|---|---|---|
| mut_raksasa | Raksasa | Giant |
| mut_double | Kembar | Twin |
| mut_desc_basah | Tumbuh lebih cepat saat hujan | Grows faster in rain |
| mut_desc_beku | Tahan beku, jual lebih mahal | Frost-resistant, sells for more |
| mut_desc_listrik | Kadang panen 2× lipat! | Sometimes harvests double! |
| mut_desc_emas | Langka dan berkilau! | Rare and shiny! |
| mut_desc_pelangi | Super langka, harga fantastis! | Super rare, amazing price! |
| mut_desc_raksasa | Ukuran jumbo, berat ekstra | Jumbo size, extra weight |
| mut_announce | 🌟 {player} dapat mutasi {mut} pada {seed}! | 🌟 {player} got a {mut} mutation on {seed}! |
| wx_rain | ☔ Hujan — tanaman Basah tumbuh 2× cepat! | ☔ Rain — Wet crops grow 2× faster! |
| wx_storm | ⛈️ Badai — hati-hati, pupuk bisa gagal! | ⛈️ Storm — careful, fertilizer may fail! |
| wx_meteor | ☄️ Hujan meteor — peluang mutasi naik! | ☄️ Meteor shower — mutation chance up! |
| wx_clear | ☀️ Cerah — hari biasa untuk berkebun | ☀️ Clear — a normal farming day |
| wx_change | Cuaca berubah dalam {time}... | Weather changes in {time}... |

Simpan: chatgpt-strings-mutasi-cuaca-YYYYMMDD.md
```

### Fase 4 — String Kompetisi

```
TUGAS 7 — String Kompetisi & Ranking

| key | ID | EN |
|---|---|---|
| comp_title | Kompetisi Mingguan | Weekly Competition |
| comp_lock | Petak spesial dikunci dalam {time} | Special plot locks in {time} |
| comp_locked | Petak spesial terkunci! | Special plot is locked! |
| comp_judging | Penilaian sedang berlangsung... | Judging in progress... |
| comp_result | Hasil minggu ini! | This week's results! |
| comp_rank | Peringkat #{n} | Rank #{n} |
| comp_reward | Hadiah: {coins} koin + {diamonds} 💎 | Reward: {coins} coins + {diamonds} 💎 |
| comp_participate | Hadiah partisipasi: 5 💎 | Participation reward: 5 💎 |
| lb_local | Lokal (Server) | Local (Server) |
| lb_asia | Asia | Asia |
| lb_global | Global | Global |
| bracket_perunggu | Perunggu | Bronze |
| bracket_perak | Perak | Silver |
| bracket_emas | Emas | Gold |
| bracket_berlian | Berlian | Diamond |
| bracket_master | Master | Master |
| comp_new_week | Minggu baru dimulai! Tanam terbaikmu! | New week started! Plant your best! |
| comp_score | Skor: {score} | Score: {score} |

Simpan: chatgpt-strings-kompetisi-YYYYMMDD.md
```

### Fase 7 — Marketing & Launch

```
TUGAS 8 — Deskripsi Game + Teks Marketing
Tulis dalam ID dan EN:
1. Deskripsi game untuk halaman Roblox (maks 1000 karakter)
2. 3 judul thumbnail yang menarik (singkat, hype)
3. Tagline game (1 kalimat)
4. 5 poin "fitur utama" untuk deskripsi

Nada: seru, mengundang, ramah anak 9+.
Simpan: chatgpt-marketing-YYYYMMDD.md
```

### Fase 5 — Proofread Semua String

```
TUGAS PF — Proofread Lengkap
Baca SEMUA file string di imports/ (dari semua tugas sebelumnya):
- chatgpt-strings-lengkap-*.md
- chatgpt-lokalisasi-fase2-*.md
- chatgpt-deskripsi-bibit-*.md
- chatgpt-strings-fase2-toko-*.md
- chatgpt-strings-mutasi-cuaca-*.md
- chatgpt-strings-kompetisi-*.md

Cek:
1. Konsistensi nada (ceria, ramah anak 9+, tidak ada kata kasar/dewasa)
2. Tata bahasa ID dan EN (ejaan, tanda baca)
3. Placeholder {variabel} konsisten antar file (misalnya {time} vs {waktu})
4. Tidak ada duplikat key
5. Panjang teks cocok untuk UI mobile (tombol ≤20 karakter, tooltip ≤80)

Output: tabel perbaikan per file, kolom: Key | Sebelum | Sesudah | Alasan
Simpan: imports/chatgpt-proofread-YYYYMMDD.md
```

### Setelah Tiap Fase — Proofreading (per batch)

```
TUGAS PROOFREAD-BATCH (berulang)
Setiap kali ada batch string baru dari Claude Code:
- Cek konsistensi nada (ceria, ramah anak)
- Cek tata bahasa ID dan EN
- Cek placeholder {variabel} konsisten
- Laporkan perbaikan dalam tabel
```

---

## Catatan Umum

- **Claude Code** yang pasang semua hasil ke `src/` dan Studio
- AG dan GPT **tidak pernah** edit file di `src/` langsung
- Semua hasil taruh di `imports/` dengan format nama: `[ai]-[deskripsi]-YYYYMMDD.[ext]`
- Kalau ada konflik atau ketidakpastian, tanya Claude Code dulu
- Review `docs/panduan-delegasi.md` untuk anti-conflict rules lengkap

---

## Ronde 7 — AG: Prep Integration-Ready Modules (28 Des 2026)

> Copy-paste ke Anti-Gravity / Gemini

```
Tugas: Siapkan 30 draft module untuk integrasi ke src/ — fix issues, strip wiring, rename format

Kamu sudah bikin 32 draft Luau module di imports/draft/. CC sudah review semuanya dan menemukan 11 issues.

=== 1. Fix 11 issues ini di file draft ===

| File | Issue | Fix |
|---|---|---|
| CodeRedeemSystem.luau | globalUses in-memory, reset saat restart | Tambah DataStore GetAsync/SetAsync untuk globalUses counter, wrap pcall |
| CombatSystem.luau | os.time() granularity 1s, cooldown <1s ga enforce | Ganti os.time() → os.clock() di lastAttackAt |
| ServerValidation.luau | Sama, os.time() untuk attack cooldown | Ganti os.time() → os.clock() |
| ReportBlock.luau | CanSend = not muted global, mute semua orang | Hapus updateChatMute(). Tambah comment: -- shortcut: mute global bukan per-blocker, upgrade ke client-side filter saat Fase 5 |
| SeedShop.luau | purchasedInWindow unbounded | Tambah cleanup: if data.w ~= currentWindow then table.clear(data) end di awal buy() |
| SeedShop.luau | buySeedd typo alias | Hapus line SeedShop.buySeedd = SeedShop.buy |
| SafetyNet.luau | grantFreeSeeed typo | Rename ke grantFreeSeed |
| SafetyNet.luau | MAX_PER_SESSION misleading | Rename ke MAX_PER_SERVER_LIFE + comment |
| WeeklyJudging.luau | isLocked name collision (variable + function) | Rename local variable ke lockState |
| ReceiptHandler.luau | No retry saat profile nil | Tambah 3x retry loop: for i = 1, 3 do profile = resolver(player); if profile then break end; task.wait(1) end |
| ReceiptHandler.luau | Placeholder product IDs | Tambah comment: -- TODO: ganti dengan real DevProduct IDs sebelum publish |

=== 2. Buat versi "integration-ready" di imports/draft/ready/ ===

Untuk setiap file di imports/draft/*.luau:
- Strip blok -- [AG-T8] sampai -- [/AG-T8] (conditional require)
- Ganti dengan direct require pattern:
  - Shared modules: local Config = require(script.Parent.Config)
  - Server modules yang perlu shared: local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
- Rename file: .luau → .lua
- Header comment: ganti imports/draft/X.luau → lokasi final, contoh: -- ServerScriptService.SeedHunt.SeedShop
- Simpan di imports/draft/ready/

=== 3. Mapping file → lokasi ===

src/shared/: MutationSystem, CompetitionScoring, ToolShopConfig, AchievementsConfig, RemoteRegistry, AudioAssets, BalanceSheet, EventSystem
  (SeedRarity + LocalizationEntries sudah di src/shared/, SKIP)

src/server/: WeatherSystem, LoginStreak, DailyQuests, CodeRedeemSystem, SeedShop, ToolShop, SafetyNet, ReceiptHandler, PolicyCheck, DiamondEconomy, TradeSystem, LeaderboardStore, WeeklyJudging, GamePassHandler, GiftingSystem, ChatSetup, ReportBlock, AnalyticsLogger, ForestMatchmaking, WildSeeds, CombatSystem, PvPSystem, ServerValidation

src/client/: MutationVisuals, HighlightManager

=== 4. Bikin imports/draft/ready/wiring-snippet.lua ===

Script snippet yang CC bisa paste ke Main.server.lua untuk require semua module baru.

Simpan semua hasil di imports/draft/ready/. CC tinggal copy ke src/.
```

### Hasil AG Ronde 7

- ✅ Upload 15 model `.glb` sisanya ke akun `g_breel` (`7416576273`, seluruhnya `Approved`) → manifest 36 model tersimpan di `imports/model/asset-ids.json` (insert ke Studio ditangani CC).
- ✅ Terapkan 11 fix pada 8 file di `imports/draft/*.luau` (`CodeRedeemSystem`, `CombatSystem`, `ServerValidation`, `ReportBlock`, `SeedShop`, `SafetyNet`, `WeeklyJudging`, `ReceiptHandler`).
- ✅ Siapkan 33 modul integration-ready (`.lua`, strip `[AG-T8]`, direct `require`) di `imports/draft/ready/{shared,server,client}/` (8 Shared, 23 Server, 2 Client; modul server di `[AG-T8]` milik Shared dihapus agar aman di client) + `imports/draft/ready/wiring-snippet.lua` untuk `Main.server.lua`. (`SeedRarity`, `LocalizationEntries`, dan `MapLayout` di-skip).
- ⏳ Langkah CC: copy isi `imports/draft/ready/{shared,server,client}/` ke `src/`, tempel snippet ke `Main.server.lua`, lalu jalankan lint/TestEZ di Studio.

---

## Ronde 7 — GPT: Asset Mapping + GamePass List (28 Des 2026)

> Copy-paste ke ChatGPT Plus

```
Tugas: Siapkan 3 file data pendukung untuk integrasi Seed Hunt.

=== GPT-AM: Asset Mapping Table ===
Bikin file imports/chatgpt-asset-mapping-20261228.md berisi tabel mapping model → penggunaan in-game:

| Model Name | Asset ID | Kategori | Dipakai di | Notes |
|---|---|---|---|---|
| sv-petak-tanah | 107359775870229 | Kebun | MapLayout, Garden.lua | Plot tanaman utama |
| sv-kios | 76171704794250 | Toko | MapLayout | Toko bibit |
| sv-lapak | 86447134964673 | Toko | MapLayout | Lapak jual |
| ...dst semua 36 model |

Kategori: Kebun, Toko, Hutan, Senjata, Dekorasi, Lencana, Mutan, Alat

Referensi asset ID: imports/model/asset-ids.json
Model list: sv-akar, sv-batu, sv-batu-lumut, sv-bos-beruang, sv-bunga, sv-gerbang-hutan, sv-jamur, sv-kaleng-siram, sv-kios, sv-laba-laba-mutan, sv-lapak, sv-lencana-berlian, sv-lencana-emas, sv-lencana-master, sv-lencana-perak, sv-lencana-perunggu, sv-pagar, sv-palu, sv-papan-nama, sv-papan-ranking, sv-pedang, sv-petak-spesial, sv-petak-tanah, sv-podium, sv-pohon-hutan-1, sv-pohon-hutan-2, sv-pohon-hutan-3, sv-pohon-kebun, sv-potion, sv-pupuk, sv-semak, sv-semak-duri, sv-serigala-mutan, sv-sprinkler, sv-tongkat, sv-ular-mutan

=== GPT-GP: GamePass & DevProduct ID List ===
Bikin imports/chatgpt-gamepass-devproduct-20261228.md:
- Daftar semua GamePass yang dibutuhkan game (dari draft GamePassHandler, ReceiptHandler, DiamondEconomy)
- Daftar semua DevProduct
- Suggested harga Robux
- Format: | Nama | Tipe | Harga Robux | Deskripsi | Dipakai di module |

=== GPT-PF: Proofread All Strings ===
Review imports/draft/LocalizationEntries.luau:
- Cek typo bahasa Indonesia dan Inggris
- Cek konsistensi tone (casual, cocok anak 10-15 tahun)
- Cek placeholder {variable} konsisten
- Output: imports/chatgpt-proofread-20261228.md

Simpan semua di imports/.
```

### Hasil GPT Ronde 7

- ✅ GPT-AM: Pemetaan 36 model → `imports/chatgpt-asset-mapping-20261228.md`.
- ✅ GPT-GP: Inventaris produk dan usulan harga → `imports/chatgpt-gamepass-devproduct-20261228.md`.
- ✅ GPT-PF: Proofread draft lokalisasi → `imports/chatgpt-proofread-20261228.md`. Koreksi dan cek teks dalam UI menunggu integrasi.

---

## Ronde 8 — AG: Import Aset ke Studio + Review Fase 1 (28 Des 2026)

> Copy-paste ke Anti-Gravity / Gemini

```
Seed Hunt — Ronde 8: Import aset ke Studio + review kode

=== TOOLS & SKILL ===
- Roblox Studio MCP: list_roblox_studios → dapat studio_id, lalu pakai tools ini:
  - insert_asset(studio_id, assetId, assetType="Model", parentPath) — insert model/image dari asset ID
  - execute_luau(studio_id, script) — jalankan Luau di Studio (anchor, rename, move, set property)
  - search_game_tree(studio_id, query) — cari instance di Explorer
  - inspect_instance(studio_id, path) — baca property instance
  - multi_edit(studio_id, edits) — batch edit banyak instance sekaligus
  - screen_capture(studio_id) — screenshot Studio
  - get_console_output(studio_id) — baca output/error
  - open_cloud_invoke(studio_id, method, path, body) — API call (upload image dll)
  - upload_image(studio_id, filePath) — upload gambar ke Roblox
  - store_image(studio_id, url, name) — simpan image dari URL ke asset

- Roblox Skills (load dengan get_roblox_skill):
  - rbx-import-asset — cara import model/image ke Studio
  - rbx-scene-analysis — cek performa scene

- Studio ID: SELALU jalankan list_roblox_studios() dulu sebelum pakai tool lain. ID berubah kalau Studio di-restart.
- Place: Seed Hunt (placeId 71048921342079)

=== TUGAS 1: INSERT 36 MODEL KE STUDIO ===

Asset ID sudah ada di imports/model/asset-ids.json.
Untuk setiap model:
1. insert_asset(studio_id, assetId=<id dari json>, assetType="Model", parentPath="game.Workspace")
2. execute_luau: rename jadi nama yang bener, pindah ke folder yang tepat, anchor semua BasePart

Organisasi folder di Workspace:
- Workspace.Models.Kebun/ → petak-tanah, pagar, papan-nama, pohon-kebun
- Workspace.Models.Toko/ → lapak, kios
- Workspace.Models.Dekorasi/ → batu, semak, bunga, sprinkler, podium
- Workspace.Models.Hutan/ → gerbang-hutan, pohon-hutan-1/2/3, jamur, akar, batu-lumut, semak-duri
- Workspace.Models.Mutan/ → serigala-mutan, laba-laba-mutan, ular-mutan, bos-beruang
- Workspace.Models.Senjata/ → pedang, palu, tongkat
- Workspace.Models.Alat/ → kaleng-siram, pupuk, potion
- Workspace.Models.Kompetisi/ → papan-ranking, petak-spesial, lencana-*

Contoh execute_luau anchor semua:
local model = game.Workspace:FindFirstChild("ModelName")
if model then
  for _, p in model:GetDescendants() do
    if p:IsA("BasePart") then p.Anchored = true end
  end
end

=== TUGAS 2: UPLOAD 17 IKON KE STUDIO ===

File ikon di imports/ikon/*.png (17 file).
Untuk setiap ikon:
1. upload_image(studio_id, filePath="imports/ikon/<nama>.png")
   ATAU open_cloud_invoke POST /assets/v1/assets dengan assetType "Decal"
2. Simpan asset ID yang didapat
3. Bikin StringValue di ReplicatedStorage.Assets.Icons, nama = key ikon, Value = "rbxassetid://<id>"

Kalau upload_image butuh permission yang belum di-grant:
- Jalankan get_permissions(studio_id) untuk cek
- Kalau upload_directories kosong, kasih tau user untuk tambah folder imports/ di
  Studio > File > Assistant Settings > MCP Permissions > Local file access

Daftar ikon (dari imports/ikon/):
- 6 UI: koin, diamond, toko, tas, gear, tutup
- 7 bibit: wortel, tomat, jagung, stroberi, labu, semangka, cabai
- 10 mutasi: gigantisme, kerdil, bercahaya, beracun, kristal, api, es, emas, bayangan, pelangi

Simpan semua asset ID di: imports/ikon/asset-ids.json

=== TUGAS 3: REVIEW KODE FASE 0+1 (AG-R1) ===

Review semua file di src/:
- src/server/Data.lua — ProfileStore, session lock, migrate
- src/server/LiveConfig.lua — ConfigService cached wrapper
- src/server/Admin.lua — admin commands
- src/server/Main.server.lua — entry point
- src/server/Remotes.lua — remote validation + rate limit
- src/server/Weather.lua — kill switch cuaca

Fokus cari:
1. Race condition (ProfileStore session stolen, concurrent writes)
2. Memory leak (event connections tidak di-disconnect)
3. Exploit (client bisa bypass, rate limit bisa diakali)
4. Strict typing issues (missing type annotations)
5. Data loss scenario (profile save gagal, version mismatch)

Format: tabel | Temuan | Severity | File:Line | Saran Fix |
Simpan: imports/review/antigravity-review-fase1-20261228.md
```

### Hasil AG Ronde 8

- ✅ **Tugas 1 (Insert 36 Model):** Seluruh 36 model `sv-*` sudah di-insert ke `Workspace.Models/{Kebun,Toko,Dekorasi,Hutan,Mutan,Senjata,Alat,Kompetisi}`, seluruh 110 `BasePart` di-anchor, 0 script berbahaya.
- ✅ **Tugas 2 (Upload Ikon):** Seluruh 23 ikon (`6 UI + 7 bibit + 10 mutasi`) sudah di-upload (`assetType: "Image"`, `Approved`), disimpan ke `ReplicatedStorage.Assets.Icons` (23 `StringValue`) & `imports/ikon/asset-ids.json`.
- ✅ **Tugas 3 (`AG-R1`):** Review 6 file `src/server/` selesai → `imports/review/antigravity-review-fase1-20261228.md` (8 temuan).

---

## Ronde 8 — GPT: Ikon Mutasi Buta Warna (28 Des 2026)

> Copy-paste ke ChatGPT Plus

```
Seed Hunt — Ronde 8: Perbaiki ikon mutasi untuk aksesibilitas buta warna

=== TUGAS: REDO IKON MUTASI (BUTA WARNA FRIENDLY) ===

Tool: DALL-E (generate image di chat ini)

10 ikon mutasi yang sudah ada perlu DIBIKIN ULANG karena belum ramah buta warna.
Aturan: JANGAN hanya bedakan lewat warna. Setiap mutasi harus punya BENTUK/SIMBOL yang berbeda,
supaya pemain buta warna (protanopia, deuteranopia, tritanopia) bisa bedakan.

Daftar (1 ikon per mutasi, 64x64 PNG, latar transparan):

1. Gigantisme — PANAH KE ATAS BESAR + bibit raksasa, warna kuning
2. Kerdil — PANAH KE BAWAH + bibit mini, warna biru muda
3. Bercahaya — BINTANG/SINAR + bibit, warna kuning keemasan
4. Beracun — TENGKORAK + tetesan, warna ungu (BUKAN hijau)
5. Kristal — BENTUK DIAMOND/FACET + bibit transparan, warna biru es
6. Api — SEGITIGA API + bibit, warna oranye
7. Es — KEPINGAN SALJU (snowflake shape) + bibit, warna biru putih
8. Emas — LINGKARAN KOIN + bibit metalik, warna emas
9. Bayangan — BULAN SABIT + siluet gelap, warna hitam + ungu
10. Pelangi — GARIS-GARIS DIAGONAL (striped pattern) + bibit, multi-warna high contrast

Style: flat bold, outline tebal hitam 3px, warna saturated, NO gradasi halus.
Setiap ikon harus bisa dibedakan HANYA dari bentuk/silhouette (tanpa warna).

Test: kalau ikon dijadikan hitam-putih (grayscale), masih bisa dibedakan? Kalau tidak, ubah bentuknya.

Simpan: imports/ikon/chatgpt-ikon-mutasi-[nama].png (timpa yang lama)
Bikin juga 1 sheet preview: semua 10 dalam 1 gambar, 2 baris x 5 kolom, label nama di bawah.
```

### Hasil GPT Ronde 8

- ✅ Sepuluh PNG mutasi 64 × 64 diganti di `imports/ikon/`. Pratinjau berlabel tersedia di `imports/chatgpt-preview-ikon-mutasi-20261228.png`.
- ✅ CC-1n: Laporan dan simulasi protanopia, deuteranopia, tritanopia, dan grayscale tersedia di `imports/chatgpt-colorblind-check-20261228.md`.
- ✅ CC-1c: Rencana 31 upload tersedia di `imports/chatgpt-icon-upload-plan-20261228.md`.
- ✅ CC-5b: Sembilan arahan pencarian tersedia di `imports/chatgpt-audio-ids-20261228.md`. ID menunggu pemilihan dan pengecekan aset.

---

## Ronde 9 — AG: Quaternius Tanaman + Dekorasi (28 Des 2026)

> Copy-paste ke Anti-Gravity / Gemini

```
Seed Hunt — Ronde 9: Aset Quaternius CC0 untuk tanaman & dekorasi

=== TOOLS & SKILL ===
- Blender CLI: F:\apk\blender\blender.exe --background --python script.py
- Roblox Studio MCP: list_roblox_studios dulu, lalu upload_image / insert_asset / open_cloud_invoke
- Skill: rbx-import-asset (cara import FBX/GLTF ke Studio)
- Lisensi: Quaternius CC0 — boleh dipakai dan diubah, tidak perlu atribusi wajib (tetap catat sumbernya)

=== TUGAS 1: DOWNLOAD PACK ===
Ambil dari https://quaternius.com (resmi saja):
- Ultimate Crops Pack
- Ultimate Nature Pack
Simpan di: imports/quaternius/crops/ dan imports/quaternius/nature/
Catat di imports/quaternius/SOURCES.md: nama pack, URL, lisensi, tanggal download.

=== TUGAS 2: BIBIT × 5 TAHAP TUMBUH (7 bibit) ===
Bibit: wortel, tomat, jagung, stroberi, labu, semangka, cabai
Per bibit 5 tahap: tahap-1 (tunas kecil) sampai tahap-5 (matang, siap panen)
- Pilih model crops yang paling cocok per bibit, scale tiap tahap (tunas ±1 stud → matang ±4 stud)
- Warna sesuai palet game, kalau perlu recolor di Blender
- Batas: ≤1.500 tri per tanaman
- Script: imports/quaternius/blender-bibit.py
- Export: imports/quaternius/out/bibit-<nama>-tahap<1-5>.fbx (35 file)

=== TUGAS 3: POHON, BATU, SEMAK DEKORASI ===
- Pohon: 2 variasi dari nature pack → imports/quaternius/out/dekor-pohon-1.fbx, -2.fbx
- Batu: 2 variasi → dekor-batu-1.fbx, -2.fbx
- Semak: 2 variasi → dekor-semak-1.fbx, -2.fbx
- Batas: pohon ≤10k tri, batu/semak ≤1.500 tri

=== TUGAS 4: UPLOAD KE ROBLOX ===
Sama seperti Ronde 8: upload via open_cloud_invoke (assetType Model), simpan asset ID di:
imports/quaternius/asset-ids.json
Format: { "bibit-wortel-tahap1": { "assetId": "...", "moderationState": "..." }, ... }
Kalau upload ditolak (permission), laporkan — jangan ubah path atau skip diam-diam.

=== OUTPUT ===
Laporkan: jumlah file, daftar asset ID, tri count per model, pack mana yang dipakai per bibit.
Simpan laporan: imports/review/antigravity-quaternius-20261228.md
```

### Hasil AG Ronde 9

- ✅ **Tugas 1 (Download):** `Ultimate Crops Pack` (`102` FBX via Drive resmi `quaternius.com`) → `imports/quaternius/crops/` & `Ultimate Nature Pack` (`150` FBX via mirror itch.io resmi Quaternius) → `imports/quaternius/nature/`, sumber & lisensi CC0 dicatat di `imports/quaternius/SOURCES.md`.
- ✅ **Tugas 2 & 3 (Export FBX):** `35` model bibit (`7 × 5` tahap, `60–1.440` tri ≤ `1.500`, `cabai` pakai base `Tomato_1..4` dengan buah dipanjangkan & recolor merah cabai) + `6` model dekorasi (`dekor-pohon-1..2` `2.888`/`1.704` tri, `dekor-batu-1..2` `70`/`70` tri, `dekor-semak-1..2` `364`/`796` tri) diekspor ke `imports/quaternius/out/`.
- ✅ **Tugas 4 (Upload & Laporan):** Seluruh `41/41` model di-upload (`assetType: "Model"`, `Approved`) → `imports/quaternius/asset-ids.json` & laporan `imports/review/antigravity-quaternius-20261228.md`.

---

## Ronde 9 — GPT: Harga GamePass & DevProduct (28 Des 2026)

> Copy-paste ke ChatGPT Plus

```
Seed Hunt — Ronde 9: Finalisasi harga Robux

Acuan: imports/chatgpt-gamepass-devproduct-20261228.md (versi sebelumnya).

=== TUGAS 1: FINALISASI HARGA ===
Untuk tiap GamePass dan DevProduct di file itu:
- Harga Robux final (pertimbangkan: tidak merusak ekonomi game, tidak lebih mahal dari 2× harga paket setara)
- Alasan singkat per item (1 kalimat)
- Tandai yang masih butuh keputusan user

=== TUGAS 2: DAFTAR ID YANG PERLU DIBUAT ===
Buat tabel untuk user, isi: Nama | Tipe (GamePass/DevProduct) | Harga Robux | Dibuat di (Creator Hub) | ID hasil (kosong, diisi user)
Ini dipakai untuk mengganti placeholder ID di ReceiptHandler dan GamePassHandler.

=== TUGAS 3: CEK TEKS ===
Cocokkan nama dan deskripsi item dengan imports/chatgpt-proofread-20261228.md.
Kalau ada beda, pakai versi proofread.

Simpan: imports/chatgpt-gamepass-final-20261228.md
```

### Hasil GPT Ronde 9

- ✅ Harga dasar, delapan slot ID, dan teks produk ID–EN → `imports/chatgpt-gamepass-final-20261228.md`.
- Mulai staging dengan tiga Game Pass dan dua paket berlian awal. Paket Ramuan, alternatif Petak Ekstra, serta paket 1.000/5.000 berlian memiliki keputusan terpisah di tabel.

---

## Ronde 10 — AG: Sisa Fase 1–4 + Fix Review (28 Des 2026)

> Copy-paste ke Anti-Gravity / Gemini
> Aturan: taruh SEMUA hasil di `imports/draft/` atau `imports/draft/fixes/`. JANGAN edit `src/`. CC yang copy ke `src/` dan tes di Studio.

```
Seed Hunt — Ronde 10: sisa Fase 1–4 + fix review. Semua draft, CC yang integrasi.

=== TOOLS & SKILL ===
- Roblox Studio MCP: list_roblox_studios dulu. Tools: execute_luau, inspect_instance, search_game_tree, multi_edit, insert_asset, screen_capture, get_console_output, get_permissions
- Skill: rbx-perf-profiling (budget part), rbx-scene-analysis (cek instance count), rbx-configs-experimentation (ConfigService), roblox-dev:luau-strict-typing
- Blender CLI: F:\apk\blender\blender.exe --background --python script.py
- ForgeGUI: JANGAN dipakai, UI tetap urusan CC.

=== A. FIX 8 TEMUAN REVIEW (imports/review/antigravity-review-fase1-20261228.md) ===
Untuk tiap file yang kena temuan, tulis versi lengkap yang sudah difix ke imports/draft/fixes/<NamaFile>.lua:
1. Weather.lua — pindahkan cek LiveConfig.flag("WeatherEnabled") sebelum SetAttribute("weather")
2. LiveConfig.lua — bungkus GetConfigAsync di task.spawn, require langsung return DEFAULTS
3. Remotes.lua — pakai LiveConfig.get untuk RestockSeconds, OfflineCap, MaxBuy, MaxStacks, RateLimit. Tambah cek Config.RateLimit eksplisit di OnServerInvoke
4. Data.lua — set profile.Data.lastSeen = os.time() di OnSave
5. Admin.lua — cmdBan: cek findOnline dulu sebelum GetUserIdFromNameAsync. cmdReset: reset loginStreak, lastLogin, items, pending, purchases
6. Main.server.lua — panggil Garden.unbind(player) sebelum return kalau data nil
Setiap file: tulis HANYA diff penjelasan di atas + file lengkap. Jangan ubah yang lain.

=== B. KELANGKAAN BIBIT + LOCALIZATION (cek dulu) ===
- Cek imports/draft/SeedRarity.luau dan LocalizationEntries.luau. Kalau sudah lengkap, tulis "sudah" di laporan. Kalau kurang, lengkapi di imports/draft/.

=== C. LUAU DRAFT FASE 1 (kontrol & onboarding logika, bukan UI) ===
imports/draft/Onboarding.luau — state machine 2 tahap:
- Tahap 1: masuk → dapat lahan → zoom kamera → panah ke bibit gratis (Wortel)
- Tahap 2: tanam → tunggu panen 30 dtk → panah ke lapak jual → panah ke toko
- Simpan progres di profile.Data.onboarding (int step), skip kalau sudah selesai
- Fungsi: getStep(profile), advance(player, step), isDone(profile)
- Teks: pakai key dari imports/chatgpt-strings-onboarding-20261227.md (jangan hardcode)

imports/draft/ServerFull.luau — server penuh:
- Saat MaxPlayers penuh, kirim pesan ke pemain, teleport ke server lain (TeleportService + ReserveServer / cari server kosong via MemoryStore)
- Fungsi: findOpenServer(), redirectFullServer(player)

imports/draft/Controls.luau — kontrol:
- ProximityPrompt untuk lahan/toko, tap-to-plant (HP, pakai pointer), gamepad via ContextActionService (kalau belum pakai InputActionSystem)
- Cek Roblox skill: get_best_practices query "Input Action System" dulu, pakai itu kalau ada.

=== D. BUDGET PART + STREAMING (audit, bukan kode) ===
- Hitung part per kebun dari model imports/model/asset-ids.json + asumsi jumlah instance per petak
- Target ≤3.000 part per kebun. Laporkan angka aktual, sarankan StreamingEnabled setting dan anchor lahan Persistent.
- Simpan: imports/review/antigravity-budget-fase1-20261228.md

=== E. INSERT QUATERNIUS KE STUDIO ===
- Pakai imports/quaternius/asset-ids.json (36 aset, Approved)
- insert_asset tiap aset ke Workspace.Models.Tanaman dan Workspace.Models.Dekorasi, anchor semua BasePart
- Laporkan: berapa berhasil, berapa gagal, pesan error

=== F. REVIEW FASE 2 & 3 (AG-N, AG-R2, AG-R3) ===
Setelah draft Fase 2–3 (SeedShop, ToolShop, SafetyNet, ReceiptHandler, DiamondEconomy, TradeSystem, MutationSystem, WeatherSystem) di imports/draft/:
- Cek: infinite money loop, ROI alat vs income/menit, race di trade, exploit di ProcessReceipt
- Simpan: imports/review/antigravity-review-fase2-3-20261228.md (tabel Temuan | Severity | File:Line | Saran)

=== OUTPUT RINGKAS ===
Di akhir, tulis laporan singkat: file apa saja yang dibuat/diubah, apa yang gagal, apa yang perlu keputusan user.

### Hasil AG Ronde 10

- ✅ **A (Fix 8 temuan):** 6 file lengkap di `imports/draft/fixes/{Weather,LiveConfig,Remotes,Data,Admin,Main.server}.lua` (`src/` tidak disentuh).
- ✅ **B (Rarity & Localization):** `imports/draft/SeedRarity.luau` & `LocalizationEntries.luau` **sudah** lengkap.
- ✅ **C (Draft Fase 1):** `imports/draft/{Onboarding,ServerFull,Controls}.luau` (`Controls` memakai Input Action System `InputContext`/`InputAction`/`InputBinding` + `PreferredInput`).
- ✅ **D (Budget Part):** `imports/review/antigravity-budget-fase1-20261228.md` (`1.072` part aktual, `182–744` part/kebun ≤ `3.000`, saran `StreamingTargetRadius = 256` & `Persistent`).
- ✅ **E (Insert Quaternius):** `41/41` berhasil di-insert (`35` ke `Workspace.Models.Tanaman`, `6` ke `Workspace.Models.Dekorasi`), `46` `BasePart` di-anchor, `0` gagal.
- ✅ **F (Review Fase 2–3):** `imports/review/antigravity-review-fase2-3-20261228.md` (7 temuan + audit ROI alat).

---

## Ronde 10 — GPT: Key String Hilang + Cek UI (28 Des 2026)

> Copy-paste ke ChatGPT Plus

```
Seed Hunt — Ronde 10: cek key string untuk UI yang akan dibuat CC

=== TUGAS 1: CEK KEY HILANG ===
Daftar semua key yang dipakai di UI spec (imports/chatgpt-ui-spec-20261227.md) dan
bandingkan dengan semua file string (imports/chatgpt-strings-*.md, imports/chatgpt-lokalisasi-fase2-*.md, imports/chatgpt-deskripsi-bibit-*.md, imports/chatgpt-strings-onboarding-*.md).
Output tabel: Screen | Key yang dibutuhkan | Sudah ada? | Kalau belum: ID | EN
Simpan: imports/chatgpt-key-hilang-20261228.md

=== TUGAS 2: LOCALIZATION CSV UPDATE ===
Tambahkan key baru dari TUGAS 1 ke imports/chatgpt-localization-table.csv (format sama, tanpa duplikat).
Simpan sebagai: imports/chatgpt-localization-table-v2-20261228.csv

=== TUGAS 3: TEKS ONBOARDING DICEK ===
Cocokkan teks step onboarding (imports/chatgpt-strings-onboarding-20261227.md) dengan 2 tahap ini:
- Tahap 1: masuk, dapat lahan, zoom kamera, panah ke bibit gratis
- Tahap 2: tanam, panen 30 dtk, panah lapak, panah toko
Kalau ada step yang belum punya teks, tambahkan. Tandai dengan "BARU".
```

### Hasil GPT Ronde 10

- ✅ Audit 17 layar dan 107 key baru ID–EN → `imports/chatgpt-key-hilang-20261228.md`.
- ✅ CSV v2 tervalidasi dengan 419 key unik → `imports/chatgpt-localization-table-v2-20261228.csv`.
- ✅ Dua tahap onboarding dan 5 langkah BARU → `imports/chatgpt-strings-onboarding-20261227.md`, bagian Ronde 10.

---

## Ronde 11 — AG: Integrasi + Fase 1–4 ke src/ (28 Des 2026)

> Copy-paste ke Anti-Gravity / Gemini
> Perubahan aturan (atas perintah user, berlaku mulai Ronde 11): AG boleh edit `src/` dan `default.project.json`. CC tidak lagi ngoding. Commit git dilakukan user setelah tes.

```
Seed Hunt — Ronde 11: integrasi modul + bangun Fase 1–4 di src/. Kamu yang kerjain semua.

=== SKILL YANG WAJIB DILOAD DULU (get_roblox_skill) ===
- roblox-dev:roblox-architecture — struktur server/client/shared
- roblox-dev:luau-strict-typing — semua file --!strict
- roblox-dev:roblox-datastores — ProfileStore, jangan ubah skema tanpa migrasi
- roblox-dev:roblox-security — validasi remote, rate limit, jangan percaya client
- roblox-dev:roblox-ui — layout UI
- roblox-dev:roblox-testing — unit test pakai TestEZ
- rbx-configs-experimentation — LiveConfig, kill switch
- rbx-instrument-analytics — AnalyticsService economy events
- rbx-perf-profiling — budget part
- rbx-import-asset — kalau ada aset baru
Sebelum bikin sistem baru: get_best_practices (query nama sistem). Pakai API Roblox yang disarankan.

=== TOOLS ===
- Roblox Studio MCP: list_roblox_studios dulu. execute_luau, script_read, script_search, inspect_instance, get_console_output, start_stop_play, screen_capture.
- Sync kode ke Studio: tools/install.js (baca src/, generate, kirim ke Studio). Cek console setelah sync.
- Rojo: default.project.json. Tambah path baru di sana kalau ada folder baru.
- ForgeGUI: kalau sesi kamu punya MCP ForgeGUI, pakai untuk UI. Kalau tidak, buat UI pakai Instance Luau biasa di client, mengikuti imports/chatgpt-ui-spec-20261227.md.
- Lapor kalau sesuatu tidak bisa dijalankan, jangan diam-diam di-skip.

=== URUTAN KERJA (checkpoint tiap langkah: sync Studio, cek console kosong dari error) ===

LANGKAH 1 — 6 FIX REVIEW
Terapkan file di imports/draft/fixes/ ke src/server/ (Weather, LiveConfig, Remotes, Data, Admin, Main.server.lua). Cek isi tiap fix dulu, jangan copy buta.
Cek juga temuan OnServerInvoke rate limit (Remotes.lua).

LANGKAH 2 — 33 MODUL INTEGRASI
Copy isi imports/draft/ready/shared/ → src/shared/, server/ → src/server/, client/ → src/client/.
Tempel imports/draft/ready/wiring-snippet.lua ke src/server/Main.server.lua.
Jangan tulis ulang modul yang sudah ada di src/ tanpa cek dulu. Kalau bentrok, pilih yang lebih lengkap dan catat.

LANGKAH 3 — FASE 1 SISA
a. Kelangkaan bibit: cek src/shared/SeedRarity.lua, pastikan Config dan toko pakai tabel ini. Tambah tier Biasa/Langka/Epik/Legenda kalau belum.
b. LocalizationTable: pakai imports/chatgpt-localization-table-v2-20261228.csv. Buat script yang compile jadi tabel LocalizationTable (Source, Key, Context, id, en). Jangan duplikat key.
c. UI ForgeGUI (atau Instance biasa): HUD koin + diamond + level, inventori (3 tab: Bibit, Panen, Alat), toko bibit. Ikuti imports/chatgpt-ui-spec-20261227.md. Pakai key dari LocalizationTable, jangan hardcode teks.
d. Onboarding: pakai src/server/Onboarding.lua (dari imports/draft/Onboarding.luau), tampilkan teks dari imports/chatgpt-strings-onboarding-20261227.md. Dua tahap: masuk → lahan → kamera → panah bibit gratis; lalu tanam → panen 30 dtk → panah lapak → panah toko.
e. Server penuh: pakai ServerFull.luau. Pesan ke pemain, teleport ke server lain. Tes logic dengan mock.
f. Kontrol: ProximityPrompt untuk lahan dan toko. Tap-to-plant (sentuh). Gamepad lewat ContextActionService atau Input Action System (cek get_best_practices "Input Action System" dulu).
g. Setting Studio dari imports/review/antigravity-budget-fase1-20261228.md: StreamingTargetRadius = 256, lahan dan toko Persistent.

LANGKAH 4 — FASE 2 (drafts ada di imports/draft/)
Toko bibit (SeedShop), toko alat (ToolShop), anti-macet (SafetyNet), penyerap uang, analytics (AnalyticsLogger), ProcessReceipt (ReceiptHandler, idempotent pakai profile.purchases), PolicyService (PolicyCheck), diamond (DiamondEconomy).
Fix temuan review Fase 2–3 (imports/review/antigravity-review-fase2-3-20261228.md):
- Mutasi multiplier: batasi warna langka saling eksklusif (ambil maks, bukan kali). Target maks 50× total.
- SafetyNet: pakai next(profile.plants) ~= nil, bukan plantedCount.
- potion_pack: samakan isi dengan copy toko. Tambah inFlight table per PurchaseId.
- SeedShop: MaxBuy dari LiveConfig, cek MaxStacks 500.
- PupukBiasa: turunkan harga ke 25 koin.
- TradeSystem: total per itemKey, cek MaxStacks penerima, purge activeTrades, cek TradeEnabled, PlayerRemoving cleanup.
- WeatherSystem: pakai Config.WeatherCycle dan Config.Weathers, cek WeatherEnabled.
Pasang model alat (sv-pupuk, sv-potion, sv-kaleng-siram) dari Workspace.Models.Alat ke tempat yang benar.

LANGKAH 5 — FASE 3
Mutasi tiap panen (Emas, Raksasa, Pelangi, Beku, Listrik), multi-mutasi, berat acak, visual (MutationVisuals, client), cuaca (WeatherSystem), highlight (HighlightManager, maks 31), trade (TradeSystem).

LANGKAH 6 — FASE 4
Petak spesial per pemain, skor (CompetitionScoring: floor(log10(harga*rarity*mutasi))*1000), penjurian mingguan UTC (WeeklyJudging: lock deadline−5 menit, finalisasi +10 menit), leaderboard (LeaderboardStore: OrderedDataStore + MemoryStore), 5 bracket, hadiah partisipasi + 50% atas. Pasang sv-papan-ranking, sv-petak-spesial, sv-lencana-* ke tempat yang benar.

LANGKAH 7 — TES
- Unit test TestEZ untuk tiap modul baru di src/ (tests/ sesuai roblox-testing).
- Playtest di Studio: start_stop_play, cek console. Laporkan error.
- Pastikan semua remote punya rate limit dan validasi.

=== ATURAN ===
- Strict typing di semua file.
- Jangan pakai teks hardcode, pakai key LocalizationTable.
- Jangan ubah skema ProfileStore tanpa migrasi versi.
- Commit git: jangan. User yang commit setelah tes.
- Kalau ada keputusan desain yang tidak jelas (angka, aturan), tulis di laporan, jangan tebak.

=== LAPORAN AKHIR ===
Simpan: imports/review/antigravity-laporan-ronde11-20261228.md
Isi: file apa yang dibuat/diubah (path), hasil sync dan playtest, error yang tersisa, keputusan yang perlu user, tugas yang belum selesai.

### Hasil AG Ronde 11

- ✅ **Langkah 1–6 (Integrasi + Fase 1–4 ke `src/` & Studio):** Terapkan 6 fix `AG-R1`, copy 33 modul, kompilasi 419 key `LocalizationEntries` + `SeedHuntLocalization`, UI Fase 1 (`UiFase1.client.lua`), `Onboarding` 2 tahap, `ServerFull`, `Controls` (`InputAction`), fix seluruh temuan review Fase 2–3, pasang model alat & kompetisi di `Workspace.Map`, set `StreamingTargetRadius = 256` & `Persistent`.
- ✅ **Langkah 7 (Sync & Tes):** `node tools/install.js` sukses (60 modul/script: `14` Shared, `34` Server, `12` Client), Console Playtest **0 error**, unit test server **`14/14` lulus** (`tests/SeedHuntModules.spec.lua`).
- 📄 Laporan lengkap: `imports/review/antigravity-laporan-ronde11-20261228.md`.

---

## Ronde 11 — GPT: Panduan Langkah demi Langkah untuk User (28 Des 2026)

> Copy-paste ke ChatGPT Plus
> Tujuan: user dapat panduan manual yang jelas, tanpa istilah teknis yang membingungkan.

```
Seed Hunt — Ronde 11: panduan manual untuk user (bahasa Indonesia sederhana, langkah bernomor, tiap langkah ada "Kenapa penting" 1 kalimat).

Buat panduan untuk 8 tugas ini. Format: judul, waktu perkiraan, langkah 1–N, "Tanda selesai", "Kalau error".

1. BACKUP PLACE
Cara simpan salinan Seed Hunt dari Roblox Studio ke folder backups/ dengan nama SeedHunt-YYYYMMDD.rbxl.

2. STAGING UNIVERSE
Cara bikin universe salinan untuk tes (publish salinan, aktifkan "Studio Access to API Services"). Jelaskan bedanya dengan universe utama.

3. MAX PLAYERS 6 + THIRD-PARTY OFF (2 universe)
Di Creator Hub: Settings → Max Players = 6. Third-party sales & teleports = OFF. Lakukan di dua universe.

4. OPEN CLOUD KEYS
Cara bikin API key di Creator Hub (Open Cloud), scope yang dibutuhkan (asset:write, dll dari imports/ atau Dashboard), dan simpan di file .env di folder proyek. Tegas: JANGAN kirim key ini ke chat mana pun, dan JANGAN commit .env ke git.

5. MATURITY QUESTIONNAIRE
Cara isi questionnaire maturity di Creator Hub. Tips jawaban untuk game Seed Hunt (berkebun, anak 9+, tanpa kekerasan berat, ada PvP ringan di fase hutan, tidak ada konten dewasa). Tandai pertanyaan yang user harus jawab sendiri.

6. BUAT DEVPRODUCT DAN GAMEPASS
Pakai imports/chatgpt-gamepass-final-20261228.md sebagai daftar. Cara bikin tiap item di Creator Hub (Monetization → Passes / Developer Products), isi nama, deskripsi, harga Robux. Setelah jadi, catat ID tiap item ke tabel di file yang sama kolom "ID hasil".

7. ISI ALLOWLIST ADMIN
Jelaskan: ALLOWLIST ada di src/server/Admin.lua. Isi dengan UserId akun kamu (cara cek UserId di Roblox). Jangan share UserId ke orang lain.

8. TES 6 CLIENT DI STAGING
Cara tes dengan 6 akun/alt atau 6 window (Studio Test: Players 6, atau publish ke staging dan join bareng). Daftar yang harus dicek: lahan muncul, tanam, panen, jual, trade, pesan server penuh, cuaca, mutasi. Tabel kolom: Item tes | Hasil (OK/Gagal) | Catatan.

Simpan panduan: imports/panduan-manual-user-20261228.md

Di akhir panduan, satu ringkasan 5 baris: urutan kerja yang disarankan dari 1 sampai 8 dan kenapa.
```

---

## Status Tracking

Lihat [[Log Handoff]] untuk riwayat apa yang sudah dikerjakan.
Lihat [[Dashboard]] untuk overview proyek.
Lihat [[Balance]] untuk angka ekonomi.
