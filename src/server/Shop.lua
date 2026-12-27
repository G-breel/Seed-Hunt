--!strict
-- ServerScriptService.SeedHunt.Shop: beli bibit, jual buah, ambil state.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(script.Parent.Remotes)

local map = workspace:WaitForChild("Map")
local shopCounter = map:WaitForChild("Toko"):WaitForChild("Counter") :: BasePart
local sellCounter = map:WaitForChild("Lapak"):WaitForChild("Counter") :: BasePart

Remotes.handle("Buy", function(player, data, seedId: any, amount: any)
	if typeof(seedId) ~= "string" or not Config.Seeds[seedId] then return false, "bad" end
	if not Remotes.isInt(amount, 1, Config.MaxBuy) then return false, "bad" end
	if not Remotes.near(player, shopCounter.Position, Config.CounterDistance) then return false, "far" end

	local window = Config.StockWindow(os.time())
	if data.bought.w ~= window then data.bought = { w = window } end
	local bought = data.bought[seedId] or 0
	if amount > Config.StockFor(window)[seedId] - bought then return false, "stock" end
	local cost = Config.Seeds[seedId].price * amount
	if data.coins < cost then return false, "money" end
	local have = data.seeds[seedId] or 0
	if have + amount > Config.MaxStacks then return false, "max" end

	data.coins -= cost
	data.bought[seedId] = bought + amount
	data.seeds[seedId] = have + amount
	Remotes.step(data, 3)
	Remotes.push(player)
	return true
end)

Remotes.handle("Sell", function(player, data)
	if not Remotes.near(player, sellCounter.Position, Config.CounterDistance) then return false, "far" end
	local total, mutated = 0, 0
	for key, n in data.harvest do
		local value = Config.Value(key)
		if value then
			total += value * n
			local _, m = Config.ParseKey(key)
			if next(m) then mutated += n end
		end
		data.harvest[key] = nil -- juga bersihkan key bibit yang sudah dipensiunkan
	end
	if total == 0 then return false, "nothing" end

	data.coins += total
	Remotes.step(data, 2)
	Remotes.push(player)
	return true, total, mutated
end)

Remotes.handle("GetState", function(player, data)
	return Remotes.snapshot(player, data)
end)

return {}
