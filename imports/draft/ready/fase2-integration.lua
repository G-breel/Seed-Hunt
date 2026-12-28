--!strict
-- imports/draft/ready/fase2-integration.lua
-- Panduan & diff integrasi Fase 2 (Ekonomi & Toko: SeedShop, ToolShop, SafetyNet, DiamondEconomy, ReceiptHandler, PolicyCheck).
-- Format: Instruksi terstruktur per file existing untuk diterapkan oleh CC di src/.

-- ============================================================================
-- 1) src/server/Data.lua
-- ============================================================================
-- Di template(), field items/pending/purchases/loginStreak/lastLogin sudah ada.
-- Tambahkan field pelengkap untuk ToolShop, DiamondEconomy, & ReceiptHandler:
--[[
		-- Setelah lastLogin = "", tambahkan:
		toolUses = {}, -- { [toolId]: remainingUses } untuk alat consumable (Gunting 5x)
		activeTools = {}, -- { sprinklerUntil = number, fertilizerPlot = { [plotKey]: mult }, luckUntil = number, growthUntil = number }
		diamondLog = {}, -- ringkas audit terakhir (opsional, max 20 entry)
		processedReceipts = {}, -- { [PurchaseId]: os.time() } dipakai ReceiptHandler
		redeemedCodes = {}, -- { [code]: os.time() } dipakai CodeRedeemSystem
		quests = { date = "", progress = {}, claimed = {} },
		achievementsClaimed = {},
		stats = { planted = 0, harvests = 0, soldCoins = 0, trades = 0, gifts = 0 },
		totalCoinsEarned = 0, -- dipakai CompetitionScoring.getBracket()
		passes = {}, -- alt entitlement jika memakai jalur DevProduct
]]
-- Di migrate(d), tambahkan fallback nil-safe agar profil v3 lama tidak error:
--[[
	d.toolUses = d.toolUses or {}
	d.activeTools = d.activeTools or {}
	d.processedReceipts = d.processedReceipts or {}
	d.redeemedCodes = d.redeemedCodes or {}
	d.achievementsClaimed = d.achievementsClaimed or {}
	d.stats = d.stats or {}
	d.totalCoinsEarned = d.totalCoinsEarned or 0
]]

-- ============================================================================
-- 2) src/shared/Config.lua
-- ============================================================================
-- Existing Config.lua sudah punya Seeds, RestockSeconds = 300, MaxBuy = 10.
-- Tambahkan referensi konstanta Fase 2 agar selaras dengan ToolShopConfig & DiamondEconomy:
--[[
Config.SkipRestockDiamonds = 15
Config.LegendPackDiamonds = 80
Config.ToolShopDistance = 20
Config.MaxToolUses = 500
]]

-- ============================================================================
-- 3) src/server/Shop.lua  (Koordinasi dengan SeedShop.lua & ToolShop.lua)
-- ============================================================================
-- REKOMENDASI: EXTEND, jangan replace Remotes.handle("Buy") dan Remotes.handle("Sell")
-- agar client existing (Shop.client.lua) tetap berfungsi tanpa breaking change.
--
-- A. Untuk SeedShop.lua:
--    - Existing Shop.lua memakai Config.StockFor(window) + data.bought.
--    - Jika ingin pakai SeedShop.getStock() (4-6 bibit acak per window + alias Naga->Cabai),
--      sinkronkan StockFor() atau delegasikan Buy ke SeedShop.buySeed(player, seedId, data, amount)
--      lalu tambahkan Remotes.step(data, 3) dan Remotes.push(player).
--    - Tambahkan handler baru untuk skip restock via diamond:
--[[
local DiamondEconomy = require(script.Parent.DiamondEconomy)
local AnalyticsLogger = require(script.Parent.AnalyticsLogger)

Remotes.handle("SkipRestock", function(player, data)
	local okSpend, err = DiamondEconomy.spendDiamonds(player, data, Config.SkipRestockDiamonds, "skip_restock")
	if not okSpend then
		return false, err or "diamonds"
	end
	AnalyticsLogger.logEconomy(player, Enum.AnalyticsEconomyFlowType.Sink, "Diamonds", Config.SkipRestockDiamonds, data.diamonds, "SkipRestock")
	data.bought = { w = -1 } -- reset kuota window pemain ini
	Remotes.push(player)
	return true
end)
]]
--
-- B. Untuk ToolShop.lua:
--    - Daftarkan handler baru di RemoteRegistry (atau Remotes.handle di Shop.lua) agar tidak bentrok dengan Buy bibit:
--[[
local ToolShop = require(script.Parent.ToolShop)

Remotes.handle("GetToolCatalog", function(_player, _data)
	return true, ToolShop.getTools()
end)

Remotes.handle("BuyTool", function(player, data, toolName: any, qty: any)
	if typeof(toolName) ~= "string" then return false, "bad" end
	if not Remotes.isInt(qty or 1, 1, 10) then return false, "bad" end
	local okBuy, res = ToolShop.buyTool(player, toolName, data, qty or 1)
	if not okBuy then
		return false, res.error or "bad"
	end
	AnalyticsLogger.logEconomy(player, Enum.AnalyticsEconomyFlowType.Sink, "Coins", res.spent or 0, data.coins, "BuyTool:" .. toolName)
	Remotes.push(player)
	return true, res
end)
]]

-- ============================================================================
-- 4) src/server/Remotes.lua  (Koordinasi SafetyNet.lua)
-- ============================================================================
-- Di Remotes.push(player, notice) baris 100-105 saat ini sudah ada inline anti-macet:
--   if data.coins < Config.Seeds[Config.Cheapest].price and next(data.seeds) == nil ...
-- Ganti blok inline tersebut dengan panggilan ke SafetyNet.lua agar ada cooldown 10 menit
-- dan batas MAX_PER_SERVER_LIFE (5x per server life) untuk mencegah farming koin gratis:
--[[
local SafetyNet = require(script.Parent.SafetyNet)

-- Di dalam Remotes.push(player, notice):
local safetyProfile = {
	coins = data.coins,
	seeds = data.seeds,
	harvest = data.harvest,
	plantedCount = Remotes.count(data.plants),
}
local granted, freeSeedId = SafetyNet.grantFreeSeed(player, safetyProfile)
if granted and freeSeedId then
	notice = "freeSeed"
end
]]

-- ============================================================================
-- 5) PolicyCheck & ReceiptHandler (Fase 2 Monetisasi Awal)
-- ============================================================================
-- - Di Main.server.lua onLeave(player): panggil PolicyCheck.clearCache(player) & SafetyNet.clearSession(player).
-- - Sebelum membuka UI/pembelian paket acak berbayar (Paket Ramuan), client memanggil
--   RemoteFunction "CanBuyRandomItem" -> PolicyCheck.canBuyRandomItem(player).
-- - ReceiptHandler.setProfileResolver() wajib mengembalikan data dari Data.get(player)
--   sebelum ReceiptHandler.bind() dipanggil (lihat wiring-snippet.lua).

return {}
