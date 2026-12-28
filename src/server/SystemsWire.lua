--!strict
-- ServerScriptService.SeedHunt.SystemsWire
-- Menghubungkan RemoteRegistry + Fase 1-4 server modules lewat Remotes.wrapExisting (rate-limited & data-validated).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local RemoteRegistry = require(Shared:WaitForChild("RemoteRegistry")) :: any
local CompetitionScoring = require(Shared:WaitForChild("CompetitionScoring")) :: any
local EventSystem = require(Shared:WaitForChild("EventSystem")) :: any
local AchievementsConfig = require(Shared:WaitForChild("AchievementsConfig")) :: any

local Data = require(script.Parent.Data)
local Garden = require(script.Parent.Garden)
local Remotes = require(script.Parent.Remotes)
local LiveConfig = require(script.Parent.LiveConfig)
local Onboarding = require(script.Parent.Onboarding)
local SeedShop = require(script.Parent.SeedShop)
local ToolShop = require(script.Parent.ToolShop)
local SafetyNet = require(script.Parent.SafetyNet)
local PolicyCheck = require(script.Parent.PolicyCheck)
local DiamondEconomy = require(script.Parent.DiamondEconomy)
local TradeSystem = require(script.Parent.TradeSystem)
local WeatherSystem = require(script.Parent.WeatherSystem)
local LeaderboardStore = require(script.Parent.LeaderboardStore)
local WeeklyJudging = require(script.Parent.WeeklyJudging)
local GamePassHandler = require(script.Parent.GamePassHandler)
local LoginStreak = require(script.Parent.LoginStreak)
local DailyQuests = require(script.Parent.DailyQuests)
local CodeRedeemSystem = require(script.Parent.CodeRedeemSystem)
local AnalyticsLogger = require(script.Parent.AnalyticsLogger)
local GiftingSystem = require(script.Parent.GiftingSystem)
local ReportBlock = require(script.Parent.ReportBlock)

local SystemsWire = {}

local SUBMIT_COOLDOWN = 5
local lastSubmit: { [Player]: number } = {}

-- Modul hadiah sudah menambah saldo sendiri; di sini hanya dicatat ke analytics.
local function logReward(player: Player, data: any, coins: number, diamonds: number, source: string)
	AnalyticsLogger.logEconomy(player, "Source", "Coins", coins, data.coins, source)
	AnalyticsLogger.logEconomy(player, "Source", "Diamonds", diamonds, data.diamonds, source)
end

local function wrap(name: string, fn: (Player, any, ...any) -> ...any)
	local rf = RemoteRegistry.getRemote(name)
	if rf and rf:IsA("RemoteFunction") then
		Remotes.wrapExisting(rf, fn)
	end
end

-- Gift tertunda disimpan di data.pendingGifts (persisten); antrean memori GiftingSystem hanya dikuras.
function SystemsWire.claimGifts(player: Player, data: any): { any }
	GiftingSystem.claimGifts(player.UserId, {})
	local gifts = data.pendingGifts or {}
	data.pendingGifts = {}
	data.items = data.items or {}
	for _, g in gifts do
		data.items[g.itemId] = (data.items[g.itemId] or 0) + g.quantity
	end
	if #gifts > 0 then
		Remotes.push(player)
	end
	return gifts
end

-- Muat daftar blokir persisten ke ReportBlock saat join.
function SystemsWire.loadBlocks(player: Player, data: any)
	for key in data.blockedUsers or {} do
		local id = tonumber(key)
		if id then ReportBlock.blockPlayer(player.UserId, id) end
	end
end

function SystemsWire.init(): ()
	RemoteRegistry.setupRemotes()

	GiftingSystem.setNotifier(function(receiverId, gift)
		local rp = Players:GetPlayerByUserId(receiverId)
		local rd = if rp then Data.get(rp) else nil
		if not rd then return end
		rd.pendingGifts = rd.pendingGifts or {}
		table.insert(rd.pendingGifts, gift)
		local ev = RemoteRegistry.getRemote("GiftNotification")
		if ev and ev:IsA("RemoteEvent") then
			ev:FireClient(rp :: Player, { senderName = gift.senderName, itemId = gift.itemId, quantity = gift.quantity })
		end
	end)

	wrap("SendGift", function(player, data, targetUserId: any, itemId: any, qty: any)
		if not Remotes.isInt(targetUserId, 1, 2 ^ 53) or typeof(itemId) ~= "string" or #itemId > 50 then return false, "bad" end
		if not Remotes.isInt(qty or 1, 1, 99) then return false, "bad" end
		local n: number = qty or 1
		local target = Players:GetPlayerByUserId(targetUserId)
		local tdata = if target then Data.get(target) else nil
		if not target or not tdata then return false, "offline" end
		if ReportBlock.isBlocked(targetUserId, player.UserId) then return false, "blocked" end
		if #(tdata.pendingGifts or {}) >= GiftingSystem.MAX_PENDING_GIFTS then return false, "receiver_inbox_full" end
		if (data.items[itemId] or 0) < n then return false, "no_item" end
		data.items[itemId] -= n
		local ok, _, err = GiftingSystem.sendGift(player.UserId, player.DisplayName, targetUserId, itemId, n)
		if not ok then
			data.items[itemId] += n
			return false, err or "bad"
		end
		data.stats.gifts = (data.stats.gifts or 0) + 1
		Remotes.push(player)
		return true
	end)

	wrap("ClaimPendingGifts", function(player, data)
		return true, SystemsWire.claimGifts(player, data)
	end)

	wrap("ReportPlayer", function(player, _data, targetUserId: any, reason: any, detail: any)
		if not Remotes.isInt(targetUserId, 1, 2 ^ 53) or typeof(reason) ~= "string" then return false, "bad" end
		if detail ~= nil and (typeof(detail) ~= "string" or #detail > ReportBlock.MAX_REASON_LENGTH) then return false, "bad" end
		if not Players:GetPlayerByUserId(targetUserId) then return false, "offline" end
		return ReportBlock.reportPlayer(player.UserId, targetUserId, reason, detail)
	end)

	wrap("BlockPlayer", function(player, data, targetUserId: any, unblock: any)
		if not Remotes.isInt(targetUserId, 1, 2 ^ 53) then return false, "bad" end
		if unblock == true then
			ReportBlock.unblockPlayer(player.UserId, targetUserId, data)
			return true
		end
		if not Players:GetPlayerByUserId(targetUserId) then return false, "offline" end
		return ReportBlock.blockPlayer(player.UserId, targetUserId, data)
	end)

	-- Onboarding (Fase 1)
	Remotes.handle("AdvanceOnboarding", function(player, data, targetStep: any)
		if not Remotes.isInt(targetStep, 0, Onboarding.DONE_STEP) then
			return false, "bad"
		end
		local ok, step = Onboarding.advance(player, targetStep, data)
		if step >= Onboarding.DONE_STEP then
			data.tutorialDone = true
		end
		Remotes.push(player)
		return ok, step
	end)

	Remotes.handle("CompleteOnboarding", function(player, data)
		data.onboarding = Onboarding.DONE_STEP
		data.tutorial = 4
		data.tutorialDone = true
		Remotes.push(player)
		return true
	end)

	-- Fase 2: SeedShop, ToolShop, SafetyNet, PolicyCheck, DiamondEconomy
	wrap("GetSeedShopStock", function(_player, _data)
		return true, SeedShop.getStock(), SeedShop.restockTimer()
	end)

	wrap("BuySeed", function(player, data, seedName: any, qty: any)
		if typeof(seedName) ~= "string" then return false, "bad" end
		if not Remotes.isInt(qty or 1, 1, Config.MaxBuy) then return false, "bad" end
		local res = SeedShop.buySeed(player, seedName, data, qty or 1)
		if not res.success then return false, res.error or "bad" end
		DailyQuests.recordProgress(data, "buy_seed", qty or 1)
		Remotes.push(player)
		return true, res
	end)

	wrap("GetToolCatalog", function(_player, _data)
		return true, ToolShop.getTools()
	end)

	wrap("BuyTool", function(player, data, toolName: any)
		if typeof(toolName) ~= "string" then return false, "bad" end
		local res = ToolShop.buyTool(player, toolName, data)
		if not res.success then return false, res.error or "bad" end
		Remotes.push(player)
		return true, res
	end)

	wrap("UseTool", function(player, data, toolId: any, targetPlantId: any)
		if typeof(toolId) ~= "string" then return false, "bad" end
		local ok, err = Garden.useTool(player, data, toolId, targetPlantId)
		if not ok then return false, err or "bad" end
		Remotes.push(player)
		return true
	end)

	wrap("ClaimSafetyNetSeed", function(player, data)
		local ok, seedId = SafetyNet.grantFreeSeed(player, data)
		if not ok then return false, seedId or "not_eligible" end
		Remotes.push(player, "freeSeed")
		return true, seedId
	end)

	wrap("CanBuyRandomItem", function(player, _data)
		return PolicyCheck.canBuyRandomItem(player)
	end)

	wrap("SkipRestockDiamonds", function(player, data)
		local cost = DiamondEconomy.SinkCosts.skip_restock
		local ok, err = DiamondEconomy.spendDiamonds(player, data, cost, "skip_restock")
		if not ok then return false, err or "diamonds" end
		data.shopRoll = (data.shopRoll or 0) + 1
		data.bought = { w = Config.StockWindow(os.time()), r = data.shopRoll }
		Remotes.push(player)
		return true
	end)

	wrap("ClaimLoginStreak", function(player, data)
		local ok, reward, err = LoginStreak.claimReward(data)
		if not ok or not reward then return false, err or "bad" end
		logReward(player, data, reward.coins, reward.diamonds, "LoginStreak")
		Remotes.push(player)
		return true, reward
	end)

	wrap("ClaimDailyQuest", function(player, data, questId: any)
		if typeof(questId) ~= "string" then return false, "bad" end
		local ok, reward, bonus, err = DailyQuests.claimQuest(questId, data)
		if not ok or not reward then return false, err or "bad" end
		logReward(player, data, reward.coins, reward.gems, "DailyQuest")
		Remotes.push(player)
		return true, reward, bonus
	end)

	wrap("RedeemPromoCode", function(player, data, code: any)
		if typeof(code) ~= "string" then return false, "bad" end
		local res = CodeRedeemSystem.redeemCode(player, code, data)
		if res.success then
			Remotes.push(player)
		end
		return res.success, res
	end)

	wrap("ClaimAchievement", function(player, data, achId: any)
		if typeof(achId) ~= "string" then return false, "bad" end
		local ok, reward, err = AchievementsConfig.claimAchievement(data, achId)
		if not ok then return false, err or "bad" end
		logReward(player, data, reward.coins, reward.diamonds, "Achievement")
		Remotes.push(player)
		return true, reward
	end)

	-- Fase 3: Trade (dicek TradeEnabled) + WeatherChanged broadcast
	local function pushTradeUpdate(session: any)
		local ev = RemoteRegistry.getRemote("TradeUpdate")
		if not (ev and ev:IsA("RemoteEvent")) then return end
		local payload = {
			tradeId = session.id,
			state = session.state,
			partyA = { userId = session.partyA.userId, offers = session.partyA.offers, confirmed = session.partyA.confirmed },
			partyB = { userId = session.partyB.userId, offers = session.partyB.offers, confirmed = session.partyB.confirmed },
		}
		for _, uid in { session.partyA.userId, session.partyB.userId } do
			local p = Players:GetPlayerByUserId(uid)
			if p then ev:FireClient(p, payload) end
		end
	end

	wrap("ProposeTrade", function(player, data, targetUserId: any, itemKey: any, qty: any)
		if not LiveConfig.flag("TradeEnabled") then return false, "disabled" end
		if not Remotes.isInt(targetUserId, 1, 2 ^ 53) then return false, "bad" end
		local targetPlayer = Players:GetPlayerByUserId(targetUserId)
		local targetData = if targetPlayer then Data.get(targetPlayer) else nil
		if not targetPlayer or not targetData then return false, "offline" end
		local session, err = TradeSystem.createTrade(player.UserId, targetUserId, data, targetData)
		if not session then return false, err or "bad" end
		if typeof(itemKey) == "string" and itemKey ~= "" then
			TradeSystem.addItem(session.id, player.UserId, itemKey, tonumber(qty) or 1)
		end
		pushTradeUpdate(session)
		return true, session.id
	end)

	wrap("AddTradeItem", function(player, _data, tradeId: any, itemKey: any, qty: any)
		if not LiveConfig.flag("TradeEnabled") then return false, "disabled" end
		if typeof(tradeId) ~= "string" or typeof(itemKey) ~= "string" or itemKey == "" then return false, "bad" end
		if not Remotes.isInt(qty or 1, 1, 99) then return false, "bad" end
		local okAdd, errAdd = TradeSystem.addItem(tradeId, player.UserId, itemKey, qty or 1)
		if not okAdd then return false, errAdd or "bad" end
		local session = TradeSystem.getTrade(tradeId)
		if session then pushTradeUpdate(session) end
		return true
	end)

	wrap("ConfirmTrade", function(player, _data, tradeId: any)
		if not LiveConfig.flag("TradeEnabled") then return false, "disabled" end
		if typeof(tradeId) ~= "string" then return false, "bad" end
		local session = TradeSystem.getTrade(tradeId)
		local okC, errC = TradeSystem.confirm(tradeId, player.UserId)
		if not okC then return false, errC or "bad" end
		local okExec = TradeSystem.execute(tradeId)
		if session then pushTradeUpdate(session) end
		if okExec then
			for _, p in Players:GetPlayers() do
				Remotes.push(p)
			end
		end
		return true, okExec
	end)

	local cancelEv = RemoteRegistry.getRemote("CancelTrade")
	if cancelEv and cancelEv:IsA("RemoteEvent") then
		cancelEv.OnServerEvent:Connect(function(player: Player, tradeId: any)
			if typeof(tradeId) ~= "string" then return end
			local session = TradeSystem.getTrade(tradeId)
			TradeSystem.cancel(tradeId)
			if session then pushTradeUpdate(session) end
			TradeSystem.cleanupPlayer(player.UserId)
		end)
	end

	WeatherSystem.startServerLoop(function(eventName: string, payload: any)
		local remote = RemoteRegistry.getRemote(eventName)
		if remote and remote:IsA("RemoteEvent") then
			remote:FireAllClients(payload)
		end
	end)

	-- Fase 4: Kompetisi (petak spesial tanpa pengali berbayar) + Leaderboard
	wrap("GetLeaderboardTop", function(_player, _data, category: any, count: any)
		local cat = if typeof(category) == "string" then category else "Coin"
		local limit = if Remotes.isInt(count or 10, 1, 50) then (count or 10) else 10
		return true, LeaderboardStore.getTop(cat :: any, limit)
	end)

	Players.PlayerRemoving:Connect(function(player) lastSubmit[player] = nil end)
	Remotes.handle("SubmitSpecialPlot", function(player, data, harvestKey: any)
		if not LiveConfig.flag("CompetitionEnabled") then return false, "disabled" end
		if os.clock() - (lastSubmit[player] or -math.huge) < SUBMIT_COOLDOWN then return false, "cooldown" end
		local now = os.time()
		if WeeklyJudging.isLocked(now) then return false, "locked" end
		if typeof(harvestKey) ~= "string" or (data.harvest[harvestKey] or 0) < 1 then return false, "bad" end
		local seedId, muts, band = Config.ParseKey(harvestKey)
		local seed = Config.Seeds[seedId]
		if not seed then return false, "bad" end

		local _benefits = GamePassHandler.getCompetitionBenefits() -- selalu 1.0x (fair play)
		local mutMult = Config.Multiplier(muts, band)
		local score = CompetitionScoring.calculateScore({
			sellPrice = seed.sell,
			rarityMultiplier = 1.0,
			mutationMultiplier = mutMult,
		})
		local current = data.specialPlot
		if current and current.week == WeeklyJudging.weekIndex(now) and current.score >= score then return false, "lower" end
		lastSubmit[player] = os.clock() -- sebelum submitPlot, karena itu yield
		local total = data.totalCoinsEarned or data.coins or 0
		local okSub, err = WeeklyJudging.submitPlot(player.UserId, total, score, now)
		if not okSub then return false, err or "bad" end
		data.specialPlot = { harvestKey = harvestKey, score = score, submittedAt = now, week = WeeklyJudging.weekIndex(now) }
		Remotes.push(player)
		LeaderboardStore.updateScore(player, "Coin", total, true)
		return true, score
	end)
	WeeklyJudging.startScheduler()

	-- Event diskon: harga dihitung di SeedShop/ToolShop; client hanya diberi tahu saat berubah.
	local function eventState()
		local on = LiveConfig.flag("EventEnabled")
		return {
			eventName = if on then EventSystem.getCurrentEvent().eventName else "",
			discountPercent = if on then EventSystem.getDiscountPercent() else 0,
		}
	end
	-- Pemain yang baru masuk melewatkan broadcast, jadi ambil keadaan sekarang lewat sini.
	local getEv = RemoteRegistry.getRemote("GetEventState")
	if getEv and getEv:IsA("RemoteFunction") then
		getEv.OnServerInvoke = eventState
	end
	local cachedNames: { [number]: string } = {}
	local function updateWorldBoard()
		local map = workspace:FindFirstChild("Map")
		local komp = map and map:FindFirstChild("Kompetisi")
		local papan = komp and komp:FindFirstChild("PapanRanking")
		local face = papan and papan:FindFirstChild("BoardFace")
		local gui = face and face:FindFirstChild("RankingGui")
		local root = gui and gui:FindFirstChild("Root")
		if not root then return end
		local top = LeaderboardStore.getTop("Coin", 5)
		for i = 1, 5 do
			local row = root:FindFirstChild("Row" .. i)
			if row and row:IsA("TextLabel") then
				local entry = top[i]
				if entry then
					local uid = entry.userId
					if not cachedNames[uid] then
						local ok, n = pcall(Players.GetNameFromUserIdAsync, Players, uid)
						cachedNames[uid] = if ok and typeof(n) == "string" then n else ("#" .. tostring(uid))
					end
					row.Text = string.format("#%d  %s  -  %d", entry.rank, cachedNames[uid], entry.score)
				else
					row.Text = string.format("#%d  ---", i)
				end
			end
		end
	end

	task.spawn(function()
		local last = ""
		while true do
			local st = eventState()
			local ev = RemoteRegistry.getRemote("EventStateChanged")
			if last ~= st.eventName .. st.discountPercent and ev and ev:IsA("RemoteEvent") then
				last = st.eventName .. st.discountPercent
				ev:FireAllClients(st)
			end
			pcall(updateWorldBoard)
			task.wait(30)
		end
	end)
end

return SystemsWire
