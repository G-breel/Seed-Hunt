--!strict
-- ServerScriptService.SeedHunt.Shop: beli bibit, jual buah, ambil state.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local EventSystem = require(ReplicatedStorage.Shared.EventSystem)
local DailyQuests = require(script.Parent.DailyQuests)
local LeaderboardStore = require(script.Parent.LeaderboardStore)
local LiveConfig = require(script.Parent.LiveConfig)
local Remotes = require(script.Parent.Remotes)

local map = workspace:WaitForChild("Map")
local shopCounter = map:WaitForChild("Toko"):WaitForChild("Counter") :: BasePart
local sellCounter = map:WaitForChild("Lapak"):WaitForChild("Counter") :: BasePart

Remotes.handle("Buy", function(player, data, seedId: any, amount: any)
	if typeof(seedId) ~= "string" or not Config.Seeds[seedId] then return false, "bad" end
	if not Remotes.isInt(amount, 1, Config.MaxBuy) then return false, "bad" end
	if not Remotes.near(player, shopCounter.Position, Config.CounterDistance) then return false, "far" end

	local window = Config.StockWindow(os.time())
	local roll = data.shopRoll or 0
	if data.bought.w ~= window or (data.bought.r or 0) ~= roll then
		data.bought = { w = window, r = roll }
	end
	local bought = data.bought[seedId] or 0
	if amount > Config.StockFor(window + roll)[seedId] - bought then return false, "stock" end
	local unitPrice = Config.Seeds[seedId].price
	if LiveConfig.flag("EventEnabled") then
		unitPrice = EventSystem.discountedPrice(unitPrice)
	end
	local cost = unitPrice * amount
	if data.coins < cost then return false, "money" end
	local have = data.seeds[seedId] or 0
	if have + amount > Config.MaxStacks then return false, "max" end

	data.coins -= cost
	data.bought[seedId] = bought + amount
	data.seeds[seedId] = have + amount
	DailyQuests.recordProgress(data, "buy_seed", amount)
	Remotes.step(data, 3)
	Remotes.push(player)
	return true
end)

Remotes.handle("Sell", function(player, data)
	if not Remotes.near(player, sellCounter.Position, Config.CounterDistance) then return false, "far" end
	local total, mutated, sold = 0, 0, 0
	for key, n in data.harvest do
		local value = Config.Value(key)
		if value then
			total += value * n
			sold += n
			local _, m = Config.ParseKey(key)
			if next(m) then mutated += n end
		end
		data.harvest[key] = nil -- juga bersihkan key bibit yang sudah dipensiunkan
	end
	if total == 0 then return false, "nothing" end

	data.coins += total
	data.totalCoinsEarned += total
	DailyQuests.recordProgress(data, "sell", sold)
	task.spawn(LeaderboardStore.updateScore, player, "Coin", data.totalCoinsEarned, false)
	Remotes.step(data, 2)
	Remotes.push(player)
	return true, total, mutated
end)

Remotes.handle("GetState", function(player, data)
	return Remotes.snapshot(player, data)
end)

return {}
