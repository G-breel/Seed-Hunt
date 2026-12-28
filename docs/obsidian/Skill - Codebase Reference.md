---
tags: [seed-hunt, skill, reference]
---
	# Skill: Codebase Reference untuk AG & GPT

> Paste ini di awal sesi AG/GPT biar mereka paham codebase tanpa bolak-balik.

---

## Repo & Toolchain

- **Repo:** `C:\Users\breel\Documents\roblox`
- **Rojo project:** `default.project.json` — maps `src/shared` → `ReplicatedStorage.Shared`, `src/server` → `ServerScriptService.SeedHunt`, `src/client` → `StarterPlayer.StarterPlayerScripts.SeedHunt`
- **Indentasi:** Tabs (bukan spasi). `.stylua.toml`: `indent_type = "Tabs"`, `indent_width = 4`, `column_width = 120`, `quote_style = "AutoPreferDouble"`
- **Linter:** `selene.toml`: `std = "roblox"`
- **Extension:** File di `src/` pakai `.lua` (bukan `.luau`). Draft AG di `imports/draft/` pakai `.luau`.
- **Strict mode:** Semua file mulai dengan `--!strict`
- **Blender:** `F:\apk\blender\blender.exe` (headless: `--background --python script.py`)
- **LihFolk Stud-Voxel Skill:** `C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel\`

## Aturan Kerja

- **Hanya Claude Code yang edit file di `src/`**
- **AG dan GPT taruh hasil di `imports/`**
- **Agent yang mengubah Studio jalan satu per satu**
- **Tidak ada yang mengedit saat playtest**
- **Open Cloud keys tidak masuk git** (di `.env`)

## Struktur File src/

### Shared (`src/shared/` → `ReplicatedStorage.Shared`)

| File | Fungsi | Export utama |
|---|---|---|
| `Config.lua` | Semua angka game: 7 bibit, harga, grow time, mutasi, cuaca, stok, cap | `Config` table + functions |
| `Soil.lua` | Geometri tanah (Base-local coords), `rects()`, `check()`, `round()`, `world()` | `Soil` |
| `Strings.lua` | Teks UI bilingual (ID/EN), `Strings.t(key, ...)` pakai `string.format` | `Strings` |
| `ProfileStore.lua` | Library ProfileStore (session locking) | `ProfileStore` |
| `SeedRarity.lua` | Data kelangkaan 7 bibit, `rollRarity()`, 4 tier (Biasa/Langka/Epik/Legenda) | `SeedRarity` |
| `LocalizationEntries.lua` | 170+ entry lokalisasi ID/EN, `applyToTable()` | `LocalizationEntries` |

### Server (`src/server/` → `ServerScriptService.SeedHunt`)

| File | Fungsi | Export utama |
|---|---|---|
| `Main.server.lua` | Entry point: `onJoin`/`onLeave`, require Data/Remotes/Garden/Shop/Weather/Admin | — |
| `Data.lua` | ProfileStore wrapper: `load(player)`, `get(player)`, `release(player)`, migration v1→v3 | `Data` |
| `Remotes.lua` | Remote hub: `handle(name, fn)`, rate limiting (`allow()`), `near()`, `push()`, `snapshot()`, `isInt()`, `step()` | `Remotes` |
| `Garden.lua` | Lahan/plot: `assign()`, `bind()`, `unbind()`, `weatherTick()`, handle Plant/Harvest/Upgrade | `Garden` |
| `Shop.lua` | Toko/lapak: handle Buy/Sell/GetState | `Shop` (side-effect: register remotes) |
| `Weather.lua` | Loop cuaca: `Config.WeatherAt(os.time())`, fire `Garden.weatherTick()` | — |
| `Admin.lua` | Admin commands | `Admin` |
| `LiveConfig.lua` | ConfigService feature flags | `LiveConfig` |

### Client (`src/client/` → `StarterPlayerScripts.SeedHunt`)

| File | Fungsi | Export utama |
|---|---|---|
| `State.lua` | Client state: `get()`, `selected()`, `setSelected()`, `toast()`, `lahan()`, `changed` BindableEvent | `State` |
| `Hud.client.lua` | HUD: koin, panen counter, hotbar bibit, tas panel, weather banner, upgrade button, toast | — |
| `Garden.client.lua` | Input tanam, ghost preview, gambar tanaman semua lahan, ProximityPrompt panen, mutasi effect | — |
| `Shop.client.lua` | Toko bibit UI + jual panen. ProximityPrompt trigger, auto-close saat menjauh | — |
| `PlantModel.lua` | Build 3D plant model per stage (1-4) | `PlantModel` |
| `Effects.lua` | Visual effects: reveal, weatherLoop | `Effects` |
| `Onboarding.client.lua` | Tutorial step-by-step | — |

## Pattern Kode (Wajib Diikuti)

### Require Pattern
```lua
-- Shared module dari shared:
local Config = require(script.Parent.Config)

-- Shared module dari server:
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)

-- Server module dari server:
local Data = require(script.Parent.Data)

-- Client require:
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
```

### Remote Handler Pattern (server)
```lua
-- fn(player, data, ...) tidak boleh yield.
Remotes.handle("NamaRemote", function(player, data, arg1: any, arg2: any)
    -- validasi input
    if typeof(arg1) ~= "string" then return false, "bad" end
    -- logika bisnis
    -- ...
    Remotes.push(player) -- kirim snapshot baru ke client
    return true
end)
```

### UI Pattern (client)
```lua
local function make(class: string, props: { [string]: any }, parent: Instance?): any
    local inst = Instance.new(class) :: any
    for k, v in props do inst[k] = v end
    inst.Parent = parent
    return inst
end

-- Warna standar:
local CREAM = Color3.fromHex("FFF4DC")
local ORANGE = Color3.fromHex("FF9A3C")
local BROWN = Color3.fromHex("6B4423")
local GOLD = Color3.fromHex("FFD23F")
```

### Self-Check Pattern
```lua
-- Di akhir module, tambah assert untuk verifikasi:
do
    assert(condition, "pesan error")
end
```

### String Pattern
```lua
-- Pakai Strings.t(key, ...) untuk semua teks UI:
Strings.t("shop_price", seed.price) -- "15 koin"
Strings.t("hud_plants", snap.planted, snap.cap) -- "Tanaman 3/6"
```

## Data Schema (ProfileStore)

```lua
{
    version = 3,
    coins = number,          -- koin pemain
    diamonds = number,       -- diamond (premium)
    seeds = { [string]: number },  -- bibit dimiliki: { Wortel = 3 }
    harvest = { [string]: number }, -- panen: key = "Wortel|basah+emas|R"
    plants = { [string]: entry },  -- tanaman aktif: { x, z, s, t, w, m? }
    nextPlant = number,
    capLevel = number,       -- 0..18, cap = 6 + 4*level
    bought = { w = window, [seedId] = count },
    harvests = number,
    firstMut = boolean,
    lastSeen = number,       -- os.time() saat terakhir save
    tutorial = number,       -- 0..4
    items = {},              -- alat (sprinkler, pupuk, dll) — belum dipakai
    pending = {},            -- hadiah tertunda — belum dipakai
    purchases = {},          -- DevProduct receipts — belum dipakai
    loginStreak = number,
    lastLogin = string,      -- "YYYY-MM-DD"
}
```

## Workspace Structure

```
workspace
├── Lahan1..Lahan6 (Model)
│   ├── Base (Part)
│   ├── Soil (Folder of Parts)
│   ├── Spawn (Part)
│   ├── Sign → SignGui → Label
│   └── Plants (Folder, runtime)
├── Map
│   ├── Toko → Counter (dengan ShopPrompt: ProximityPrompt)
│   └── Lapak → Counter (dengan SellPrompt: ProximityPrompt)
└── ServerStorage
    └── Models (36 stud-voxel models)
```

## Config Values Penting

| Key | Value | Note |
|---|---|---|
| `LahanCount` | 6 | Max 6 player per server |
| `RestockSeconds` | 300 | 5 menit per restock |
| `RateLimit` | 10 | Per detik per remote per player |
| `MaxBuy` | 10 | Per seed per restock window |
| `MaxStacks` | 500 | Max unique harvest keys |
| `UseDistance` | 45 | Jarak tanam/panen |
| `CounterDistance` | 20 | Jarak auto-close shop |
| `StartCoins` | 50 | Koin awal |
| `StartCap` | 6 | Tanaman max awal |
| `CapStep` | 4 | Per upgrade |
| `MaxCapLevel` | 18 | Cap max = 78 |

## 7 Bibit

| Bibit | Rarity | Harga | Grow(s) | Jual | Chance |
|---|---|---|---|---|---|
| Wortel | Biasa | 15 | 30 | 22 | 100% |
| Tomat | Biasa | 40 | 60 | 70 | 100% |
| Jagung | Biasa | 90 | 120 | 170 | 100% |
| Stroberi | Langka | 400 | 300 | 1100 | 50% |
| Labu | Langka | 900 | 600 | 2600 | 50% |
| Semangka | Epik | 2500 | 1800 | 11000 | 25% |
| Cabai | Legenda | 20000 | 7200 | 180000 | 5% |

## 6 Mutasi

| ID | Mult | Group | Trigger |
|---|---|---|---|
| basah | ×2 | cuaca | Hujan |
| beku | ×3 | cuaca | Salju (replace basah) |
| listrik | ×4 | cuaca | Badai |
| bintang | ×6 | cuaca | Meteor |
| emas | ×20 | warna | 1/500 saat tanam |
| pelangi | ×50 | warna | 1/5000 saat tanam (replace emas) |

Cuaca aditif, warna eksklusif. Max combo: pelangi + beku + listrik + bintang + Raksasa = ×1650

## AG-T8 Wiring Block (Yang Harus Di-strip)

Semua draft AG punya blok seperti ini yang harus dihapus:
```lua
-- [AG-T8]
local SharedFolder = game:GetService("ReplicatedStorage"):FindFirstChild("Shared")
local Config = if SharedFolder and SharedFolder:FindFirstChild("Config")
    then require(SharedFolder.Config)
    else nil
-- [/AG-T8]
```

Ganti dengan direct require sesuai pattern di atas.

## 36 Model Stud-Voxel (di ServerStorage.Models)

Semua sudah uploaded + approved. Asset IDs di `imports/model/asset-ids.json`.

| Kategori | Models |
|---|---|
| Kebun | sv-petak-tanah, sv-petak-spesial, sv-pohon-kebun |
| Toko | sv-kios, sv-lapak |
| Hutan | sv-pohon-hutan-1/2/3, sv-gerbang-hutan, sv-semak, sv-semak-duri, sv-batu, sv-batu-lumut, sv-akar, sv-bunga, sv-jamur |
| Mutan | sv-laba-laba-mutan, sv-serigala-mutan, sv-ular-mutan, sv-bos-beruang |
| Senjata | sv-pedang, sv-palu, sv-tongkat |
| Alat | sv-kaleng-siram, sv-pupuk, sv-potion, sv-sprinkler |
| Dekorasi | sv-papan-nama, sv-papan-ranking, sv-podium, sv-pagar |
| Lencana | sv-lencana-perunggu, sv-lencana-perak, sv-lencana-emas, sv-lencana-berlian, sv-lencana-master |

## 11 Known Issues di Draft (Harus Fix)

1. **CodeRedeemSystem** — `globalUses` in-memory → pakai DataStore
2. **CombatSystem** — `os.time()` → `os.clock()` untuk cooldown <1s
3. **ServerValidation** — sama, `os.time()` → `os.clock()`
4. **ReportBlock** — global mute → comment shortcut
5. **SeedShop** — `purchasedInWindow` unbounded → cleanup per window
6. **SeedShop** — `buySeedd` typo → hapus
7. **SafetyNet** — `grantFreeSeeed` typo → `grantFreeSeed`
8. **SafetyNet** — `MAX_PER_SESSION` → `MAX_PER_SERVER_LIFE`
9. **WeeklyJudging** — `isLocked` name collision → `lockState`
10. **ReceiptHandler** — no retry saat profile nil → 3x retry
11. **ReceiptHandler** — placeholder product IDs → TODO comment

## Placeholder IDs (Belum Ada)

- DevProduct IDs di ReceiptHandler
- GamePass IDs di GamePassHandler
- Place ID hutan di ForestMatchmaking
- Audio asset IDs di AudioAssets (semua masih `rbxassetid://0`)
