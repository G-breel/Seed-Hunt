--!strict
-- imports/draft/ready/fase8-integration.lua
-- Panduan integrasi Fase 8 (Hutan & Pertempuran: Sub-place Matchmaking, Map Hutan, WildSeeds, Combat, Senjata, PvP, ServerValidation, Audio).

-- ============================================================================
-- 1) Place Terpisah & ForestMatchmaking (ReserveServer + TeleportAsync)
-- ============================================================================
-- 1. Buat sub-place "Hutan" di dalam Universe Seed Hunt (Game Settings -> Places -> Add New Place).
-- 2. Isi `ForestMatchmaking.FOREST_PLACE_ID = <placeIdHutan>`.
-- 3. Alur antrean di Kebun utama:
--    - Client tekan "Masuk Hutan" di Gerbang Hutan -> invoke `JoinForestQueue`.
--    - Server memanggil `ForestMatchmaking.joinQueue(player.UserId, playerLevel)`.
--    - Loop matchmaking tiap 3-5 detik memanggil `ForestMatchmaking.findMatch(minPlayers)` (bracket level +-2, max 12 pemain).
--    - Untuk tiap group: `local code = TeleportService:ReserveServer(FOREST_PLACE_ID)` -> `TeleportService:TeleportAsync(FOREST_PLACE_ID, players, options)` (wrap `pcall`).

-- ============================================================================
-- 2) Layout Map Hutan (Place Hutan)
-- ============================================================================
-- Koordinat acuan untuk menempatkan model `sv-*` di Place Hutan (`ServerStorage.Models`):
--   - Zona Aman / Spawn: (0, 0, 0), radius 35 stud (ditandai `sv-gerbang-hutan` di (0, 0, -28))
--   - Hutan Luar (Mutan Lv 1-2): z = 40..120
--     - `sv-pohon-hutan-1`, `sv-pohon-hutan-2`, `sv-pohon-hutan-3` tersebar dengan jarak minimal 18 stud
--     - `sv-akar`, `sv-batu-lumut`, `sv-semak-duri`, `sv-jamur` di sekitar pohon
--     - Spawn `sv-serigala-mutan` & `sv-ular-mutan`
--   - Hutan Dalam / Sarang Bos (PvP aktif + Loot langka): z = 130..220
--     - Spawn `sv-laba-laba-mutan` & Boss Arena di (0, 0, 185) untuk `sv-bos-beruang`

-- ============================================================================
-- 3) WildSeeds.lua (Spawn Points & Atomic Harvest)
-- ============================================================================
-- - Buat folder `Workspace.WildSeedSpawns` berisi Part penanda (`Zone` attribute: "Pinggir" | "Dalam" | "Bos").
-- - Timer server tiap 10 detik: untuk spot yang kosong & lewat respawn 120-300 dtk, panggil `WildSeeds.spawnWildSeed(zone, spotId)`.
-- - RemoteFunction `HarvestWildSeed(spotId)`:
--   1. Cek jarak `Remotes.near(player, spotPos, 12)`
--   2. Panggil `WildSeeds.harvestWild(spotId, player.UserId, data)` (atomik, cegah double-claim oleh 2 pemain)
--   3. `Remotes.push(player)`.

-- ============================================================================
-- 4) Senjata & CombatSystem.lua
-- ============================================================================
-- 3 Senjata (model `sv-pedang`, `sv-palu`, `sv-tongkat` di `ServerStorage.Models`):
--   - `Pedang`  : damage 18, cooldown 0.45s, range 7 stud (single target)
--   - `Palu`    : damage 32, cooldown 1.10s, range 8 stud, AOE radius 7 stud
--   - `Tongkat` : damage 22, cooldown 0.75s, range 10 stud, slow 55% selama 3s
--
-- Equip Tool:
--   - Clone model `sv-<senjata>` ke dalam `Instance.new("Tool")`, pasang `Handle` (PrimaryPart), `CanCollide = false`, `Anchored = false`.
--   - Client mendeteksi klik/ButtonR2 saat Tool aktif -> invoke `CombatAttack(weaponId, targetIds)` (tanpa percaya damage dari client!).

-- ============================================================================
-- 5) ServerValidation.lua di Semua Handler Gerak & Combat
-- ============================================================================
-- - Di RemoteEvent `ValidateMoveSync(pos)`: panggil `ServerValidation.validateMovement(player.UserId, pos)`.
--   Jika false -> `ServerValidation.flagViolation(player, nil, "speed")` (kick di pelanggaran ke-3).
-- - Di RemoteFunction `CombatAttack`:
--   Untuk setiap target: panggil `ServerValidation.validateAttack(player.UserId, hrp.Position, targetPos, weaponId, weapon.cooldownSeconds)`.
--   Jika lolos -> baru panggil `CombatSystem.attack(player.UserId, weaponId, targets)`.

-- ============================================================================
-- 6) PvPSystem.lua (Zona Aman vs PvP, Bracket +-1, Drop 10% Koin)
-- ============================================================================
-- - Zona Aman: jarak <= 35 stud dari Spawn Hutan (`PvPSystem.isInSafeZone()`).
-- - Di luar Zona Aman: pemain dapat duel / serang pemain lain jika selisih level <= 1 (`PvPSystem.canAttackPlayer()`).
-- - Kekalahan PvP: panggil `PvPSystem.pvpDeath(victimState, killerState)` -> drop 10% koin (tanpa kehilangan bibit/item, sesuai rating 9+), cooldown proteksi 30 detik setelah respawn.

-- ============================================================================
-- 7) Audio Hutan (Ambient <-> Bos Switch)
-- ============================================================================
-- - Saat pemain memasuki radius Boss Arena (<= 45 stud dari `BosBeruang`): cross-fade `AudioPlayer` client dari `AudioAssets.BGM.Hutan` ke `AudioAssets.BGM.Bos`.
-- - Saat keluar radius atau bos dikalahkan: kembalikan ke `AudioAssets.BGM.Hutan`.

return {}
