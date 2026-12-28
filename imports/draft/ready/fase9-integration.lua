--!strict
-- imports/draft/ready/fase9-integration.lua
-- Panduan integrasi Fase 9 (Event Mingguan & Musiman: EventSystem, 3 Event Utama, ConfigService Toggle).

-- ============================================================================
-- 1) EventSystem.lua + LiveConfig (ConfigService Toggle)
-- ============================================================================
-- `EventSystem.getCurrentEvent(now)` memprioritaskan `SeasonalEvents` yang aktif (berdasarkan UTC timestamp),
-- lalu fallback ke rotasi mingguan otomatis `WeeklyRotation` (`PekanDiskon20` <-> `PekanMutasi2x`).
--
-- Sambungkan dengan `src/server/LiveConfig.lua`:
--   - Tambahkan kill switch flag `EventsEnabled` (default true) di `LiveConfig.lua`.
--   - Server cek saat startup dan tiap pergantian jam/menit:
--[[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EventSystem = require(ReplicatedStorage.Shared.EventSystem)
local RemoteRegistry = require(ReplicatedStorage.Shared.RemoteRegistry)
local LiveConfig = require(script.Parent.LiveConfig)

local function getActiveEventSafe()
	if not LiveConfig.flag("EventsEnabled") then
		return nil
	end
	return EventSystem.getCurrentEvent(os.time())
end
]]
--   - Saat event aktif berubah, fire `EventStateChanged` (RemoteEvent di `RemoteRegistry`) ke semua client
--     untuk menampilkan `EventBanner` (lihat `ui-spec-forgegui.md` §13).

-- ============================================================================
-- 2) Integrasi Bonus Event ke Gameplay
-- ============================================================================
-- - Diskon Toko (`bonuses.shopDiscountPercent`):
--   Di `Shop.lua` / `SeedShop.lua`, hitung harga akhir = `math.max(1, math.floor(price * (1 - discount / 100)))`.
-- - Pengali Peluang Mutasi (`bonuses.mutationMultiplier`):
--   Di `Garden.lua` (`ChanceEmas`, `ChancePelangi`, `weatherTick`), kalikan peluang dasar dengan `bonuses.mutationMultiplier`.
-- - Bibit Terbatas (`bonuses.limitedSeedId` & `specialSeeds`):
--   Tambahkan definisi bibit event ke `Config.Seeds` sebelum aktivasi agar `Soil`/`PlantModel`/`Shop` mengenalinya.

-- ============================================================================
-- 3) Jadwal 3 Event Musiman + Reward
-- ============================================================================
-- 1. Ramadan (`eventName = "Ramadan"`):
--    - Bonus: diskon toko 10%, peluang mutasi 2x
--    - Bibit eksklusif: `KurmaEmas`
--    - Badge & bonus: Lencana event + bonus diamond misi harian saat periode aktif
-- 2. Halloween (`eventName = "Halloween"`, 25 Okt – 3 Nov UTC):
--    - Bonus: diskon toko 15%, peluang mutasi 2x
--    - Bibit eksklusif: `LabuHantu`
--    - Badge & bonus: Lencana event + dekorasi labu/lampu ungu opsional di Map.Decor
-- 3. Natal (`eventName = "Natal"`, 20 Des – 1 Jan UTC):
--    - Bonus: diskon toko 20%, peluang mutasi 2x
--    - Bibit eksklusif: `BibitSalju`
--    - Badge & bonus: Lencana event + hadiah salju / login bonus akhir tahun

return {}
