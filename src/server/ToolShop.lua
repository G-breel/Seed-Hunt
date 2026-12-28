--!strict
-- ServerScriptService.SeedHunt.ToolShop
-- Draft sistem Toko Alat Fase 2 (AG-D10).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ToolShopConfig = require(ReplicatedStorage.Shared.ToolShopConfig)
local EventSystem = require(ReplicatedStorage.Shared.EventSystem)
local LiveConfig = require(script.Parent.LiveConfig)
local Data = require(script.Parent.Data)
local AnalyticsLogger = require(script.Parent.AnalyticsLogger)
local RemoteRegistry = require(ReplicatedStorage.Shared.RemoteRegistry)
local _ = { ToolShopConfig, Data, AnalyticsLogger, RemoteRegistry }

export type ToolEntry = {
	id: string,
	nameID: string,
	nameEN: string,
	price: number,
	permanent: boolean,
	usesPerPurchase: number?,
	durationSeconds: number?,
	descriptionID: string,
}

export type ToolProfile = {
	coins: number,
	ownedTools: { [string]: boolean }?,
	toolUses: { [string]: number }?,
}

export type ToolBuyResult = {
	success: boolean,
	tool: ToolEntry?,
	error: string?,
}

local ToolShop = {}

ToolShop.Catalog = {
	KalengSiram = {
		id = "KalengSiram",
		nameID = "Kaleng Siram",
		nameEN = "Watering Can",
		price = 0,
		permanent = true,
		descriptionID = "Siram tanaman secara manual.",
	},
	Sprinkler = {
		id = "Sprinkler",
		nameID = "Sprinkler",
		nameEN = "Sprinkler",
		price = 230,
		permanent = false,
		usesPerPurchase = 1,
		durationSeconds = 900,
		descriptionID = "Siram otomatis area 3x3 selama 15 menit.",
	},
	PupukBiasa = {
		id = "PupukBiasa",
		nameID = "Pupuk Biasa",
		nameEN = "Basic Fertilizer",
		price = 25,
		permanent = false,
		usesPerPurchase = 1,
		descriptionID = "Percepat tumbuh 1 tanaman +20%.",
	},
	PupukSuper = {
		id = "PupukSuper",
		nameID = "Pupuk Super",
		nameEN = "Super Fertilizer",
		price = 125,
		permanent = false,
		usesPerPurchase = 1,
		descriptionID = "Percepat tumbuh 1 tanaman +50%.",
	},
	PotionLuck = {
		id = "PotionLuck",
		nameID = "Potion Luck",
		nameEN = "Luck Potion",
		price = 220,
		permanent = false,
		usesPerPurchase = 1,
		durationSeconds = 300,
		descriptionID = "Peluang mutasi 2x selama 5 menit.",
	},
	PotionGrowth = {
		id = "PotionGrowth",
		nameID = "Potion Growth",
		nameEN = "Growth Potion",
		price = 200,
		permanent = false,
		usesPerPurchase = 1,
		durationSeconds = 300,
		descriptionID = "Percepat tumbuh kebun 2x selama 5 menit.",
	},
	Gunting = {
		id = "Gunting",
		nameID = "Gunting",
		nameEN = "Shears",
		price = 35,
		permanent = false,
		usesPerPurchase = 5,
		descriptionID = "Cabut 1 tanaman per pemakaian (5x pakai).",
	},
	Cangkul = {
		id = "Cangkul",
		nameID = "Cangkul",
		nameEN = "Hoe",
		price = 90,
		permanent = true,
		descriptionID = "Alat permanen untuk membuka upgrade petak.",
	},
} :: { [string]: ToolEntry }

ToolShop.Order = { "KalengSiram", "Sprinkler", "PupukBiasa", "PupukSuper", "PotionLuck", "PotionGrowth", "Gunting", "Cangkul" }

local function priceOf(entry: ToolEntry, now: number?): number
	return if LiveConfig.flag("EventEnabled") then EventSystem.discountedPrice(entry.price, now) else entry.price
end

function ToolShop.getTools(now: number?): { ToolEntry }
	local out: { ToolEntry } = {}
	for _, id in ToolShop.Order do
		local entry = table.clone(ToolShop.Catalog[id])
		entry.price = priceOf(entry, now)
		table.insert(out, entry)
	end
	return out
end

function ToolShop.buyTool(player: Player?, toolName: string, profile: ToolProfile?, now: number?): ToolBuyResult
	local entry = ToolShop.Catalog[toolName]
	if not entry then
		return { success = false, error = "unknown_tool" }
	end
	if not profile then
		return { success = false, error = "profile_not_ready" }
	end

	profile.ownedTools = profile.ownedTools or {}
	local owned = profile.ownedTools :: { [string]: boolean }
	if entry.permanent and owned[entry.id] then
		return { success = false, error = "already_owned" }
	end

	local price = priceOf(entry, now)
	if profile.coins < price then
		return { success = false, error = "insufficient_coins" }
	end

	local addUses = entry.usesPerPurchase or 1
	if not entry.permanent then
		local curUses = if profile.toolUses then (profile.toolUses[entry.id] or 0) else 0
		if curUses + addUses > 500 then
			return { success = false, error = "max_stacks" }
		end
	end

	profile.coins -= price
	if entry.permanent then
		owned[entry.id] = true
	else
		profile.toolUses = profile.toolUses or {}
		local uses = profile.toolUses :: { [string]: number }
		uses[entry.id] = (uses[entry.id] or 0) + addUses
	end
	if AnalyticsLogger and player and price > 0 then
		AnalyticsLogger.logEconomy(player, "Sink", "Coins", price, profile.coins, "BuyTool", entry.id)
	end

	return { success = true, tool = entry, error = nil }
end

do
	assert(#ToolShop.getTools() == 8, "ToolShop must return 8 tools")
	local now = 1700000100 -- Selasa tanpa event
	local p: ToolProfile = { coins = 300 }
	local r1 = ToolShop.buyTool(nil, "Cangkul", p, now)
	assert(r1.success and p.coins == 210 and p.ownedTools and p.ownedTools.Cangkul, "Permanent tool buy failed")
	local rDup = ToolShop.buyTool(nil, "Cangkul", p, now)
	assert(not rDup.success and rDup.error == "already_owned", "Duplicate permanent buy must fail")
	local r2 = ToolShop.buyTool(nil, "Gunting", p, now)
	assert(r2.success and p.toolUses and p.toolUses.Gunting == 5, "Consumable uses failed")
end

return ToolShop
