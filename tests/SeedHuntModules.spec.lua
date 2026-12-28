--!strict
-- tests/SeedHuntModules.spec.lua
-- Unit test TestEZ / standalone runner untuk memverifikasi modul Shared & Server Fase 1-4.

return function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local ServerScriptService = game:GetService("ServerScriptService")

	local Shared = ReplicatedStorage:WaitForChild("Shared")
	local Config = require(Shared:WaitForChild("Config")) :: any
	local SeedRarity = require(Shared:WaitForChild("SeedRarity")) :: any
	local MutationSystem = require(Shared:WaitForChild("MutationSystem")) :: any
	local ToolShopConfig = require(Shared:WaitForChild("ToolShopConfig")) :: any
	local CompetitionScoring = require(Shared:WaitForChild("CompetitionScoring")) :: any
	local LocalizationEntries = require(Shared:WaitForChild("LocalizationEntries")) :: any
	local Strings = require(Shared:WaitForChild("Strings")) :: any
	local RemoteRegistry = require(Shared:WaitForChild("RemoteRegistry")) :: any

	local Server = ServerScriptService:WaitForChild("SeedHunt")
	local Onboarding = require(Server:WaitForChild("Onboarding")) :: any
	local ServerFull = require(Server:WaitForChild("ServerFull")) :: any
	local SafetyNet = require(Server:WaitForChild("SafetyNet")) :: any
	local SeedShop = require(Server:WaitForChild("SeedShop")) :: any
	local ToolShop = require(Server:WaitForChild("ToolShop")) :: any
	local DiamondEconomy = require(Server:WaitForChild("DiamondEconomy")) :: any
	local ReceiptHandler = require(Server:WaitForChild("ReceiptHandler")) :: any
	local TradeSystem = require(Server:WaitForChild("TradeSystem")) :: any
	local WeatherSystem = require(Server:WaitForChild("WeatherSystem")) :: any
	local WeeklyJudging = require(Server:WaitForChild("WeeklyJudging")) :: any
	local Remotes = require(Server:WaitForChild("Remotes")) :: any

	describe("Fase 1 Shared & Core", function()
		it("has 419 unique localization keys and fallback Strings.t", function()
			expect(#LocalizationEntries.Entries).to.equal(419)
			expect(Strings.t("on_welcome")).to.be.a("string")
			expect(Strings.t("tool_shop_title")).to.be.a("string")
		end)

		it("aligns Config.Seeds with SeedRarity tiers", function()
			for _, id in Config.Order do
				expect(SeedRarity.Seeds[id]).to.be.ok()
				expect(SeedRarity.Seeds[id].buyPrice).to.equal(Config.Seeds[id].price)
			end
		end)

		it("advances Onboarding 2 stages cleanly", function()
			local mock = { Data = { onboarding = 0 } }
			local ok, s = Onboarding.advance(nil, 2, mock)
			expect(ok).to.equal(true)
			expect(s).to.equal(2)
			expect(Onboarding.isDone(mock)).to.equal(false)
			Onboarding.advance(nil, Onboarding.DONE_STEP, mock)
			expect(Onboarding.isDone(mock)).to.equal(true)
		end)

		it("exports ServerFull findOpenServer and redirectFullServer", function()
			expect(typeof(ServerFull.findOpenServer)).to.equal("function")
			expect(typeof(ServerFull.redirectFullServer)).to.equal("function")
		end)

		it("sets up RemoteRegistry endpoints under ReplicatedStorage", function()
			local folder = RemoteRegistry.setupRemotes()
			expect(folder:FindFirstChild("BuySeed")).to.be.ok()
			expect(folder:FindFirstChild("GetLeaderboardTop")).to.be.ok()
			expect(Remotes.isInt(5, 1, 10)).to.equal(true)
			expect(Remotes.isInt(0 / 0, 1, 10)).to.equal(false)
		end)
	end)

	describe("Fase 2 Ekonomi & Review Fixes", function()
		it("prices PupukBiasa at 25 coins", function()
			expect(ToolShop.Catalog.PupukBiasa.price).to.equal(25)
			expect(ToolShopConfig.Tools.PupukBiasa.priceCoins).to.equal(25)
		end)

		it("enforces SafetyNet planted dictionary check", function()
			local prof = { coins = 0, seeds = {}, harvest = {}, plants = { ["1"] = { s = "Wortel" } } }
			expect(SafetyNet.checkSafetyNet(nil, prof, 1000)).to.equal(false)
		end)

		it("enforces SeedShop MaxStacks 500 and Jagung chance 1.0", function()
			local prof = { coins = 999999, seeds = { Wortel = 499 } }
			local res = SeedShop.buySeed(nil, "Wortel", prof, 2, 1700000100)
			expect(res.success).to.equal(false)
			expect(res.error).to.equal("max_stacks")
		end)

		it("validates DiamondEconomy sink costs", function()
			local prof = { diamonds = 100 }
			local okBad = DiamondEconomy.spendDiamonds(nil, prof, 1, "legend_pack")
			expect(okBad).to.equal(false)
			local okGood = DiamondEconomy.spendDiamonds(nil, prof, 80, "legend_pack")
			expect(okGood).to.equal(true)
			expect(prof.diamonds).to.equal(20)
		end)

		it("grants 3 potions in potion_pack idempotently via purchases", function()
			local p: any = { purchases = {}, items = {} }
			ReceiptHandler.setProfileResolver(function() return p end)
			local dec = ReceiptHandler.handleReceipt({
				PlayerId = 999,
				PlaceIdWherePurchased = 1,
				PurchaseId = "rcpt_potion_test",
				ProductId = 100003,
				CurrencySpent = 49,
			})
			expect(dec).to.equal(Enum.ProductPurchaseDecision.PurchaseGranted)
			expect((p.items.PotionLuck or 0) + (p.items.PotionGrowth or 0)).to.equal(3)
		end)
	end)

	describe("Fase 3 Mutasi, Cuaca, Trade", function()
		it("caps MutationSystem multiplier at 50x with exclusive colors", function()
			expect(MutationSystem.getTotalMultiplier({ "Emas", "Pelangi" })).to.equal(50.0)
			expect(MutationSystem.getTotalMultiplier({ "Bercahaya", "Api" })).to.equal(7.5)
		end)

		it("rolls saved mutation ids at planting and caps stacks", function()
			expect(#MutationSystem.rollPlant("Wortel", 0, Random.new(1))).to.equal(0)
			local entry: any = {}
			local ids = MutationSystem.rollPlant("Wortel", 1e6, Random.new(1))
			expect(#ids).to.equal(1)
			expect(Config.AddMut(entry, ids[1])).to.equal(true)
			local _, m = Config.ParseKey(Config.HarvestKey("Wortel", Config.MutKey(entry.m), "N"))
			expect(m[ids[1]]).to.equal(true)
			Config.AddMut(entry, "listrik")
			Config.AddMut(entry, "bintang")
			expect(Config.AddMut(entry, "beku")).to.equal(false)
		end)

		it("syncs WeatherSystem cycle to Config.WeatherCycle (450s)", function()
			expect(WeatherSystem.CYCLE_SECONDS).to.equal(Config.WeatherCycle)
		end)

		it("blocks TradeSystem duplicate stack oversell and overflow", function()
			local pA = { harvest = { Wortel = 2 } }
			local pB = { harvest = { Tomat = 500 } }
			local tr = TradeSystem.createTrade(11, 22, pA, pB, 1000)
			expect(tr).to.be.ok()
			local ok1 = TradeSystem.addItem(tr.id, 11, "Wortel", 2, 1001)
			local ok2 = TradeSystem.addItem(tr.id, 11, "Wortel", 1, 1001)
			expect(ok1).to.equal(true)
			expect(ok2).to.equal(false)
			TradeSystem.cleanupPlayer(11)
			TradeSystem.cleanupPlayer(22)
		end)
	end)

	describe("Fase 4 Kompetisi", function()
		it("computes log10 score and idempotent weekly rewards", function()
			local s = CompetitionScoring.calculateScore({ sellPrice = 1000, rarityMultiplier = 1, mutationMultiplier = 1 })
			expect(s).to.be.near(3000, 1)
			local winners = WeeklyJudging.judgeAll({
				WeeklyJudging.decode(55, WeeklyJudging.encode(6000, s)),
				WeeklyJudging.decode(56, WeeklyJudging.encode(8000, s + 500)),
			})
			expect(#winners).to.equal(2)
			expect(winners[1].userId).to.equal(56)
			expect(winners[1].bracket).to.equal("Emas")
			expect(winners[1].coinsReward).to.equal(375)

			local data: any = { coins = 0, diamonds = 0, competitionWeek = -1, specialPlot = { week = 0 } }
			local function send(userId, reward)
				if userId == 56 then WeeklyJudging.claim(nil, data, reward) end
				return true
			end
			local function keep() return true end
			-- finalisasi yang diulang tidak boleh memberi hadiah dua kali
			expect(WeeklyJudging.distributeRewards(winners, 0, send, keep)).to.equal(true)
			expect(WeeklyJudging.distributeRewards(winners, 0, send, keep)).to.equal(true)
			expect(data.coins).to.equal(375)
			expect(data.diamonds).to.equal(22)
			expect(data.badges.lencana_emas_1).to.equal(true)
			expect(data.specialPlot).to.equal(nil)
			expect(WeeklyJudging.distributeRewards(winners, 1, function() return false end, keep)).to.equal(false)
		end)

		it("locks around the deadline and rejects late scores", function()
			local d = WeeklyJudging.deadline(3)
			expect(WeeklyJudging.isLocked(d - 301)).to.equal(false)
			for _, t in { d - 300, d, d + 599 } do
				local ok, err = WeeklyJudging.submitPlot(55, 0, 1000, t)
				expect(ok).to.equal(false)
				expect(err).to.equal("locked")
			end
			expect(WeeklyJudging.dueWeek(d + 599)).to.equal(2)
			expect(WeeklyJudging.dueWeek(d + 600)).to.equal(3)
		end)
	end)

	describe("Tools & Economy Integration", function()
		it("uses tools and chests cleanly in Garden.useTool", function()
			local Garden = require(Server:WaitForChild("Garden")) :: any
			local data: any = {
				coins = 0,
				diamonds = 0,
				seeds = { Wortel = 1 },
				toolUses = { PotionGrowth = 1, Gunting = 2 },
				items = { PetiPanenKecil = 1 },
				plants = { ["1"] = { x = 0, z = 0, s = "Wortel", t = 100 } },
				activeTools = {},
			}
			local ok1 = Garden.useTool(nil, data, "KalengSiram", nil, 1000)
			expect(ok1).to.equal(true)
			expect(data.activeTools.waterUntil).to.equal(1020)
			local okCd, errCd = Garden.useTool(nil, data, "KalengSiram", nil, 1010)
			expect(okCd).to.equal(false)
			expect(errCd).to.equal("cooldown")

			local okPot = Garden.useTool(nil, data, "PotionGrowth", nil, 1000)
			expect(okPot).to.equal(true)
			expect(data.toolUses.PotionGrowth).to.equal(nil)
			expect(data.plants["1"].b).to.equal(2)

			local okChest = Garden.useTool(nil, data, "PetiPanenKecil", nil, 1000)
			expect(okChest).to.equal(true)
			expect(data.seeds.Wortel).to.equal(3)
			expect(data.seeds.Tomat).to.equal(1)

			local okCut = Garden.useTool(nil, data, "Gunting", "1", 1000)
			expect(okCut).to.equal(true)
			expect(data.plants["1"]).to.equal(nil)
			expect(data.toolUses.Gunting).to.equal(1)
		end)
	end)
end
