---
tags: [seed-hunt, delegasi, prompt-ag]
---
# Prompt AG — SEMUA Tugas AG (Fase 0–9)

> Paste "Skill - Codebase Reference.md" dulu di awal sesi, baru paste ini.
> Semua output taruh di `imports/draft/ready/`. CC yang copy ke `src/` dan execute di Studio.

---

## Batch CC: Tugas CC yang Didelegasikan ke AG

> CC cuma review + paste ke `src/` + execute di Studio. AG bikin semua script/code-nya.

### CC-0a: Rate Limit OnServerInvoke
**File:** `imports/draft/ready/rate-limit-patch.lua`

Existing `Remotes.lua` sudah punya rate limit (`allow()` function, 10 calls/sec/remote/player). Tapi ada `OnServerInvoke` yang belum di-rate-limit. Tulis patch instructions:
- Cari semua `OnServerInvoke` di `src/server/` yang belum wrapped oleh `Remotes.handle()`
- Tulis cara wrap mereka pakai pattern yang sama: `Remotes.handle(name, fn)`
- Format: diff instructions per file

### CC-0b: selene + StyLua Config
**File:** `imports/draft/ready/lint-setup.md`

Sudah ada `.stylua.toml` (tabs, width 4). Tulis:
1. `selene.toml` config file untuk Roblox (roblox std library)
2. `.github/workflows/lint.yml` — CI yang run selene + stylua --check
3. List semua warning yang harus di-suppress untuk existing code (kalau ada)

### CC-1a: Insert Model Script
**File:** `imports/draft/ready/insert-models.lua`

Script Luau execute-once untuk Studio. Baca `imports/model/asset-ids.json`, untuk setiap model:
- `InsertService:LoadAsset(assetId)` → parent ke `ServerStorage.Models`
- Skip kalau sudah ada
- Print progress

### CC-1b: Review Checklist 30 Draft Modules
**File:** `imports/draft/ready/review-checklist.md`

Checklist per module: apakah sudah strip AG-T8, direct require, .lua extension, --!strict header, lokasi final benar. AG self-review sebelum CC tinggal approve.

### CC-1f: Kelangkaan Bibit di Config
**File:** `imports/draft/ready/config-rarity-patch.lua`

Existing `Config.lua` sudah punya 7 seeds dengan harga & grow time. `SeedRarity.lua` sudah di `src/shared/`. Tulis diff instructions untuk Config.lua:
- Tambah field `rarity` per seed dari SeedRarity mapping
- Tambah ke toko logic: filter by rarity saat stocking

### CC-1g: LocalizationTable Setup
**File:** `imports/draft/ready/localization-setup.lua`

Script execute-once Studio: buat `LocalizationTable` di `LocalizationService` dari `LocalizationEntries.lua` data. Atau tulis cara wire `Strings.lua` + `LocalizationEntries.lua` together.

### CC-1h: ForgeGUI UI Spec (Semua Screen)
Sudah ada di Batch 3 → Fase 5F: `ui-spec-forgegui.md`. Pastikan cover HUD koin, inventori, toko bibit sebagai prioritas pertama.

### CC-1i + CC-1j: Onboarding Flow
**File:** `imports/draft/ready/Onboarding.lua` (server + client pair)

Script onboarding:
1. Deteksi first-time player (data.tutorialDone == false)
2. Lock kamera, highlight Pak Tani NPC
3. Step: lahan → kamera bebas → panah bibit gratis → tanam → panen → lapak → toko
4. Pakai existing `Hud.client.lua` hint system (sudah ada `hint()` function)
5. Data field: `tutorialDone` boolean di player profile

### CC-1d + CC-1e: Quaternius Models
**File:** `imports/draft/ready/quaternius-plan.md`

SKIP — kita pakai stud-voxel/graffiti models dari AG, bukan Quaternius. Tulis note bahwa ini di-skip.

---

## Batch 0: RESTYLE 7 Model ke Graffiti (PRIORITAS PALING PERTAMA)

Style lama: stud-voxel (kotak-kotak). Style baru: **graffiti** — bold colors, spray-paint texture feel, street art aesthetic, tetap low-poly/stylized supaya ringan di Roblox.

7 model yang sudah dipake di game dan perlu di-remake:

| Model | File Blender Lama | Dipake di |
|---|---|---|
| sv-petak-tanah | `blender-petak-tanah.py` | Lahan1-6 Base + SoilTrim |
| sv-pagar | `blender-pagar.py` | Lahan1-6 Fence (30 posts per lahan) |
| sv-papan-nama | `blender-papan-nama.py` | Lahan1-6 Sign |
| sv-kios | `blender-kios.py` | Map.Toko.Visual |
| sv-lapak | `blender-lapak.py` | Map.Lapak.Visual |
| sv-pohon-kebun | (dari LihFolk skill) | Map.Decor.Tree (~60 pohon) |
| sv-batu | (dari LihFolk skill) | Map.Decor.Rock (~9 batu) |

**Cara kerja:**
1. Buka script Blender lama di `imports/model/blender-*.py` sebagai referensi ukuran & proporsi
2. Bikin script Blender baru: `imports/model/graffiti-*.py` — sama ukuran, beda style
3. Style graffiti: warna cerah kontras tinggi, edge tajam, surface sedikit irregular/organic (bukan grid sempurna), bisa pakai vertex color untuk efek spray. Tetap low-poly (< 500 tri per model, < 200 untuk pagar/batu).
4. Export GLB: `imports/model/out_graffiti-*/model.glb`
5. Blender path: `F:\apk\blender\blender.exe`
6. Run: `F:\apk\blender\blender.exe --background --python imports/model/graffiti-petak-tanah.py`

**Catatan penting:**
- Ukuran (bounding box) HARUS sama persis dengan versi lama — kode game (`Soil.lua`, `Garden.lua`) depend on exact dimensions
- PrimaryPart dan child structure juga harus sama (MeshPart names)
- Warna palette graffiti: pakai 5-6 warna bold — magenta, cyan, lime, orange, violet, kuning
- Model yang belum dipake (senjata, hutan, lencana dll) langsung bikin graffiti style dari awal (bukan remake)

**Output**: 7 script Blender baru + 7 GLB di `imports/model/out_graffiti-*/`. CC yang upload ke Roblox dan replace di Studio.

---

## Batch 1: Fix & Prep 30 Draft Module (PRIORITAS PERTAMA)

### 1A. Fix 11 Issues

| File | Issue | Fix |
|---|---|---|
| CodeRedeemSystem.luau | `globalUses` in-memory, reset saat restart | Tambah DataStore `GetAsync`/`SetAsync` untuk `globalUses` counter, wrap pcall |
| CombatSystem.luau | `os.time()` granularity 1s, cooldown <1s ga enforce | Ganti `os.time()` → `os.clock()` di `lastAttackAt` |
| ServerValidation.luau | Sama, `os.time()` untuk attack cooldown | Ganti `os.time()` → `os.clock()` |
| ReportBlock.luau | `CanSend = not muted` global, mute semua orang | Hapus `updateChatMute()`. Tambah comment: `-- shortcut: mute global bukan per-blocker, upgrade ke client-side filter saat Fase 5` |
| SeedShop.luau | `purchasedInWindow` unbounded | Tambah cleanup: `if data.w ~= currentWindow then table.clear(data) end` di awal `buy()` |
| SeedShop.luau | `buySeedd` typo alias | Hapus line `SeedShop.buySeedd = SeedShop.buy` |
| SafetyNet.luau | `grantFreeSeeed` typo | Rename ke `grantFreeSeed` |
| SafetyNet.luau | `MAX_PER_SESSION` misleading | Rename ke `MAX_PER_SERVER_LIFE` + comment |
| WeeklyJudging.luau | `isLocked` name collision (variable + function) | Rename local variable ke `lockState` |
| ReceiptHandler.luau | No retry saat profile nil | Tambah 3x retry loop: `for i = 1, 3 do profile = resolver(player); if profile then break end; task.wait(1) end` |
| ReceiptHandler.luau | Placeholder product IDs | Tambah comment: `-- TODO: ganti dengan real DevProduct IDs sebelum publish` |

### 1B. Buat Versi Integration-Ready

Untuk setiap file di `imports/draft/*.luau`:
- Strip blok `-- [AG-T8]` sampai `-- [/AG-T8]` (conditional require)
- Ganti dengan direct require pattern (lihat Skill Reference)
- Rename file: `.luau` → `.lua`
- Header: `--!strict` + lokasi final (contoh `-- ServerScriptService.SeedHunt.SeedShop`)
- Simpan di `imports/draft/ready/`

Mapping lokasi:

| `src/shared/` | MutationSystem, CompetitionScoring, ToolShopConfig, AchievementsConfig, RemoteRegistry, AudioAssets, BalanceSheet, EventSystem |
| `src/server/` | WeatherSystem, LoginStreak, DailyQuests, CodeRedeemSystem, SeedShop, ToolShop, SafetyNet, ReceiptHandler, PolicyCheck, DiamondEconomy, TradeSystem, LeaderboardStore, WeeklyJudging, GamePassHandler, GiftingSystem, ChatSetup, ReportBlock, AnalyticsLogger, ForestMatchmaking, WildSeeds, CombatSystem, PvPSystem, ServerValidation |
| `src/client/` | MutationVisuals, HighlightManager |

### 1C. Wiring Snippet

File: `imports/draft/ready/wiring-snippet.lua`

Grouped per fase, CC paste ke `Main.server.lua`:
```lua
-- Fase 2: Ekonomi & Toko
require(script.Parent.SeedShop)
require(script.Parent.ToolShop)
require(script.Parent.SafetyNet)
require(script.Parent.ReceiptHandler)
require(script.Parent.PolicyCheck)
require(script.Parent.DiamondEconomy)
require(script.Parent.AnalyticsLogger)
-- Fase 3: Mutasi & Cuaca
require(script.Parent.TradeSystem)
-- (WeatherSystem extends existing Weather.lua, MutationVisuals + HighlightManager are client)
-- Fase 4: Kompetisi
require(script.Parent.LeaderboardStore)
require(script.Parent.WeeklyJudging)
-- Fase 6: Monetisasi
require(script.Parent.GamePassHandler)
require(script.Parent.GiftingSystem)
-- Fase 7: Soft Launch
require(script.Parent.ChatSetup)
require(script.Parent.ReportBlock)
require(script.Parent.LoginStreak)
require(script.Parent.DailyQuests)
require(script.Parent.CodeRedeemSystem)
-- Fase 8: Hutan
require(script.Parent.ForestMatchmaking)
require(script.Parent.WildSeeds)
require(script.Parent.CombatSystem)
require(script.Parent.PvPSystem)
require(script.Parent.ServerValidation)
-- Fase 9: Event
require(script.Parent.EventSystem)
```

---

## Batch 2: Draft Scripts Fase 1 (Baru)

### CC-1k: Server Penuh Handling
**File:** `imports/draft/ready/ServerFull.lua`

Modifikasi `Main.server.lua` logic (CC yang paste). Saat `Garden.assign(player)` return nil:
- Coba `TeleportService:TeleportAsync(game.PlaceId, {player})` (wrap pcall)
- Kalau gagal: `player:Kick("Server penuh / Server full")`
- Pattern ikuti `Main.server.lua`

### CC-1l: Controls Enhancement
**File:** `imports/draft/ready/Controls.lua` (client script)

Extend kontrol yang sudah ada di `Garden.client.lua`:
1. Gamepad: `ButtonA` = plant (aim ahead), `ButtonX` = harvest nearest. Bind via `ContextActionService`.
2. ProximityPrompt sudah ada di `Shop.client.lua` untuk toko/lapak — cek apakah gamepad `ButtonY` = open shop/sell masuk akal.
3. Jangan duplikasi — `Garden.client.lua` sudah handle `MouseButton1`, touch, `ButtonR2`. Extend, bukan replace.

### CC-1m: StreamingEnabled Script
**File:** `imports/draft/ready/streaming-setup.lua`

Execute-once Luau script untuk Studio:
```lua
workspace.StreamingEnabled = true
workspace.StreamingMinRadius = 128
workspace.StreamingTargetRadius = 256
-- Set Persistent pada Lahan1-6, Toko, Lapak
for i = 1, 6 do
    local lahan = workspace:FindFirstChild("Lahan" .. i)
    if lahan then lahan.ModelStreamingMode = Enum.ModelStreamingMode.Persistent end
end
for _, name in {"Toko", "Lapak"} do
    local model = workspace.Map:FindFirstChild(name)
    if model then model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent end
end
-- Part count
local count = 0
for _, desc in workspace:GetDescendants() do
    if desc:IsA("BasePart") then count += 1 end
end
print("Total parts:", count, if count > 3000 then "⚠️ BUDGET EXCEEDED" else "✅ OK")
```

### CC-1c: Ikon Mapping
**File:** `imports/draft/ready/icon-mapping.json`

Scan `imports/ikon/` semua `.png`, bikin JSON:
```json
{
  "icons": [
    {"file": "nama-file.png", "usage": "deskripsi penggunaan", "uploadAs": "Image", "displayName": "nama-tampil"}
  ]
}
```

### CC-1n: Ikon Mutasi Colorblind Check
**File:** `imports/draft/ready/colorblind-check.md`

Buka 10 ikon mutasi di `imports/ikon/`, analisis warna dominan per ikon. Cek deuteranopia + protanopia. Kalau ada yang mirip → suggest shape/pattern overlay.

---

## Batch 3: Integrasi Fase 2–9 (Berat)

Ini semua script yang CC nanti tinggal copy ke `src/`. AG bikin semua, CC hanya review dan paste.

### Fase 2: Modifikasi Existing Code

**File:** `imports/draft/ready/fase2-integration.lua`

Bikin satu file yang menjelaskan semua perubahan pada existing code:

1. **Shop.lua modifications**: `SeedShop.lua` dan `ToolShop.lua` extend existing Shop. Tulis cara wire mereka — apakah replace atau extend `Remotes.handle("Buy")`.
2. **SafetyNet integration**: Existing anti-macet di `Remotes.push()` (line 101-105) perlu dikoordinasikan dengan `SafetyNet.lua`. Tulis cara.
3. **Data schema additions**: Field baru yang perlu ditambah di `Data.lua` template: `items`, `pending`, `purchases` (sudah ada tapi kosong). Plus field baru dari ToolShop, DiamondEconomy, dll.
4. **Config additions**: Angka baru yang perlu ditambah di `Config.lua` untuk ToolShop, DiamondEconomy.

Format: Per-file diff instructions, jadi CC tinggal apply:
```
-- File: src/server/Data.lua
-- Di template(), tambah setelah lastLogin:
    toolUses = {},
    diamondLog = {},
```

### Fase 3: Mutasi & Cuaca Integration

**File:** `imports/draft/ready/fase3-integration.lua`

1. **Weather.lua → WeatherSystem**: Existing Weather.lua sudah handle weather loop + `Garden.weatherTick()`. WeatherSystem.luau extend ini. Tulis cara: replace atau wrap?
2. **MutationVisuals + HighlightManager**: Ini client scripts. Tulis cara coordinate dengan existing `Effects.lua` dan `Garden.client.lua` (yang sudah punya mutasi visual: rainbow parts, ParticleEmitter).
3. **Multi-mutasi**: Already in Config.lua (`AddMut` supports multiple). Apa yang perlu ditambah?
4. **TradeSystem**: Remotes baru. Tulis list RemoteFunction/RemoteEvent yang perlu dibuat.

### Fase 4: Kompetisi Integration

**File:** `imports/draft/ready/fase4-integration.lua`

1. **Petak spesial**: 1 per pemain. Tulis cara: extend Garden.assign() atau module terpisah?
2. **Leaderboard → papan ranking 3D**: Tulis cara update `sv-papan-ranking` model dengan data dari `LeaderboardStore`.
3. **WeeklyJudging flow**: Lock → finalisasi → hadiah. Tulis interaksi dengan existing Data.lua.
4. **Bracket 5 tier**: Angka threshold per tier.
5. **SurfaceGui** untuk papan ranking: spec ukuran, font, layout.

### Fase 5: Polish Integration

**File:** `imports/draft/ready/fase5-integration.lua`

1. **Map layout final**: Tulis posisi CFrame semua object di map (6 lahan, toko, lapak, gerbang, dekorasi). Pakai `MapLayout.luau` yang sudah ada tapi update coordinate.
2. **Audio**: List audio ID per area dari `AudioAssets.luau`. Tulis setup script: AudioPlayer + AudioEmitter per zona.
3. **Effects baru**: Panen pop, koin muncrat, combo. Extend existing `Effects.lua`. Tulis fungsi baru.
4. **Mutasi langka announce**: Server-wide announcement saat seseorang dapat pelangi/emas. Tulis handler.
5. **Cuaca 30 dtk sebelum**: Sudah ada di `Config.WeatherWarn = 30` + `Hud.client.lua` banner. Confirm whether more is needed.

### Fase 5F: UI Spec Lengkap untuk ForgeGUI

**File:** `imports/draft/ready/ui-spec-forgegui.md`

**PENTING**: Baca `imports/chatgpt-ui-spec-20261227.md` dan kode existing `src/client/Hud.client.lua` + `Shop.client.lua` dulu. Existing UI sudah cukup lengkap (HUD, toko bibit, tas, hotbar, cuaca, toast). Yang **belum ada**:

1. **Toko Alat screen** — trigger ProximityPrompt di kios alat (kalau ada). Grid: Sprinkler, Pupuk, Potion, Kaleng Siram. Per item: nama, harga koin/diamond, efek, durasi, tombol beli. Layout mirip toko bibit.
2. **Trade UI** — 2 panel side by side (kamu vs partner). Masing-masing: list item offered, tombol tambah, tombol konfirmasi. Status bar: "Menunggu..." / "Dikonfirmasi". Tombol batal.
3. **Leaderboard/Ranking UI** — tab: Lokal / Asia / Global. List: rank, nama, skor. Highlight pemain sendiri. Timer sampai reset mingguan.
4. **Achievement popup** — Toast besar saat unlock: ikon lencana + nama + deskripsi. Fade in/out.
5. **Login streak popup** — Day 1-7 grid, hari ini highlighted. Reward per hari. Tombol klaim.
6. **Daily quest panel** — List 3 quest hari ini: deskripsi, progress bar, reward. Timer reset.
7. **GamePass/DevProduct UI** — Tombol di HUD → panel. List pass + harga Robux. Tombol beli (trigger MarketplaceService).
8. **Gift/send UI** — Pilih teman online, pilih item, konfirmasi. Inbox hadiah masuk.
9. **Redeem code UI** — TextBox + tombol Redeem. Pesan sukses/gagal.
10. **Report/block UI** — Klik nama pemain → Report / Block. Konfirmasi.
11. **Hutan UI** (Fase 8) — HP bar, enemy HP, senjata equipped, loot popup.
12. **PvP UI** (Fase 8) — Challenge popup, duel countdown, hasil.
13. **Event banner** (Fase 9) — Banner atas: nama event, timer, reward spesial.

Untuk setiap screen: layout hierarchy (Frame → children), ukuran (Scale/Offset), AnchorPoint, Position, warna hex, font + size, padding.

Pakai warna existing: CREAM `#FFF4DC`, ORANGE `#FF9A3C`, BROWN `#6B4423`, GOLD `#FFD23F`, GREEN `#4CAF50`.

### Fase 6: Monetisasi Integration

**File:** `imports/draft/ready/fase6-integration.lua`

1. **GamePassHandler**: Wire ke `MarketplaceService.PromptGamePassPurchaseFinished`. List semua GamePass ID (placeholder → TODO).
2. **ReceiptHandler**: Wire ke `MarketplaceService.ProcessReceipt`. Explain idempotent pattern.
3. **Petak spesial bypass**: Tulis logic: kalau pemain punya GamePass VIP → petak spesial ignore pengali negatif.
4. **UserOwnsGamePassAsync cache**: Pattern: check cache → pcall API → cache result 5 min.
5. **GiftingSystem**: Wire. Explain pending gift pattern + Data.pending field.

### Fase 7: Soft Launch Integration

**File:** `imports/draft/ready/fase7-integration.lua`

1. **ChatSetup**: Wire TextChatService. Explain channel setup.
2. **ReportBlock**: Wire ke existing chat. Report → AnalyticsLogger.
3. **LoginStreak**: Wire di `onJoin` di Main.server.lua. Check date, increment streak, give reward.
4. **DailyQuests**: Wire. Explain quest template, progress tracking, reward.
5. **CodeRedeemSystem**: Wire. UI → RemoteFunction → check code → give reward.
6. **Publish checklist**: List semua hal yang harus dicek sebelum publish (ikon game, deskripsi, maturity, settings).

### Fase 8: Hutan Integration

**File:** `imports/draft/ready/fase8-integration.lua`

1. **Place terpisah**: Explain `TeleportService:ReserveServer()` + `TeleportAsync` pattern.
2. **ForestMatchmaking**: Wire MemoryStore queue. Explain flow: request → wait → teleport.
3. **Map hutan**: Layout CFrame untuk 3 pohon hutan, batu, semak, gerbang, spawn mutan.
4. **WildSeeds**: Spawn points, respawn timer, collection logic.
5. **CombatSystem**: Wire. Explain hitbox, damage, HP, death/respawn.
6. **Senjata**: Equip dari inventory → Tool instance. 3 senjata: pedang (melee), palu (AOE slow), tongkat (ranged).
7. **PvP**: Zone detection, challenge prompt, duel arena teleport.
8. **ServerValidation**: Wire di semua combat handlers.
9. **Audio hutan**: Ambient + combat music switch.

### Fase 9: Event Integration

**File:** `imports/draft/ready/fase9-integration.lua`

1. **EventSystem**: Wire. Explain schedule (ConfigService toggle), bibit musiman spawn.
2. **3 event**: Ramadan (bulan puasa bibit), Halloween (labu spesial), Natal (hadiah salju).
3. **Reward per event**: Exclusive seed + badge + currency bonus.

---

## Batch 4: Code Review (Setelah CC Integrate Per Fase)

| ID | Tugas | Kapan |
|---|---|---|
| AG-R1 | Review kode Fase 1 | Setelah CC selesai Fase 1 |
| AG-N | Review balance Fase 2 (ekonomi bocor?) | Setelah CC selesai Fase 2 |
| AG-R2 | Review kode Fase 2 | Setelah CC selesai Fase 2 |
| AG-R3 | Review kode Fase 3 | Setelah CC selesai Fase 3 |
| AG-R4 | Review kode Fase 4 | Setelah CC selesai Fase 4 |
| AG-R5 | Review kode Fase 5 | Setelah CC selesai Fase 5 |
| AG-R8 | Review kode Fase 8 | Setelah CC selesai Fase 8 |

Saat review: baca semua file di `src/`, tulis temuan + fix di `imports/review/faseN-review.md`. CC yang apply fix.

---

## Urutan Kerja

1. **Sekarang**: Batch 1 (fix + prep 30 module) + Batch 2 (draft scripts Fase 1)
2. **Setelah Batch 1 selesai**: Batch 3 Fase 2-3 integration
3. **Setelah CC integrate Fase 1**: AG-R1 review
4. **Lanjut per fase**: Integration instructions → CC integrate → AG review → next fase
5. **Review**: Batch 4 (setelah tiap fase CC integrate)

**Report progress**: Setelah selesai tiap batch, bilang ke user untuk di-forward ke CC.
