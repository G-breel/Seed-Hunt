--!strict
-- ServerScriptService.SeedHunt.Garden: lahan pemain, tanam, panen, upgrade kapasitas.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local MutationSystem = require(ReplicatedStorage.Shared.MutationSystem)
local Soil = require(ReplicatedStorage.Shared.Soil)
local ToolShopConfig = require(ReplicatedStorage.Shared.ToolShopConfig)
local DailyQuests = require(script.Parent.DailyQuests)
local Data = require(script.Parent.Data)
local Remotes = require(script.Parent.Remotes)
local WeatherSystem = require(script.Parent.WeatherSystem)

local Garden = {}

local lahans: { any } = {}
for i = 1, Config.LahanCount do
	local model: any = workspace:WaitForChild("Lahan" .. i)
	model:WaitForChild("Base")
	model:WaitForChild("Soil")
	model:WaitForChild("Spawn")
	model:WaitForChild("Sign"):WaitForChild("SignGui"):WaitForChild("Label")
	if not model:FindFirstChild("Plants") then
		local folder = Instance.new("Folder")
		folder.Name = "Plants"
		folder.Parent = model
	end
	lahans[i] = model
end

-- Data tanaman Base-local, jadi semua lahan harus punya tanah yang sama persis.
local rects, top = Soil.rects(lahans[1])
for _, model in lahans do
	local other, otherTop = Soil.rects(model)
	assert(#other == #rects and math.abs(otherTop - top) <= 0.01, "Soil beda: " .. model.Name)
	for i, a in rects do
		local b = other[i]
		assert(math.abs(a.cx - b.cx) <= 0.01 and math.abs(a.cz - b.cz) <= 0.01
			and math.abs(a.hx - b.hx) <= 0.01 and math.abs(a.hz - b.hz) <= 0.01, "Soil beda: " .. model.Name)
	end
end

local owned: { [Player]: any } = {}
local rng = Random.new()

-- Berat relatif sama untuk semua bibit: 1% raksasa, 6% besar.
local function rollWeight(rng: Random): number
	local r = rng:NextNumber()
	local w = if r < 0.01 then rng:NextNumber(2.5, 3.5) elseif r < 0.07 then rng:NextNumber(1.5, 2.4) else rng:NextNumber(0.8, 1.2)
	return math.floor(w * 100 + 0.5) / 100
end
do
	local seeded, sum = Random.new(1), 0
	for _ = 1, 100000 do
		sum += Config.BandFactor[Config.Band(rollWeight(seeded))]
	end
	assert(math.abs(sum / 100000 - 1.05) <= 0.02, "rata-rata BandFactor salah")
end

local function effectiveGrow(entry: any): number
	local mult = if typeof(entry.b) == "number" and entry.b > 1 then entry.b else 1
	return math.max(5, math.floor(Config.Seeds[entry.s].grow / mult))
end

local function addReplica(model: any, key: string, entry: any)
	local plant = Instance.new("Folder")
	plant.Name = key
	plant:SetAttribute("s", entry.s)
	plant:SetAttribute("t", entry.t)
	plant:SetAttribute("g", effectiveGrow(entry))
	plant:SetAttribute("x", entry.x)
	plant:SetAttribute("z", entry.z)
	plant:SetAttribute("m", Config.MutKey(entry.m))
	plant:SetAttribute("w", entry.w or 1)
	plant.Parent = model.Plants
end

local function setFree(model: any)
	model:SetAttribute("owner", 0)
	model.Sign.SignGui.Label.Text = "Kosong"
	model.Plants:ClearAllChildren()
end

for _, model in lahans do setFree(model) end

local function toSpawn(player: Player, model: any, character: Model)
	if not character:WaitForChild("HumanoidRootPart", 10) then return end
	if not player.Parent then return end
	if not character:IsDescendantOf(workspace) then
		local t = os.clock()
		repeat task.wait() until character:IsDescendantOf(workspace) or not player.Parent or os.clock() - t > 10
		if not character:IsDescendantOf(workspace) then return end
	end
	task.wait() -- biarkan penempatan bawaan Roblox selesai dulu
	if model:GetAttribute("owner") == player.UserId and character.Parent then
		character:PivotTo(model.Spawn.CFrame + Vector3.new(0, 3, 0))
	end
end

-- Sinkron (tanpa yield). nil = semua lahan terisi.
function Garden.assign(player: Player): number?
	for i, model in lahans do
		if model:GetAttribute("owner") == 0 then
			owned[player] = model
			model:SetAttribute("owner", player.UserId)
			model.Sign.SignGui.Label.Text = "Kebun " .. player.DisplayName
			player:SetAttribute("lahan", i)
			player.CharacterAdded:Connect(function(character)
				if owned[player] == model then toSpawn(player, model, character) end
			end)
			if player.Character then task.spawn(toSpawn, player, model, player.Character) end
			return i
		end
	end
	return nil
end

function Garden.bind(player: Player, data: any)
	local model = owned[player]
	if not model then return end
	local off = os.time() - data.lastSeen
	local skipped = if data.lastSeen > 0 and off > Config.OfflineCap then off - Config.OfflineCap else 0
	for k, entry in data.plants do
		if not Config.Seeds[entry.s] then
			data.plants[k] = nil
		else
			entry.t += skipped
			addReplica(model, k, entry)
		end
	end
end

function Garden.unbind(player: Player)
	local model = owned[player]
	if not model then return end
	owned[player] = nil
	player:SetAttribute("lahan", nil)
	setFree(model)
end

-- Dipanggil Weather; hanya tanaman pemain online.
function Garden.weatherTick(mutId: string, p: number)
	for player, model in owned do
		local data = Data.get(player)
		if not data then continue end
		for key, entry in data.plants do
			if rng:NextNumber() < p and Config.AddMut(entry, mutId) then
				local replica = model.Plants:FindFirstChild(key)
				if replica then replica:SetAttribute("m", Config.MutKey(entry.m)) end
				Remotes.mutated(player, tonumber(key) :: number, mutId)
			end
		end
	end
end

local function isCoord(v: any): boolean
	return typeof(v) == "number" and v == v and math.abs(v) <= 100
end
assert(not isCoord(0 / 0) and not isCoord(math.huge) and not isCoord("1") and isCoord(-12.5))

local function activeGrowthMultiplier(data: any, now: number): number
	local tools = data.activeTools
	if typeof(tools) ~= "table" then return 1 end
	local fert = if (tools.fertilizerUntil or 0) > now then (tools.fertilizerMult or 1.2) else nil
	local potion = (tools.growthPotionUntil or 0) > now
	local sprinkler = if (tools.sprinklerUntil or 0) > now then 1.5 else nil
	local water = if (tools.waterUntil or 0) > now then 1.2 else nil
	local extra = if sprinkler and water then math.max(sprinkler, water) else (sprinkler or water)
	return ToolShopConfig.getHighestGrowthMultiplier(fert, potion, extra)
end

local function activeLuckMultiplier(data: any, now: number): number
	local tools = data.activeTools
	if typeof(tools) == "table" and (tools.luckPotionUntil or 0) > now then
		return 2
	end
	return 1
end

local function applyBoostToExistingPlants(model: any?, data: any, mult: number)
	if mult <= 1 then return end
	local plantsFolder = if model then model:FindFirstChild("Plants") else nil
	for key, entry in data.plants do
		if Config.Seeds[entry.s] and (entry.b or 1) < mult then
			entry.b = mult
			if plantsFolder then
				local replica = plantsFolder:FindFirstChild(key)
				if replica then
					replica:SetAttribute("g", effectiveGrow(entry))
				end
			end
		end
	end
end

local function consumeToolOrItem(data: any, id: string): boolean
	if data.toolUses and (data.toolUses[id] or 0) > 0 then
		data.toolUses[id] -= 1
		if data.toolUses[id] <= 0 then data.toolUses[id] = nil end
		return true
	end
	if data.items and (data.items[id] or 0) > 0 then
		data.items[id] -= 1
		if data.items[id] <= 0 then data.items[id] = nil end
		return true
	end
	return false
end

function Garden.useTool(player: Player?, data: any, toolId: string, targetPlantId: any, nowOverride: number?): (boolean, string?)
	if typeof(toolId) ~= "string" then return false, "bad" end
	local now = nowOverride or os.time()
	data.activeTools = data.activeTools or {}
	local tools = data.activeTools
	local model = if player then owned[player] else nil

	if toolId == "KalengSiram" then
		if (tools.waterCooldownUntil or 0) > now then return false, "cooldown" end
		tools.waterUntil = now + 20
		tools.waterCooldownUntil = now + 30
		applyBoostToExistingPlants(model, data, activeGrowthMultiplier(data, now))
		return true, nil
	elseif toolId == "Sprinkler" then
		if not consumeToolOrItem(data, toolId) then return false, "no_item" end
		tools.sprinklerUntil = math.max(tools.sprinklerUntil or now, now) + 900
		applyBoostToExistingPlants(model, data, activeGrowthMultiplier(data, now))
		return true, nil
	elseif toolId == "PupukBiasa" or toolId == "PupukSuper" then
		if not consumeToolOrItem(data, toolId) then return false, "no_item" end
		local mult = if toolId == "PupukSuper" then 1.5 else 1.2
		tools.fertilizerUntil = math.max(tools.fertilizerUntil or now, now) + (if toolId == "PupukSuper" then 300 else 180)
		tools.fertilizerMult = math.max(tools.fertilizerMult or 1, mult)
		applyBoostToExistingPlants(model, data, activeGrowthMultiplier(data, now))
		return true, nil
	elseif toolId == "PotionGrowth" then
		if not consumeToolOrItem(data, toolId) then return false, "no_item" end
		tools.growthPotionUntil = math.max(tools.growthPotionUntil or now, now) + 300
		applyBoostToExistingPlants(model, data, activeGrowthMultiplier(data, now))
		return true, nil
	elseif toolId == "PotionLuck" then
		if not consumeToolOrItem(data, toolId) then return false, "no_item" end
		tools.luckPotionUntil = math.max(tools.luckPotionUntil or now, now) + 300
		return true, nil
	elseif toolId == "Gunting" then
		local removeKey: string? = nil
		if targetPlantId ~= nil and data.plants[tostring(targetPlantId)] then
			removeKey = tostring(targetPlantId)
		else
			-- Pilih tanaman terbaru yang belum matang (atau tanaman apa saja jika semua matang)
			local newestT = -1
			for k, e in data.plants do
				if e.t > newestT then
					newestT = e.t
					removeKey = k
				end
			end
		end
		if not removeKey then return false, "empty" end
		if not consumeToolOrItem(data, toolId) then return false, "no_item" end
		data.plants[removeKey] = nil
		if model then
			local replica = model.Plants:FindFirstChild(removeKey)
			if replica then replica:Destroy() end
		end
		return true, nil
	elseif toolId == "PetiPanenKecil" then
		if not consumeToolOrItem(data, toolId) then return false, "no_item" end
		data.seeds = data.seeds or {}
		data.seeds.Wortel = math.min(Config.MaxStacks, (data.seeds.Wortel or 0) + 2)
		data.seeds.Tomat = math.min(Config.MaxStacks, (data.seeds.Tomat or 0) + 1)
		return true, nil
	elseif toolId == "PetiPanenMingguan" then
		if not consumeToolOrItem(data, toolId) then return false, "no_item" end
		data.seeds = data.seeds or {}
		data.seeds.Wortel = math.min(Config.MaxStacks, (data.seeds.Wortel or 0) + 3)
		data.seeds.Tomat = math.min(Config.MaxStacks, (data.seeds.Tomat or 0) + 2)
		data.items = data.items or {}
		data.items.PotionGrowth = (data.items.PotionGrowth or 0) + 1
		return true, nil
	elseif toolId == "TelurHias" then
		if not consumeToolOrItem(data, toolId) then return false, "no_item" end
		data.coins += 25
		data.diamonds += 1
		return true, nil
	end
	return false, "unknown_tool"
end

Remotes.handle("Plant", function(player, data, x: any, z: any, seedId: any)
	if not isCoord(x) or not isCoord(z) then return false, "bad" end
	local px, pz = Soil.round(x), Soil.round(z)
	if typeof(seedId) ~= "string" or not Config.Seeds[seedId] then return false, "bad" end
	local have = data.seeds[seedId] or 0
	if have < 1 then return false, "noseed" end
	if Remotes.count(data.plants) >= Config.CapFor(data.capLevel) then return false, "cap" end
	local spot = Soil.check(rects, data.plants, px, pz)
	if spot then return false, spot end
	local model = owned[player]
	if not model then return false, "notready" end
	if not Remotes.near(player, Soil.world(model, top, px, pz), Config.UseDistance) then return false, "far" end

	local now = os.time()
	data.seeds[seedId] = if have > 1 then have - 1 else nil
	local key = tostring(data.nextPlant)
	data.nextPlant += 1
	local mult = activeGrowthMultiplier(data, now)
	local entry: any = { x = px, z = pz, s = seedId, t = now, w = rollWeight(rng), b = if mult > 1 then mult else nil }
	local weather = (WeatherSystem.Weathers :: any)[ReplicatedStorage:GetAttribute("weather") or ""]
	local luckMult = (if weather then weather.mutationMultiplier else 1) * activeLuckMultiplier(data, now)
	for _, mutId in MutationSystem.rollPlant(seedId, luckMult, rng) do
		Config.AddMut(entry, mutId)
	end
	data.plants[key] = entry
	addReplica(model, key, data.plants[key])
	data.stats.planted += 1
	DailyQuests.recordProgress(data, "plant", 1)
	Remotes.step(data, 0)
	Remotes.push(player)
	return true
end)

Remotes.handle("Harvest", function(player, data, id: any)
	if not Remotes.isInt(id, 1, 2 ^ 31) then return false, "bad" end
	local key = tostring(id)
	local entry = data.plants[key]
	if not entry then return false, "empty" end
	local seedId = entry.s
	if os.time() - entry.t < effectiveGrow(entry) then return false, "notripe" end
	local mutations = entry.m
	if not mutations and not data.firstMut and data.harvests >= 4 then mutations = { basah = true } end -- mutasi pertama dijamin
	local w = entry.w or 1
	local hkey = Config.HarvestKey(seedId, Config.MutKey(mutations), Config.Band(w))
	local have = data.harvest[hkey] or 0
	if have >= Config.MaxStacks or (have == 0 and Remotes.count(data.harvest) >= Config.MaxStacks) then return false, "max" end
	local model = owned[player]
	if not model then return false, "notready" end
	if not Remotes.near(player, Soil.world(model, top, entry.x, entry.z), Config.UseDistance) then return false, "far" end

	data.harvest[hkey] = have + 1
	if mutations then data.firstMut = true end
	data.plants[key] = nil
	data.harvests += 1
	local replica = model.Plants:FindFirstChild(key)
	if replica then replica:Destroy() end
	DailyQuests.recordProgress(data, "harvest", 1)
	Remotes.step(data, 1)
	Remotes.push(player)
	return true, hkey, w
end)

Remotes.handle("Upgrade", function(player, data)
	if data.capLevel >= Config.MaxCapLevel then return false, "max" end
	local cost = Config.CapCost(data.capLevel + 1)
	if data.coins < cost then return false, "money" end

	data.coins -= cost
	data.capLevel += 1
	Remotes.push(player)
	return true, Config.CapFor(data.capLevel)
end)

return Garden
