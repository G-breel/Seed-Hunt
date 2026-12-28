--!strict
-- imports/draft/ready/fase5-integration.lua
-- Panduan integrasi Fase 5 (Polish: Map Layout 36 model, AudioPlayer/AudioEmitter, Effects baru, Rare Announce, Cuaca 30s).

-- ============================================================================
-- 1) Map Layout Final (berbasis imports/draft/MapLayout.luau + koordinat Studio)
-- ============================================================================
-- Gunakan `MapLayout.buildLayout()` sebagai referensi, disesuaikan dengan koordinat Studio existing:
--   - Lahan1..3: z = -40, x = -40 / 0 / +40 (menghadap +Z ke hub)
--   - Lahan4..6: z = +40, x = -40 / 0 / +40 (rotasi 180 deg, menghadap -Z ke hub)
--     Di tiap Lahan: `sv-petak-tanah`, `sv-pagar` (PrimaryPart/Visual), `sv-papan-nama` (dekat Spawn)
--   - Hub tengah:
--     - `Map.Toko`: `sv-kios` di (-20, 0, 0) menghadap +X
--     - `Map.Lapak`: `sv-lapak` di (20, 0, 0) menghadap -X
--   - Area Kompetisi (belakang hub):
--     - `sv-papan-ranking` di (0, 0, 36) menghadap -Z (180 deg)
--     - `sv-podium` di (-14, 0, 34)
--     - `sv-petak-spesial` di (14, 0, 34)
--   - Gerbang Hutan:
--     - `sv-gerbang-hutan` di (0, 0, 56) menghadap -Z
--   - Dekorasi keliling (`Map.Decor`):
--     - `sv-pohon-kebun`, `sv-semak`, `sv-batu`, `sv-bunga` mengelilingi perimeter kebun (cek total BasePart <= 3000)

-- ============================================================================
-- 2) Audio Modern API (AudioPlayer + AudioEmitter + Wire per Zona)
-- ============================================================================
-- Mengikuti Roblox best practices (Audio API menggantikan Sound/SoundGroup):
--   - Katalog di `ReplicatedStorage.Shared.AudioAssets`:
--     BGM: Kebun, Toko, Kompetisi, Hutan, Bos, Menu (masih rbxassetid://0 kecuali verified SFX)
--     SFX verified: Mutation = "rbxassetid://127925310892841", MutationRare = "rbxassetid://4757565956"
--   - Setup client/server per zona (AudioListener pada Camera/HumanoidRootPart):
--[[
local SoundService = game:GetService("SoundService")
local AudioAssets = require(game:GetService("ReplicatedStorage").Shared.AudioAssets)

local function createZoneAudio(zonePart: BasePart, areaName: string): AudioPlayer?
	local set = AudioAssets.getBgm(areaName)
	if not set or set.primary == "rbxassetid://0" then
		return nil -- skip sampai real Asset ID diisi
	end
	local player = Instance.new("AudioPlayer")
	player.Name = "Bgm_" .. areaName
	player.Asset = set.primary
	player.Looping = true
	player.Volume = 0.35
	player.Parent = zonePart

	local emitter = Instance.new("AudioEmitter")
	emitter.Name = "Emitter_" .. areaName
	emitter.Parent = zonePart

	local wire = Instance.new("Wire")
	wire.SourceInstance = player
	wire.TargetInstance = emitter
	wire.Parent = player

	player:Play()
	return player
end
]]
--   - Untuk SFX lokal (Harvest, Coin, Combo, Trade): buat AudioPlayer -> AudioDeviceOutput di client (SoundService).

-- ============================================================================
-- 3) Effects Baru di src/client/Effects.lua
-- ============================================================================
-- Extend existing `Effects.lua` (yang sudah punya `Effects.reveal` dan `Effects.weatherLoop`) dengan 3 helper baru:
--[[
function Effects.harvestPop(position: Vector3, color: Color3): ()
	-- 1. Spawn ring/burst kecil (Part bola scale 0.4 -> 1.8 dalam 0.25s, Transparency 0.2 -> 1)
	-- 2. Mainkan SFX Harvest jika AssetId ~= rbxassetid://0
end

function Effects.coinBurst(position: Vector3, amount: number): ()
	-- Spawn ParticleEmitter sementara (4..12 partikel tergantung amount, warna #FFD23F, Speed 6..12, Lifetime 0.5)
	-- Debris:AddItem(anchorPart, 1.2)
end

function Effects.comboPopup(comboCount: number): ()
	-- Tampilkan Billboard/ScreenToast singkat "COMBO x" .. comboCount dengan Tween UIScale 0.8 -> 1.15 -> 1.0
end
]]

-- ============================================================================
-- 4) Rare Mutation Server-Wide Announcement
-- ============================================================================
-- Di `Garden.lua` saat tanam (atau `Garden.weatherTick`) mendapat `pelangi` atau `emas`:
--   1. Siapkan RemoteEvent `RareMutationAnnounce` (atau pakai `RemoteRegistry` / `State` notice).
--   2. Server fire ke semua client: `{ playerName = player.DisplayName, seedId = seedId, mutId = mutId }`.
--   3. Client memanggil `State.toast("mut_announce", ...)` + `Effects.reveal(...)` dengan `rare = true`.

-- ============================================================================
-- 5) Konfirmasi Cuaca 30 Detik Sebelum Berubah
-- ============================================================================
-- SUDAH ADA di `Config.WeatherWarn = 30` (src/shared/Config.lua:129) dan `Hud.client.lua` banner cuaca.
-- Yang perlu ditambah saat Fase 5 hanya:
--   - Sambungkan bunyi notifikasi ringan + tooltip efek cuaca dari `WeatherSystem.Weathers`
--   - Pastikan `Effects.weatherLoop()` menghormati toggle `EffectsLight` di Settings UI (matikan partikel hujan/meteor berulang saat Efek Ringan aktif).

return {}
