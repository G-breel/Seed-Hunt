--!strict
-- imports/draft/ToolShopConfig.luau
-- Draft konfigurasi Toko Alat Fase 2 (konversi GPT-BT §5).
-- Rojo wired: ReplicatedStorage.Shared / ServerScriptService.SeedHunt

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local Config = if SharedFolder and SharedFolder:FindFirstChild("Config") then require((ReplicatedStorage :: any).Shared.Config) else nil
local _ = { Config }
-- [/AG-T8]

export type ToolKind = "reusable" | "consumable" | "area_timed" | "buff_potion"

export type ToolDef = {
	id: string,
	nameID: string,
	nameEN: string,
	kind: ToolKind,
	priceCoins: number,
	uses: number?, -- nil jika permanen atau timed
	durationSeconds: number?, -- nil jika instan/permanen
	areaStuds: number?,
	growthMultiplier: number?,
	luckMultiplier: number?,
}

local ToolShopConfig = {}

ToolShopConfig.Order = {
	"KalengSiram",
	"Sprinkler",
	"PupukBiasa",
	"PupukSuper",
	"PotionLuck",
	"PotionGrowth",
	"Gunting",
	"Cangkul",
}

ToolShopConfig.Tools = {
	KalengSiram = {
		id = "KalengSiram",
		nameID = "Kaleng Siram",
		nameEN = "Watering Can",
		kind = "reusable",
		priceCoins = 0,
	},
	Sprinkler = {
		id = "Sprinkler",
		nameID = "Sprinkler",
		nameEN = "Sprinkler",
		kind = "area_timed",
		priceCoins = 230,
		durationSeconds = 900,
		areaStuds = 3,
	},
	PupukBiasa = {
		id = "PupukBiasa",
		nameID = "Pupuk Biasa",
		nameEN = "Basic Fertilizer",
		kind = "consumable",
		priceCoins = 55,
		uses = 1,
		growthMultiplier = 1.2,
	},
	PupukSuper = {
		id = "PupukSuper",
		nameID = "Pupuk Super",
		nameEN = "Super Fertilizer",
		kind = "consumable",
		priceCoins = 125,
		uses = 1,
		growthMultiplier = 1.5,
	},
	PotionLuck = {
		id = "PotionLuck",
		nameID = "Potion Luck",
		nameEN = "Luck Potion",
		kind = "buff_potion",
		priceCoins = 220,
		uses = 1,
		durationSeconds = 300,
		luckMultiplier = 2.0,
	},
	PotionGrowth = {
		id = "PotionGrowth",
		nameID = "Potion Growth",
		nameEN = "Growth Potion",
		kind = "buff_potion",
		priceCoins = 200,
		uses = 1,
		durationSeconds = 300,
		growthMultiplier = 2.0,
	},
	Gunting = {
		id = "Gunting",
		nameID = "Gunting",
		nameEN = "Shears",
		kind = "consumable",
		priceCoins = 35,
		uses = 5,
	},
	Cangkul = {
		id = "Cangkul",
		nameID = "Cangkul",
		nameEN = "Hoe",
		kind = "reusable",
		priceCoins = 90,
	},
} :: { [string]: ToolDef }

-- Aturan GPT-BT §5: bonus tumbuh dari alat dan boost TIDAK bertumpuk; ambil yang tertinggi.
function ToolShopConfig.getHighestGrowthMultiplier(
	fertilizerMultiplier: number?,
	potionGrowthActive: boolean?,
	otherBoostMultiplier: number?
): number
	local best = 1.0
	if fertilizerMultiplier and fertilizerMultiplier > best then
		best = fertilizerMultiplier
	end
	if potionGrowthActive then
		best = math.max(best, ToolShopConfig.Tools.PotionGrowth.growthMultiplier or 2.0)
	end
	if otherBoostMultiplier and otherBoostMultiplier > best then
		best = otherBoostMultiplier
	end
	return best
end

do
	assert(#ToolShopConfig.Order == 8, "ToolShopConfig must list all 8 tools")
	for _, toolId in ToolShopConfig.Order do
		assert(ToolShopConfig.Tools[toolId] ~= nil, "Missing tool definition: " .. toolId)
	end
	assert(ToolShopConfig.getHighestGrowthMultiplier(1.5, true, 1.25) == 2.0, "Growth multipliers must take highest, not stack")
	assert(ToolShopConfig.getHighestGrowthMultiplier(1.5, false, nil) == 1.5, "Fertilizer multiplier mismatch")
end

return ToolShopConfig
