# CC-1b: Review Checklist 33 Draft Modules (`imports/draft/ready/`)

Self-review sebelum CC menyalin ke `src/`.
Seluruh 33 modul sudah diverifikasi otomatis oleh AG untuk: `--!strict`, ekstensi `.lua`, strip blok `[AG-T8]`, direct `require`, header lokasi final, dan bebas `require(...ServerScriptService...)` pada `shared/`.

*(Catatan: `SeedRarity.lua` dan `LocalizationEntries.lua` sudah ada di `src/shared/` — di-skip; `MapLayout.luau` dipakai sebagai referensi koordinat Fase 5.)*

## `src/shared/` (`ReplicatedStorage.Shared`, 8 Modul)

| File | `--!strict` & Header | Strip `[AG-T8]` | Direct Require | Self-Check `assert` | Catatan |
|---|---|---|---|---|---|
| `shared/AchievementsConfig.lua` | ✅ `ReplicatedStorage.Shared.AchievementsConfig` | ✅ | `ProfileStore`, `RemoteRegistry` (`script.Parent`) | ✅ | `Data` (server) dihapus dari shared require |
| `shared/AudioAssets.lua` | ✅ `ReplicatedStorage.Shared.AudioAssets` | ✅ | `Config` (`script.Parent`) | ✅ | BGM masih `rbxassetid://0`; SFX `Mutation`/`MutationRare` terisi |
| `shared/BalanceSheet.lua` | ✅ `ReplicatedStorage.Shared.BalanceSheet` | ✅ | `Config`, `SeedRarity`, `ToolShopConfig` (`script.Parent`) | ✅ | Read-only ekonomi reference |
| `shared/CompetitionScoring.lua` | ✅ `ReplicatedStorage.Shared.CompetitionScoring` | ✅ | — | ✅ | `LeaderboardStore` (server) dihapus dari shared require |
| `shared/EventSystem.lua` | ✅ `ReplicatedStorage.Shared.EventSystem` | ✅ | `MutationSystem`, `RemoteRegistry` (`script.Parent`) | ✅ | `SeedShop` (server) dihapus dari shared require |
| `shared/MutationSystem.lua` | ✅ `ReplicatedStorage.Shared.MutationSystem` | ✅ | `Config` (`script.Parent`) | ✅ | 10 mutasi, max 3 stack |
| `shared/RemoteRegistry.lua` | ✅ `ReplicatedStorage.Shared.RemoteRegistry` | ✅ | — | ✅ | 29 remotes di folder `SeedHuntRemotes` |
| `shared/ToolShopConfig.lua` | ✅ `ReplicatedStorage.Shared.ToolShopConfig` | ✅ | `Config` (`script.Parent`) | ✅ | 8 alat selaras GPT-BT §5 |

## `src/server/` (`ServerScriptService.SeedHunt`, 23 Modul)

| File | `--!strict` & Header | Strip `[AG-T8]` | Direct Require | Fix Ronde 7 | Catatan |
|---|---|---|---|---|---|
| `server/AnalyticsLogger.lua` | ✅ | ✅ | `RemoteRegistry` | — | Siap panggil `bindErrorListener()` |
| `server/ChatSetup.lua` | ✅ | ✅ | `RemoteRegistry` | — | Siap panggil `setupChat()` |
| `server/CodeRedeemSystem.lua` | ✅ | ✅ | `Data`, `ProfileStore`, `RemoteRegistry` | ✅ `DataStore` `globalUses` | `pcall` `GetAsync`/`SetAsync` |
| `server/CombatSystem.lua` | ✅ | ✅ | `ServerValidation`, `RemoteRegistry` | ✅ `os.clock()` | Cooldown <1s + guard hit pertama |
| `server/DailyQuests.lua` | ✅ | ✅ | `Data`, `ProfileStore`, `RemoteRegistry` | — | Pool 8 misi, 3 acak/hari UTC |
| `server/DiamondEconomy.lua` | ✅ | ✅ | `Data`, `ProfileStore`, `AnalyticsLogger`, `RemoteRegistry` | — | Sources + sinks |
| `server/ForestMatchmaking.lua` | ✅ | ✅ | `RemoteRegistry` | — | `FOREST_PLACE_ID = 0` (placeholder) |
| `server/GamePassHandler.lua` | ✅ | ✅ | `AnalyticsLogger` | — | `PassIds` & `DevProductIds` = `0` (placeholder) |
| `server/GiftingSystem.lua` | ✅ | ✅ | `Data`, `ProfileStore`, `ReceiptHandler`, `RemoteRegistry` | — | Pending gift queue |
| `server/LeaderboardStore.lua` | ✅ | ✅ | `Data`, `RemoteRegistry` | — | OrderedDataStore + MemoryStore |
| `server/LoginStreak.lua` | ✅ | ✅ | `Data`, `ProfileStore`, `RemoteRegistry` | — | 7 hari, 545 koin + 25 berlian |
| `server/PolicyCheck.lua` | ✅ | ✅ | `RemoteRegistry` | — | `ArePaidRandomItemsRestricted` |
| `server/PvPSystem.lua` | ✅ | ✅ | `Data`, `AnalyticsLogger`, `RemoteRegistry` | — | Safe zone, bracket ±1, 10% koin |
| `server/ReceiptHandler.lua` | ✅ | ✅ | `Data`, `ProfileStore`, `AnalyticsLogger` | ✅ 3× retry + `TODO` IDs | Placeholder `100001..100004` |
| `server/ReportBlock.lua` | ✅ | ✅ | `AnalyticsLogger`, `Data`, `RemoteRegistry` | ✅ Hapus `updateChatMute()` | Comment `-- shortcut:` Fase 5 |
| `server/SafetyNet.lua` | ✅ | ✅ | `Data`, `SeedRarity`, `RemoteRegistry` | ✅ `MAX_PER_SERVER_LIFE`, hapus `grantFreeSeeed` | Cooldown 10 mnt |
| `server/SeedShop.lua` | ✅ | ✅ | `SeedRarity`, `Data`, `AnalyticsLogger`, `RemoteRegistry` | ✅ Cleanup window, hapus `buySeedd` | Rotasi 5 mnt deterministik |
| `server/ServerValidation.lua` | ✅ | ✅ | `AnalyticsLogger`, `RemoteRegistry` | ✅ `os.clock()` | Kick di 3 pelanggaran |
| `server/ToolShop.lua` | ✅ | ✅ | `ToolShopConfig`, `Data`, `AnalyticsLogger`, `RemoteRegistry` | — | Beli alat koin |
| `server/TradeSystem.lua` | ✅ | ✅ | `Data`, `AnalyticsLogger`, `RemoteRegistry` | — | 2 pihak, 60s timeout, 3s cooldown |
| `server/WeatherSystem.lua` | ✅ | ✅ | `RemoteRegistry` | — | Wrap/extend `Weather.lua` |
| `server/WeeklyJudging.lua` | ✅ | ✅ | `CompetitionScoring`, `Data`, `RemoteRegistry` | ✅ `lockState` | Hindari shadow `WeeklyJudging.isLocked` |
| `server/WildSeeds.lua` | ✅ | ✅ | `Data`, `SeedRarity`, `RemoteRegistry` | — | Respawn 120–300 dtk |

## `src/client/` (`StarterPlayerScripts.SeedHunt`, 2 Modul)

| File | `--!strict` & Header | Strip `[AG-T8]` | Direct Require | Self-Check `assert` | Catatan |
|---|---|---|---|---|---|
| `client/HighlightManager.lua` | ✅ `StarterPlayerScripts.SeedHunt.HighlightManager` | ✅ | `Config` (`ReplicatedStorage.Shared.Config`) | ✅ | Pool maks 31 Highlight |
| `client/MutationVisuals.lua` | ✅ `StarterPlayerScripts.SeedHunt.MutationVisuals` | ✅ | `Config` (`ReplicatedStorage.Shared.Config`) | ✅ | Koordinasi dengan `PlantModel.decorate` |
