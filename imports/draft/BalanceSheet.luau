--!strict
-- imports/draft/BalanceSheet.luau
-- Tabel ringkasan seluruh angka ekonomi Seed Hunt + estimasi koin/menit & break-even (AG-T7).
-- Rojo wired: ReplicatedStorage.Shared / ServerScriptService.SeedHunt

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local Config = if SharedFolder and SharedFolder:FindFirstChild("Config") then require((ReplicatedStorage :: any).Shared.Config) else nil
local SeedRarity = if SharedFolder and SharedFolder:FindFirstChild("SeedRarity") then require((ReplicatedStorage :: any).Shared.SeedRarity) else nil
local ToolShopConfig = if SharedFolder and SharedFolder:FindFirstChild("ToolShopConfig") then require((ReplicatedStorage :: any).Shared.ToolShopConfig) else nil
local _ = { Config, SeedRarity, ToolShopConfig }
-- [/AG-T8]

export type SeedBalanceRow = {
	id: string,
	rarity: string,
	buyCoins: number,
	growSeconds: number,
	baseSell: number,
	roiMultiplier: number,
	coinsPerMinutePerPlot: number,
}

export type TierRate = {
	tier: string,
	plots: number,
	coinsPerMinute: number,
	typicalSetup: string,
}

export type BreakEvenRow = {
	targetItem: string,
	costCoins: number,
	recommendedTier: string,
	estimatedMinutes: number,
}

local BalanceSheet = {}

BalanceSheet.Seeds = {
	{ id = "Wortel", rarity = "Biasa", buyCoins = 15, growSeconds = 30, baseSell = 22, roiMultiplier = 1.47, coinsPerMinutePerPlot = 14.0 },
	{ id = "Tomat", rarity = "Biasa", buyCoins = 40, growSeconds = 60, baseSell = 70, roiMultiplier = 1.75, coinsPerMinutePerPlot = 30.0 },
	{ id = "Jagung", rarity = "Biasa", buyCoins = 90, growSeconds = 120, baseSell = 170, roiMultiplier = 1.89, coinsPerMinutePerPlot = 40.0 },
	{ id = "Stroberi", rarity = "Langka", buyCoins = 400, growSeconds = 300, baseSell = 1100, roiMultiplier = 2.75, coinsPerMinutePerPlot = 140.0 },
	{ id = "Labu", rarity = "Langka", buyCoins = 900, growSeconds = 600, baseSell = 2600, roiMultiplier = 2.89, coinsPerMinutePerPlot = 170.0 },
	{ id = "Semangka", rarity = "Epik", buyCoins = 2500, growSeconds = 1800, baseSell = 11000, roiMultiplier = 4.40, coinsPerMinutePerPlot = 283.3 },
	{ id = "Cabai", rarity = "Legenda", buyCoins = 20000, growSeconds = 7200, baseSell = 180000, roiMultiplier = 9.00, coinsPerMinutePerPlot = 1333.3 },
} :: { SeedBalanceRow }

BalanceSheet.ToolsCoins = {
	KalengSiram = 0,
	Gunting = 35,
	PupukBiasa = 55,
	Cangkul = 90,
	PupukSuper = 125,
	PotionGrowth = 200,
	PotionLuck = 220,
	Sprinkler = 230,
}

BalanceSheet.MutationMultipliers = {
	Gigantisme = 2.5,
	Kerdil = 1.2,
	Bercahaya = 2.0,
	Beracun = 3.0,
	Kristal = 4.0,
	Api = 5.0,
	Es = 3.0,
	Emas = 20.0,
	Bayangan = 15.0,
	Pelangi = 50.0,
}

BalanceSheet.DiamondBudgetPerDay = {
	LoginStreakAvg = 3.57, -- 25/minggu
	DailyQuests = 12.0, -- 3 x 4
	AchievementsWeek1Avg = 4.86, -- ~34 di 7 hari pertama
	TotalFreePerDay = 20.43,
}

BalanceSheet.DiamondSinks = {
	SkipRestock = 15,
	LegendPack = 80,
	CosmeticMin = 100,
	CosmeticMax = 1000,
}

BalanceSheet.PlayerTierRates = {
	{ tier = "Newbie", plots = 6, coinsPerMinute = 84, typicalSetup = "6 Wortel/Tomat awal" },
	{ tier = "Mid", plots = 18, coinsPerMinute = 2500, typicalSetup = "Campuran Stroberi + Labu + mutasi" },
	{ tier = "Pro", plots = 42, coinsPerMinute = 18000, typicalSetup = "Semangka + Cabai + sprinkler + mutasi" },
} :: { TierRate }

BalanceSheet.BreakEven = {
	{ targetItem = "Upgrade Lv1 (10 petak)", costCoins = 300, recommendedTier = "Newbie", estimatedMinutes = 3.6 },
	{ targetItem = "Cangkul", costCoins = 90, recommendedTier = "Newbie", estimatedMinutes = 1.1 },
	{ targetItem = "Sprinkler", costCoins = 230, recommendedTier = "Newbie", estimatedMinutes = 2.7 },
	{ targetItem = "Upgrade Lv5 (26 petak)", costCoins = 1518, recommendedTier = "Mid", estimatedMinutes = 0.6 },
	{ targetItem = "Bibit Cabai (1x)", costCoins = 20000, recommendedTier = "Mid", estimatedMinutes = 8.0 },
	{ targetItem = "Upgrade Lv10 (46 petak)", costCoins = 11533, recommendedTier = "Pro", estimatedMinutes = 0.6 },
} :: { BreakEvenRow }

function BalanceSheet.getSeedRow(seedId: string): SeedBalanceRow?
	for _, row in BalanceSheet.Seeds do
		if row.id == seedId then
			return row
		end
	end
	return nil
end

function BalanceSheet.estimateMinutesToAfford(costCoins: number, tierName: string): number
	for _, t in BalanceSheet.PlayerTierRates do
		if t.tier == tierName and t.coinsPerMinute > 0 then
			return math.ceil((costCoins / t.coinsPerMinute) * 10) / 10
		end
	end
	return 0
end

do
	assert(#BalanceSheet.Seeds == 7, "BalanceSheet must list 7 seeds")
	assert(BalanceSheet.estimateMinutesToAfford(300, "Newbie") <= 4.0, "First upgrade break-even must stay <= 5 mins")
	assert(BalanceSheet.DiamondBudgetPerDay.TotalFreePerDay >= 19 and BalanceSheet.DiamondBudgetPerDay.TotalFreePerDay <= 22, "Free diamond target ~20/day")
end

return BalanceSheet
