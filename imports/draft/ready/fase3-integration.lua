--!strict
-- imports/draft/ready/fase3-integration.lua
-- Panduan integrasi Fase 3 (Mutasi, Cuaca, Highlight, TradeSystem).

-- ============================================================================
-- 1) src/server/Weather.lua + WeatherSystem.lua
-- ============================================================================
-- REKOMENDASI: WRAP/EXTEND existing Weather.lua (jangan langsung hapus Weather.lua),
-- karena Config.WeatherAt() + Garden.weatherTick() + Attribute "weather" sudah dipakai Hud.client.lua & Effects.lua.
--
-- Yang ditambahkan oleh WeatherSystem.lua:
--   - growthMultiplier (Hujan 1.2x, Badai 0.9x) & mutationMultiplier (Badai 2.0x, Meteor 1.5x)
--   - Meteor plot bonus acak (WeatherSystem.pickMeteorBonusPlot)
--   - Event WeatherChanged ke client (via RemoteRegistry.getRemote("WeatherChanged"))
--
-- Cara integrasi di Weather.lua:
--[[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RemoteRegistry = require(ReplicatedStorage.Shared.RemoteRegistry)
local WeatherSystem = require(script.Parent.WeatherSystem)

-- Di dalam loop Weather.lua ketika `weather ~= active`:
local state = WeatherSystem.getCurrentWeather()
local remote = RemoteRegistry.getRemote("WeatherChanged")
if remote and remote:IsA("RemoteEvent") then
	remote:FireAllClients({
		id = if weather then weather.id else state.id,
		growthMultiplier = state.config.growthMultiplier,
		mutationMultiplier = state.config.mutationMultiplier,
		endsAt = state.endsAt,
	})
end
]]
-- Di Garden.lua Plant/Harvest: baca `WeatherSystem.getCurrentWeather().config.growthMultiplier`
-- untuk mempercepat/memperlambat waktu tumbuh efektif saat panen jika diinginkan.

-- ============================================================================
-- 2) src/client/Effects.lua + Garden.client.lua <-> MutationVisuals + HighlightManager
-- ============================================================================
-- Existing Garden.client.lua sudah memakai PlantModel.decorate() (rainbow parts + ParticleEmitter)
-- dan 1 `Highlight` instance untuk ghost preview tanam (line 314).
--
-- A. MutationVisuals.lua:
--    - Dipakai untuk mutasi tambahan Fase 3/8 (Gigantisme, Kerdil, Bercahaya, Beracun, Kristal, Api, Es, Emas, Pelangi, Bayangan)
--      dan untuk dekorasi model hasil panen/petak kompetisi saat tidak melewati PlantModel.decorate().
--    - Di Garden.client.lua, setelah `PlantModel.decorate(...)`: panggil
--      `MutationVisuals.applyVisuals(model, ids)` hanya untuk mutasi yang belum ditangani PlantModel (misal Api/Kristal/Bayangan/Beracun)
--      agar tidak menumpuk ParticleEmitter dobel.
--
-- B. HighlightManager.lua (batas keras <= 31 Highlight per client):
--    - Existing Garden.client.lua sudah memegang 1 Highlight untuk `ghost` tanam (sisa budget aman = 30 Highlight).
--    - Panggil `HighlightManager.setHover(targetModel)` saat pointer/aim mengarah ke tanaman siap panen,
--      dan `HighlightManager.setSelected(targetModel, true)` saat memilih objek untuk trade/inspect.
--    - Jangan buat `Instance.new("Highlight")` langsung di script lain — selalu lewat `HighlightManager`.

-- ============================================================================
-- 3) Multi-Mutasi (Config.lua + MutationSystem.lua)
-- ============================================================================
-- Existing Config.lua sudah punya Config.AddMut() dan Config.Multiplier() untuk 6 mutasi awal.
-- Untuk memperluas ke 10 mutasi Fase 3:
--   - Sinkronkan 4 mutasi baru (Gigantisme, Kerdil, Beracun/Api/Kristal/Bayangan sesuai MutationSystem.Specs)
--     ke Config.Mutations + Config.MutOrder agar Config.ParseKey() dan Config.Value() mengenali key baru.
--   - Pertahankan aturan: maks 3 mutasi per tanaman (`MutationSystem.MAX_MUTATIONS_PER_PLANT = 3`),
--     mutasi warna eksklusif, mutasi cuaca aditif.

-- ============================================================================
-- 4) TradeSystem Remotes (Wiring di Server)
-- ============================================================================
-- Remote yang sudah terdaftar di RemoteRegistry.lua untuk TradeSystem:
--   1. ProposeTrade  (RemoteFunction) -> args: (targetUserId: number, initialItems: { TradeItem }?)
--   2. TradeUpdate   (RemoteEvent)    -> payload: { tradeId, state, partnerId, offerA, offerB, confirmedA, confirmedB }
--   3. ConfirmTrade  (RemoteFunction) -> args: (tradeId: string)
--   4. CancelTrade   (RemoteEvent)    -> args: (tradeId: string)
--
-- Aturan keamanan server saat menghubungkan TradeSystem:
--   - Cek `LiveConfig.flag("TradeEnabled")` di semua handler Trade sebelum proses.
--   - Validasi kepemilikan item di `data.harvest` / `data.seeds` sebelum `TradeSystem.addItem()`.
--   - Setiap kali offer berubah, panggil `TradeSystem.addItem()` (otomatis reset konfirmasi kedua pihak)
--     lalu fire `TradeUpdate` ke kedua pemain.
--   - Setelah `TradeSystem.execute()` sukses, mutasikan kedua profil dalam satu langkah sinkron (tanpa yield di tengah)
--     lalu panggil `Remotes.push(playerA)` dan `Remotes.push(playerB)`.

return {}
