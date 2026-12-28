--!strict
-- ServerScriptService.SeedHunt.SeedShop
-- Draft sistem toko bibit rotasi stok global tiap 5 menit (AG-D9).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SeedRarity = require(ReplicatedStorage.Shared.SeedRarity)
local EventSystem = require(ReplicatedStorage.Shared.EventSystem)
local LiveConfig = require(script.Parent.LiveConfig)
local Data = require(script.Parent.Data)
local AnalyticsLogger = require(script.Parent.AnalyticsLogger)
local RemoteRegistry = require(ReplicatedStorage.Shared.RemoteRegistry)
local _ = { SeedRarity, Data, AnalyticsLogger, RemoteRegistry }

export type StockItem = {
	seedId: string,
	nameID: string,
	price: number,
	rarity: string,
	stock: number,
}

export type ShopProfile = {
	coins: number,
	seeds: { [string]: number }?,
}

export type BuyResult = {
	success: boolean,
	spent: number?,
	remainingStock: number?,
	error: string?,
}

type CatalogEntry = {
	id: string,
	nameID: string,
	price: number,
	rarity: string,
	minStock: number,
	maxStock: number,
	chance: number,
	guaranteed: boolean?,
}

local SeedShop = {}

SeedShop.RESTOCK_SECONDS = 300 -- 5 menit (selaras Config.RestockSeconds)
SeedShop.MIN_LISTED_SEEDS = 4
SeedShop.MAX_LISTED_SEEDS = 6

-- Angka diselaraskan dengan Config.lua; alias "Naga" diarahkan ke "Cabai".
local CATALOG: { CatalogEntry } = {
	{ id = "Wortel", nameID = "Wortel", price = 15, rarity = "Biasa", minStock = 3, maxStock = 8, chance = 1.0, guaranteed = true },
	{ id = "Tomat", nameID = "Tomat", price = 40, rarity = "Biasa", minStock = 2, maxStock = 6, chance = 1.0 },
	{ id = "Jagung", nameID = "Jagung", price = 90, rarity = "Biasa", minStock = 1, maxStock = 5, chance = 1.0 },
	{ id = "Stroberi", nameID = "Stroberi", price = 400, rarity = "Langka", minStock = 1, maxStock = 3, chance = 0.5 },
	{ id = "Labu", nameID = "Labu", price = 900, rarity = "Langka", minStock = 1, maxStock = 2, chance = 0.5 },
	{ id = "Semangka", nameID = "Semangka", price = 2500, rarity = "Epik", minStock = 1, maxStock = 1, chance = 0.25 },
	{ id = "Cabai", nameID = "Cabai", price = 20000, rarity = "Legenda", minStock = 1, maxStock = 1, chance = 0.05 },
}

local ALIASES: { [string]: string } = {
	Naga = "Cabai",
}

-- Pembelian dicatat per jendela waktu dan per pemain (server-authoritative).
local purchasedInWindow: { [number]: { [string]: { [string]: number } } } = {}

local function currentWindow(now: number?): number
	local ts = now or os.time()
	return math.floor(ts / SeedShop.RESTOCK_SECONDS)
end

local function playerKey(player: Player?): string
	return if player then tostring(player.UserId) else "offline_test"
end

function SeedShop.restockTimer(now: number?): number
	local ts = now or os.time()
	local rem = SeedShop.RESTOCK_SECONDS - (ts % SeedShop.RESTOCK_SECONDS)
	return if rem == SeedShop.RESTOCK_SECONDS then 0 else rem
end

function SeedShop.getStock(now: number?): { StockItem }
	local slot = currentWindow(now)
	local rng = Random.new(slot * 7919 + 17)
	local list: { StockItem } = {}

	for _, entry in CATALOG do
		if entry.guaranteed or (#list < SeedShop.MAX_LISTED_SEEDS and rng:NextNumber() <= entry.chance) then
			local qty = rng:NextInteger(entry.minStock, entry.maxStock)
			table.insert(list, {
				seedId = entry.id,
				nameID = entry.nameID,
				price = entry.price,
				rarity = entry.rarity,
				stock = qty,
			})
		end
	end

	-- Pastikan minimal 4 jenis bibit tampil di toko tiap rotasi.
	for _, entry in CATALOG do
		if #list >= SeedShop.MIN_LISTED_SEEDS then
			break
		end
		local exists = false
		for _, item in list do
			if item.seedId == entry.id then
				exists = true
				break
			end
		end
		if not exists then
			table.insert(list, {
				seedId = entry.id,
				nameID = entry.nameID,
				price = entry.price,
				rarity = entry.rarity,
				stock = entry.minStock,
			})
		end
	end

	if LiveConfig.flag("EventEnabled") then
		for _, item in list do
			item.price = EventSystem.discountedPrice(item.price, now)
		end
	end

	return list
end

function SeedShop.buySeed(
	player: Player?,
	rawSeedName: string,
	profile: ShopProfile?,
	quantity: number?,
	now: number?
): BuyResult
	local seedName = ALIASES[rawSeedName] or rawSeedName
	local maxBuy = LiveConfig.get("MaxBuy")
	local maxStacks = LiveConfig.get("MaxStacks")
	local qty = math.floor(quantity or 1)
	if qty < 1 or qty > maxBuy or qty ~= qty then
		return { success = false, error = "invalid_quantity" }
	end
	if not profile then
		return { success = false, error = "profile_not_ready" }
	end

	local stockList = SeedShop.getStock(now)
	local found: StockItem? = nil
	for _, item in stockList do
		if item.seedId == seedName then
			found = item
			break
		end
	end
	if not found then
		return { success = false, error = "not_in_stock" }
	end

	local slot = currentWindow(now)
	-- Bersihkan window lama agar purchasedInWindow tidak menumpuk tanpa batas.
	for w in purchasedInWindow do
		if w ~= slot then
			purchasedInWindow[w] = nil
		end
	end
	local pKey = playerKey(player)
	purchasedInWindow[slot] = purchasedInWindow[slot] or {}
	purchasedInWindow[slot][pKey] = purchasedInWindow[slot][pKey] or {}

	local bought = purchasedInWindow[slot][pKey][seedName] or 0
	local available = math.max(0, found.stock - bought)
	if available < qty then
		return { success = false, remainingStock = available, error = "out_of_stock" }
	end

	local totalCost = found.price * qty
	if profile.coins < totalCost then
		return { success = false, remainingStock = available, error = "insufficient_coins" }
	end
	local existingQty = if profile.seeds then (profile.seeds[seedName] or 0) else 0
	if existingQty + qty > maxStacks then
		return { success = false, remainingStock = available, error = "max_stacks" }
	end

	profile.coins -= totalCost
	profile.seeds = profile.seeds or {}
	local seeds = profile.seeds :: { [string]: number }
	seeds[seedName] = existingQty + qty
	purchasedInWindow[slot][pKey][seedName] = bought + qty
	if AnalyticsLogger and player then
		AnalyticsLogger.logEconomy(player, "Sink", "Coins", totalCost, profile.coins, "BuySeed", seedName)
	end

	return {
		success = true,
		spent = totalCost,
		remainingStock = available - qty,
		error = nil,
	}
end

do
	local sA = SeedShop.getStock(1700000100)
	local sB = SeedShop.getStock(1700000100)
	assert(#sA >= 4 and #sA <= 6 and #sA == #sB and sA[1].stock == sB[1].stock, "Global shop stock must be deterministic")
	local prof: ShopProfile = { coins = 100 }
	local res = SeedShop.buySeed(nil, "Wortel", prof, 2, 1700000100)
	assert(res.success and prof.coins == 70 and prof.seeds and prof.seeds.Wortel == 2, "Buy seed failed")
end

return SeedShop
