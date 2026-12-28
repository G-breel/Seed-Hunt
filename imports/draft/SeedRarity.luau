--!strict
-- imports/draft/SeedRarity.luau
-- Draft module kelangkaan bibit (AG-D1, diselaraskan dengan Config.lua + GPT-BT).
-- Rojo wired: ReplicatedStorage.Shared / ServerScriptService.SeedHunt

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local Config = if SharedFolder and SharedFolder:FindFirstChild("Config") then require((ReplicatedStorage :: any).Shared.Config) else nil
local _ = { Config }
-- [/AG-T8]

export type RarityTier = "Biasa" | "Langka" | "Epik" | "Legenda"

export type RarityChances = {
	Biasa: number,
	Langka: number,
	Epik: number,
	Legenda: number,
}

export type SeedConfig = {
	id: string,
	nameID: string,
	nameEN: string,
	buyPrice: number,
	growSeconds: number,
	baseSell: number,
	chances: RarityChances,
	sellByRarity: { [RarityTier]: number },
}

local SeedRarity = {}

SeedRarity.TierOrder = { "Biasa", "Langka", "Epik", "Legenda" } :: { RarityTier }

-- Multiplier dibatasi max 2.1x agar harga Cabai (180k) + mutasi tidak meledak di luar kendali ekonomi.
SeedRarity.RarityMultiplier = {
	Biasa = 1.0,
	Langka = 1.25,
	Epik = 1.6,
	Legenda = 2.1,
} :: { [RarityTier]: number }

SeedRarity.Aliases = {
	Naga = "Cabai",
	["Dragon Fruit"] = "Cabai",
} :: { [string]: string }

local function buildSellTable(baseSell: number): { [RarityTier]: number }
	return {
		Biasa = math.floor(baseSell * SeedRarity.RarityMultiplier.Biasa),
		Langka = math.floor(baseSell * SeedRarity.RarityMultiplier.Langka),
		Epik = math.floor(baseSell * SeedRarity.RarityMultiplier.Epik),
		Legenda = math.floor(baseSell * SeedRarity.RarityMultiplier.Legenda),
	}
end

SeedRarity.Seeds = {
	Wortel = {
		id = "Wortel",
		nameID = "Wortel",
		nameEN = "Carrot",
		buyPrice = 15,
		growSeconds = 30,
		baseSell = 22,
		chances = { Biasa = 60, Langka = 25, Epik = 12, Legenda = 3 },
		sellByRarity = buildSellTable(22),
	},
	Tomat = {
		id = "Tomat",
		nameID = "Tomat",
		nameEN = "Tomato",
		buyPrice = 40,
		growSeconds = 60,
		baseSell = 70,
		chances = { Biasa = 55, Langka = 28, Epik = 13, Legenda = 4 },
		sellByRarity = buildSellTable(70),
	},
	Jagung = {
		id = "Jagung",
		nameID = "Jagung",
		nameEN = "Corn",
		buyPrice = 90,
		growSeconds = 120,
		baseSell = 170,
		chances = { Biasa = 50, Langka = 30, Epik = 15, Legenda = 5 },
		sellByRarity = buildSellTable(170),
	},
	Stroberi = {
		id = "Stroberi",
		nameID = "Stroberi",
		nameEN = "Strawberry",
		buyPrice = 400,
		growSeconds = 300,
		baseSell = 1100,
		chances = { Biasa = 45, Langka = 30, Epik = 18, Legenda = 7 },
		sellByRarity = buildSellTable(1100),
	},
	Labu = {
		id = "Labu",
		nameID = "Labu",
		nameEN = "Pumpkin",
		buyPrice = 900,
		growSeconds = 600,
		baseSell = 2600,
		chances = { Biasa = 35, Langka = 30, Epik = 22, Legenda = 13 },
		sellByRarity = buildSellTable(2600),
	},
	Semangka = {
		id = "Semangka",
		nameID = "Semangka",
		nameEN = "Watermelon",
		buyPrice = 2500,
		growSeconds = 1800,
		baseSell = 11000,
		chances = { Biasa = 40, Langka = 30, Epik = 20, Legenda = 10 },
		sellByRarity = buildSellTable(11000),
	},
	Cabai = {
		id = "Cabai",
		nameID = "Cabai",
		nameEN = "Chili",
		buyPrice = 20000,
		growSeconds = 7200,
		baseSell = 180000,
		chances = { Biasa = 25, Langka = 30, Epik = 28, Legenda = 17 },
		sellByRarity = buildSellTable(180000),
	},
} :: { [string]: SeedConfig }

SeedRarity.Order = { "Wortel", "Tomat", "Jagung", "Stroberi", "Labu", "Semangka", "Cabai" }

local defaultRng = Random.new()

function SeedRarity.resolveSeedId(seedName: string): string
	return SeedRarity.Aliases[seedName] or seedName
end

function SeedRarity.getSeed(seedName: string): SeedConfig?
	return SeedRarity.Seeds[SeedRarity.resolveSeedId(seedName)]
end

function SeedRarity.getSellPrice(seedName: string, rarity: RarityTier): number
	local seed = SeedRarity.getSeed(seedName)
	if not seed then
		return 0
	end
	return seed.sellByRarity[rarity] or seed.baseSell
end

function SeedRarity.rollRarity(seedName: string, rng: Random?): RarityTier
	local seed = SeedRarity.getSeed(seedName)
	if not seed then
		return "Biasa"
	end

	local generator = rng or defaultRng
	local roll = generator:NextNumber(0, 100)
	local cumulative = 0

	for _, tier in SeedRarity.TierOrder do
		cumulative += (seed.chances :: { [string]: number })[tier]
		if roll <= cumulative then
			return tier
		end
	end

	return "Legenda"
end

-- Self-check: seluruh peluang bibit berjumlah 100% dan alias Naga menunjuk ke Cabai.
do
	for _, seedName in SeedRarity.Order do
		local seed = SeedRarity.Seeds[seedName]
		assert(seed ~= nil, "Seed missing: " .. seedName)
		local total = seed.chances.Biasa + seed.chances.Langka + seed.chances.Epik + seed.chances.Legenda
		assert(total == 100, "Rarity chances must sum to 100 for " .. seedName)
	end
	assert(SeedRarity.getSeed("Naga") == SeedRarity.Seeds.Cabai, "Alias Naga -> Cabai failed")
	local rolled = SeedRarity.rollRarity("Wortel", Random.new(42))
	assert(
		rolled == "Biasa" or rolled == "Langka" or rolled == "Epik" or rolled == "Legenda",
		"Invalid rolled rarity"
	)
	assert(SeedRarity.rollRarity("UnknownSeed") == "Biasa", "Unknown seed fallback failed")
end

return SeedRarity
