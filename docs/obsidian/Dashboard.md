---
tags: [proyek, roblox, seed-hunt]
---
# Seed Hunt — Dashboard

> Game Roblox berkebun + kompetisi tanaman mingguan.

## Status: Fase 0–1 Playable (versi pertama) · Compliance scan 2026-12-27: ✅ bersih (2 item pending)

| Fase | Status | Catatan |
|---|---|---|
| 0 — Setup & Core | 🔧 In Progress | ProfileStore, admin, ConfigService belum |
| 1 — Konten Awal | 🔧 In Progress | Gameplay OK, model 3D & UI belum |
| 2 — Ekonomi | ⏳ Belum | Toko stok, alat, monetisasi |
| 3 — Mutasi & Cuaca | ⏳ Belum | Mutasi, cuaca, trade |
| 4 — Kompetisi | ⏳ Belum | Petak spesial, leaderboard |
| 5 — Polish | ⏳ Belum | Map, suara, efek, UI lengkap |
| 6 — Monetisasi | ⏳ Belum | Game Pass, diamond |
| 7 — Soft Launch | ⏳ Belum | Test, analytics |
| 8 — Hutan | ⏳ Belum | Place terpisah, PvP |
| 9 — Event | ⏳ Belum | Mingguan, musiman |

## Link Cepat

- [[Timeline]] — semua tugas, dependency, apa yang bisa paralel sekarang
- [[Delegasi]] — siapa ngerjain apa, prompt template
- [[Log Handoff]] — apa yang sudah dikerjakan tiap AI
- [[Balance]] — angka ekonomi game (nanti dari AG)
- Rencana lengkap: `C:\Users\breel\Documents\roblox\RENCANA-GAME.md`
- Repo: `C:\Users\breel\Documents\roblox\`

## Tugas Per AI — Fase 0

### Claude Code
- [x] Rojo + Wally setup (`rokit.toml`, `default.project.json`, ProfileStore download langsung)
- [x] `--!strict` di semua file (selene/StyLua/luau-lsp belum)
- [x] Rancangan Fase 0 → `docs/desain/fase0.md` (skema v3, daftar Remote + limit)
- [x] ProfileStore: session locking, `Reconcile`, `EndSession`, version skema
- [x] Skema data lengkap: koin, diamond, inventori, upgrade, ID unik, mutasi, berat, petak spesial, hutan, hadiah tertunda, ID pembelian, `version`
- [x] Isi lahan di data pemain (`seedId`, `plantedAt`, mutasi, berat), rebuild saat masuk
- [x] `plantedAt` + `lastSeen`, tahap = f(now − plantedAt, offline 12 jam)
- [x] Inventori tumpuk per (seedId, mutasi, berat), batas 500
- [x] Rate limit 10/dtk per Remote per pemain (sudah ada sejak awal)
- [x] Config tanaman tabel di ConfigService (LiveConfig module + fallback)
- [x] Kill switch flags: trade, hutan, pembelian, kompetisi, cuaca
- [x] Integrasi admin module (draft AG → `src/server/Admin.lua`)
- [x] Admin: `Players:BanAsync` + rollback `VersionQuery`
- [x] Right to erasure: key `User_<userId>`, `AddUserId`
- [x] Scan aset impor — bersih, tidak ada kode berbahaya
- [x] Prototipe pindah ke Data (ProfileStore); wrapper lama dihapus
- [x] `leaderstats` koin + diamond dari profil

### Anti-Gravity
- [x] Review kode Fase 0 (`imports/review/antigravity-review-fase0-20261227.md` — 8 temuan: WeatherEnabled leak, LiveConfig yield, lastSeen OnSave, dll) ✅

### User (manual)
- [ ] Backup place → `backups/SeedHunt-<tanggal>.rbxl`
- [ ] Staging universe: publish salinan, "Studio Access to API Services" ON
- [ ] Max Players 6, third-party sales & teleports OFF di 2 universe
- [ ] Open Cloud keys di `.env` (TIDAK masuk git)
- [ ] Maturity & Compliance questionnaire
- [ ] Tes 6 client di staging
- [ ] Pasang plugin Rojo + Connect (setelah Claude Code setup Rojo)

---

## Tugas Per AI — Fase 1

### Claude Code + Anti-Gravity (Ronde 11)
- [x] Kelangkaan bibit: Biasa, Langka, Epik, Legenda (`Config.lua` + `SeedRarity.lua` + toko) ✅
- [x] LocalizationTable ID + EN (`SeedHuntLocalization` 419 key dari CSV v2 + `Strings.lua`) ✅
- [x] UI dasar: HUD koin + diamond + level, inventori 3 tab, toko bibit & alat (`Hud`, `Shop`, `UiFase1`) ✅
- [x] Onboarding: 2 tahap (`Onboarding.lua` + `Onboarding.client.lua` + key `chatgpt-strings-onboarding`) ✅
- [x] Server penuh: `ServerFull.lua` (`findOpenServer` + `redirectFullServer`) ✅
- [x] Kontrol: `ProximityPrompt`, tap-to-plant, Input Action System + `PreferredInput` (`Controls.lua` + `InputSetup.client.lua`) ✅
- [x] Budget ≤3.000 part per kebun; `StreamingTargetRadius = 256`, `Lahan1..6`/`Toko`/`Lapak` `Persistent` ✅

### Anti-Gravity (Ronde 9)
- [x] Download Quaternius Crops + Nature CC0 → 7 bibit × 5 tahap, pohon/batu/semak dekorasi (`imports/quaternius/`, 41 model uploaded `Approved`) ✅

### Anti-Gravity (Ronde 8)
- [x] D–J: 9 model kebun FBX ✅
- [x] 36 model stud-voxel GLB ✅ + uploaded ke Roblox ✅
- [x] Insert 36 model ke Studio via MCP (`Workspace.Models.*` + anchor) ✅
- [x] Upload ikon ke Studio via MCP (`assetType: "Image"`, `ReplicatedStorage.Assets.Icons` & `imports/ikon/asset-ids.json`) ✅
- [x] Review kode Fase 0+1 (`AG-R1` → `imports/review/antigravity-review-fase1-20261228.md`) ✅

### ChatGPT Plus (Ronde 9)
- [x] Finalisasi harga Robux GamePass + DevProduct, daftar ID yang perlu dibuat user (`imports/chatgpt-gamepass-final-20261228.md`)

### ChatGPT Plus (Ronde 8)
- [x] Tugas 3: 4 ikon UI navigasi ✅
- [x] Tugas 4: Deskripsi 7 bibit + string rarity ✅
- [x] Redo 10 ikon mutasi. Preview dan simulasi CVD tersedia di [[Log Handoff]].

---

## Tugas Per AI — Fase 2

### Claude Code + Anti-Gravity (Ronde 11)
- [x] Toko bibit: stok global 5 menit + integrasi `LiveConfig` & `MaxStacks` (`SeedShop.lua`, `Shop.lua`) ✅
- [x] Toko alat: sprinkler, pupuk, potion, kaleng siram (`ToolShop.lua`, `PupukBiasa = 25`) ✅
- [x] Anti-macet: `SafetyNet.lua` (cooldown 10 menit, cek `next(profile.plants)`) ✅
- [x] Penyerap uang: upgrade petak + alat consumable ✅
- [x] `AnalyticsService:LogEconomyEvent` via `AnalyticsLogger.lua` ✅
- [x] `ProcessReceipt` idempotent via `profile.purchases` + `inFlight` lock (`ReceiptHandler.lua`; ID asli menunggu Creator Hub) ✅
- [x] `PolicyService` cek sebelum item acak berbayar (`PolicyCheck.lua` + `CanBuyRandomItem`) ✅
- [x] Sumber diamond: login harian, achievement, quest (`DiamondEconomy.lua`, `LoginStreak.lua`, `DailyQuests.lua`) ✅
- [x] Penyerap diamond: skip restock 15, paket Legenda 80, kosmetik (`DiamondEconomy.lua`) ✅
- [x] Pasang model alat (`sv-pupuk`, `sv-potion`, `sv-kaleng-siram`) ke `Workspace.Map.Toko.ToolDisplays` & `Assets.Tools` ✅

### Anti-Gravity
- [x] K: Pupuk FBX (84 tri ≤ 100) ✅
- [x] L: Potion FBX (104 tri ≤ 120) ✅
- [x] M: Kaleng siram FBX (116 tri ≤ 150) ✅
- [x] N: Review balance Fase 2 (cek ekonomi bocor, ROI alat) → `imports/review/antigravity-review-fase2-3-20261228.md` ✅
- [x] Review kode Fase 2 → `imports/review/antigravity-review-fase2-3-20261228.md` ✅

### ChatGPT Plus
- [x] Tugas 5: String toko alat detail (restock, buy confirm, sell confirm, dll)

---

## Tugas Per AI — Fase 3

### Claude Code + Anti-Gravity (Ronde 11)
- [x] Mutasi tiap panen: Emas, Raksasa, Pelangi, Beku, Listrik (`Config.lua` + `Garden.lua`) ✅
- [x] Multi-mutasi + tumpukan pengali (`MutationSystem.lua`, warna eksklusif, cap `50×`) ✅
- [x] Berat/ukuran acak per buah (`Garden.lua`) ✅
- [x] Visual mutasi: warna, ukuran, `ParticleEmitter` (`PlantModel.lua`, `MutationVisuals.lua`) ✅
- [x] Cuaca acak server: hujan, badai, salju, meteor (`Weather.lua` + `WeatherSystem.lua`) ✅
- [x] Highlight hover/pegang (`HighlightManager.lua`, batas 31) ✅
- [x] Trade 2 pihak: konfirmasi, ID unik, reset + cooldown 3 dtk + `TradeEnabled` (`TradeSystem.lua` + `SystemsWire.lua`) ✅

### Anti-Gravity
- [x] Review kode Fase 3 → `imports/review/antigravity-review-fase2-3-20261228.md` ✅

### ChatGPT Plus
- [x] Tugas 6: String mutasi & cuaca lengkap

---

## Tugas Per AI — Fase 4

### Claude Code + Anti-Gravity (Ronde 11)
- [x] 1 petak spesial per pemain (`SubmitSpecialPlot` + `sv-petak-spesial` di `Map.Kompetisi`) ✅
- [x] Skor = `floor(log10(...))*1000`, tanpa pengali berbayar (`CompetitionScoring.lua` + `GamePassHandler.getCompetitionBenefits()`) ✅
- [x] Penjurian mingguan UTC, lock deadline−5mnt, finalisasi +10mnt (`WeeklyJudging.lua`) ✅
- [x] `OrderedDataStore` + `MemoryStore` `SortedMap` (`LeaderboardStore.lua` + `PapanRanking`) ✅
- [ ] 3 tingkat: Lokal, Asia, Global
- [ ] Bracket 5 tier (Perunggu–Master)
- [ ] Hadiah partisipasi + bonus 50% teratas
- [ ] Pasang model papan ranking + petak spesial + lencana dari AG ke Studio

### Anti-Gravity
- [x] O: Papan ranking 3D FBX (180 tri ≤ 800) ✅
- [x] P: Petak spesial FBX (192 tri ≤ 250) ✅
- [x] Q: 5 lencana bracket FBX (44–52 tri ≤ 60/pc) ✅
- [ ] Review kode Fase 4

### ChatGPT Plus
- [x] Tugas 7: String kompetisi & ranking

---

## Tugas Per AI — Fase 5–9 (nanti)

### Fase 5 — Polish
- Claude Code: map kebun, suara (Creator Store), efek, UI lengkap ForgeGUI
- AG: review kode
- GPT: proofread semua string

### Fase 6 — Monetisasi
- Claude Code: Game Pass, Developer Product, gifting, Subscription

### Fase 7 — Soft Launch
- Claude Code: chat TextChatService, report/block, analytics, login streak, misi harian, kode
- [x] GPT Tugas 8 — deskripsi game + marketing copy
- User: ikon 512×512 + thumbnail

### Fase 8 — Hutan
- Claude Code: place terpisah, matchmaking, PvP, zona, bibit liar, bos
- AG: model hutan (bisa pakai KayKit Forest CC0 + custom)

### Fase 9 — Event
- Claude Code: event mingguan, bibit musiman

---

## Skills & Tools

### Claude Code
| Skill / Tool | Kapan Dipakai |
|---|---|
| `roblox-game-builder` | Bangun game dari awal, struktur modul |
| `rbx-import-asset` | Import FBX/GLTF ke Studio via Open Cloud |
| `rbx-configs-experimentation` | ConfigService, kill switch, A/B test |
| `rbx-debug` | Breakpoint, debug script runtime |
| `rbx-device-simulator-lua` | Test UI di berbagai device |
| `rbx-docs-search` | Cari dokumentasi Roblox terbaru |
| `rbx-instrument-analytics` | AnalyticsService economy/funnel events |
| `rbx-network-simulator` | Simulasi latency, packet loss |
| `rbx-open-cloud-usage` | Developer Product, Game Pass, settings |
| `rbx-perf-profiling` | MicroProfiler, CPU/GPU bottleneck |
| `roblox-dev` | Architecture, DataStore, security, testing, UI, performance |
| ForgeGUI (MCP) | Bikin UI: HUD, toko, inventori, ranking |
| Blender CLI | Kalau perlu render 3D quick fix |

### Anti-Gravity (Gemini)
| Tool | Kapan Dipakai |
|---|---|
| Blender 5.3.1 CLI | `F:\apk\blender\blender.exe --background --python script.py` — semua model 3D |
| Code review manual | Baca `src/`, tulis temuan di markdown |
| Balance design | Spreadsheet ekonomi game |

### ChatGPT Plus
| Tool | Kapan Dipakai |
|---|---|
| DALL-E | Generate ikon PNG 512×512 latar transparan |
| Copywriting | Strings UI, deskripsi, marketing (tabel markdown) |

### Claude Code Agents (subagent)
| Agent | Model | Tugas |
|---|---|---|
| `arsitek` | Opus | Rancang sistem sebelum dikoding |
| `pemrogram` | Sonnet | Tulis kode Luau, pasang di Studio |
| `pembangun-map` | Sonnet | Bangun map, lahan, toko, hutan |
| `pencari-aset` | Haiku | Cari aset gratis, cek lisensi |
| `pengimpor-aset` | Sonnet | Import aset, hapus script, rapikan |
| `pembuat-ui` | Sonnet | UI ForgeGUI, ikon, efek |
| `penguji` | Sonnet | Playtest, laporkan bug |
| `pemeriksa` | Opus | Review akhir tiap fase |

---

## Compliance Scan (2026-12-27)

Scanner: ANOJ roblox-compliance v2026.11.24 (68 aturan), via Studio MCP.

| Hasil | Detail |
|---|---|
| ✅ Otomatis pass | 14 aturan — tidak ada kode berbahaya, link luar, data pribadi, proxy |
| ⚪ Not applicable | ~40 aturan — fitur belum ada (monetisasi, trade, iklan, AI) |
| ⚠️ Manual | 8 aturan — butuh review manusia (keselamatan, exploit) |
| 🔴 Pending | **RBX-CON-001** Maturity questionnaire belum diisi |
| 🔴 Pending | Rate limit belum ada di `OnServerInvoke` (Remotes:49) |

Aset: 76 ID dicek, tidak ada brand/IP terkenal.
Remote: 2 handler — `OnServerEvent` (rate limited ✅), `OnServerInvoke` (belum ❌).

---

## Aturan
- **3D:** Blender CLI untuk custom, Quaternius CC0 untuk standar. BUKAN generate_mesh.
- **Batas:** ≤1.500 tri/tanaman, ≤10k/bangunan, ≤3.000 part/kebun
- **Kode:** hanya Claude Code edit `src/`. AG + GPT taruh di `imports/`.
- **Prompt:** copy dari [[Delegasi]]
