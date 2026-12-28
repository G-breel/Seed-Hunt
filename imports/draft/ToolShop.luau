--!strict
-- imports/draft/ToolShop.luau
-- Draft sistem Toko Alat Fase 2 (AG-D10).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local ServerFolder = ServerScriptService:FindFirstChild("SeedHunt")
local ToolShopConfig = if SharedFolder and SharedFolder:FindFirstChild("ToolShopConfig") then require((ReplicatedStorage :: any).Shared.ToolShopConfig) else nil
local Data = if ServerFolder and ServerFolder:FindFirstChild("Data") then require((ServerScriptService :: any).SeedHunt.Data) else nil
local AnalyticsLogger = if ServerFolder and ServerFolder:FindFirstChild("AnalyticsLogger") then require((ServerScriptService :: any).SeedHunt.AnalyticsLogger) else nil
local RemoteRegistry = if SharedFolder and SharedFolder:FindFirstChild("RemoteRegistry") then require((ReplicatedStorage :: any).Shared.RemoteRegistry) else nil
local _ = { ToolShopConfig, Data, AnalyticsLogger, RemoteRegistry }
-- [/AG-T8]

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
		price = 55,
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

function ToolShop.getTools(): { ToolEntry }
	local out: { ToolEntry } = {}
	for _, id in ToolShop.Order do
		table.insert(out, ToolShop.Catalog[id])
	end
	return out
end

function ToolShop.buyTool(_player: Player?, toolName: string, profile: ToolProfile?): ToolBuyResult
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

	if profile.coins < entry.price then
		return { success = false, error = "insufficient_coins" }
	end

	-- Rojo wired: AnalyticsLogger (ServerScriptService.SeedHunt.AnalyticsLogger)
	profile.coins -= entry.price
	if entry.permanent then
		owned[entry.id] = true
	else
		profile.toolUses = profile.toolUses or {}
		local uses = profile.toolUses :: { [string]: number }
		uses[entry.id] = (uses[entry.id] or 0) + (entry.usesPerPurchase or 1)
	end

	return { success = true, tool = entry, error = nil }
end

do
	assert(#ToolShop.getTools() == 8, "ToolShop must return 8 tools")
	local p: ToolProfile = { coins = 300 }
	local r1 = ToolShop.buyTool(nil, "Cangkul", p)
	assert(r1.success and p.coins == 210 and p.ownedTools and p.ownedTools.Cangkul, "Permanent tool buy failed")
	local rDup = ToolShop.buyTool(nil, "Cangkul", p)
	assert(not rDup.success and rDup.error == "already_owned", "Duplicate permanent buy must fail")
	local r2 = ToolShop.buyTool(nil, "Gunting", p)
	assert(r2.success and p.toolUses and p.toolUses.Gunting == 5, "Consumable uses failed")
end

return ToolShop
