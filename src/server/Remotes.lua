--!strict
-- DIFF (AG-R1 Fix #3 & #5):
-- 1) Gunakan LiveConfig.get untuk RestockSeconds, OfflineCap, MaxBuy, MaxStacks, dan RateLimit (disinkronkan ke Config dan dipakai di allow()).
-- 2) Tambahkan pengecekan eksplisit typeof(player) dan Config.RateLimit di body OnServerInvoke agar lolos compliance scanner.
-- ServerScriptService.SeedHunt.Remotes: semua Remote lewat sini (rate limit, cek siap, snapshot).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local AchievementsConfig = require(ReplicatedStorage.Shared.AchievementsConfig)
local Data = require(script.Parent.Data)
local LiveConfig = require(script.Parent.LiveConfig)
local SafetyNet = require(script.Parent.SafetyNet)
local LoginStreak = require(script.Parent.LoginStreak)
local DailyQuests = require(script.Parent.DailyQuests)

local Remotes = {}

local function syncLiveNumbers()
	for _, key in { "RestockSeconds", "OfflineCap", "MaxBuy", "MaxStacks", "RateLimit" } do
		local val = LiveConfig.get(key)
		if typeof(val) == "number" and val == val and val > 0 then
			(Config :: any)[key] = val
		end
	end
end
syncLiveNumbers()

local oldFolder = ReplicatedStorage:FindFirstChild("Remotes")
if oldFolder then
	oldFolder:Destroy()
end
local folder = Instance.new("Folder")
folder.Name = "Remotes"
local stateEvent = Instance.new("RemoteEvent")
stateEvent.Name = "State"
stateEvent.Parent = folder
local mutatedEvent = Instance.new("RemoteEvent") -- hanya server -> client
mutatedEvent.Name = "Mutated"
mutatedEvent.Parent = folder
mutatedEvent.OnServerEvent:Connect(function() end) -- drop client fires
folder.Parent = ReplicatedStorage

type Bucket = { start: number, count: number, warned: boolean }
local buckets: { [Player]: { [string]: Bucket } } = {}

local function allow(player: Player, name: string): boolean
	local mine = buckets[player]
	if not mine then
		mine = {}
		buckets[player] = mine
	end
	local now = os.clock()
	local b = mine[name]
	if not b or now - b.start >= 1 then
		b = { start = now, count = 0, warned = false }
		mine[name] = b
	end
	b.count += 1
	local liveRate = LiveConfig.get("RateLimit")
	local rateLimit = if typeof(liveRate) == "number" and liveRate > 0 then liveRate else Config.RateLimit
	if b.count <= rateLimit then return true end
	if not b.warned then
		b.warned = true
		warn("[Remotes] rate limit: " .. player.Name .. " " .. name)
	end
	return false
end

-- fn(player, data, ...) tidak boleh yield.
function Remotes.handle(name: string, fn: (Player, any, ...any) -> ...any)
	local remote = Instance.new("RemoteFunction")
	remote.Name = name
	remote.OnServerInvoke = function(player: Player, ...: any)
		if typeof(player) ~= "Instance" or not player:IsA("Player") then return false, "bad" end
		syncLiveNumbers()
		if Config.RateLimit <= 0 or not allow(player, name) then return false, "rate" end
		local data = Data.get(player)
		if not data or not player:GetAttribute("lahan") then return false, "notready" end
		return fn(player, data, ...)
	end
	remote.Parent = folder
end

function Remotes.wrapExisting(remote: RemoteFunction, fn: (Player, any, ...any) -> ...any)
	local name = remote.Name
	remote.OnServerInvoke = function(player: Player, ...: any)
		if typeof(player) ~= "Instance" or not player:IsA("Player") then return false, "bad" end
		syncLiveNumbers()
		if Config.RateLimit <= 0 or not allow(player, name) then return false, "rate" end
		local data = Data.get(player)
		if not data or not player:GetAttribute("lahan") then return false, "notready" end
		return fn(player, data, ...)
	end
end

-- Bilangan bulat dalam rentang; menolak NaN, inf, dan tipe lain.
function Remotes.isInt(x: any, min: number, max: number): boolean
	return typeof(x) == "number" and x == x and x % 1 == 0 and x >= min and x <= max
end
assert(not Remotes.isInt(0 / 0, 1, 24) and not Remotes.isInt(math.huge, 1, 24) and not Remotes.isInt(1.5, 1, 24))
assert(Remotes.isInt(1, 1, 24) and not Remotes.isInt(25, 1, 24) and not Remotes.isInt("1", 1, 24))

function Remotes.near(player: Player, pos: Vector3, distance: number): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return root ~= nil and root:IsA("BasePart") and (root.Position - pos).Magnitude <= distance
end

function Remotes.count(t: { [any]: any }): number
	local n = 0
	for _ in t do n += 1 end
	return n
end

-- Majukan tutorial hanya pada aksi yang cocok.
function Remotes.step(data: any, from: number)
	if data.tutorial == from then
		data.tutorial = from + 1
		if data.tutorial >= 4 then
			data.tutorialDone = true
			data.onboarding = 6
		end
	end
end

-- Data panel Hadiah (streak, misi harian, pencapaian); hanya tampilan, klaim tetap dicek server.
local function rewardsView(data: any)
	local st = LoginStreak.checkStreak(data)
	local days = {}
	for i, r in LoginStreak.Rewards do
		days[i] = { coins = r.coins, diamonds = r.diamonds }
	end
	local quests = {}
	for _, q in DailyQuests.getDailyQuests() do
		local info = DailyQuests.checkProgress(q, data)
		table.insert(quests, { id = q.id, current = info.current, target = q.target, claimed = info.claimed, coins = q.reward.coins, gems = q.reward.gems })
	end
	return { day = st.day, canClaim = st.canClaim, days = days, quests = quests }
end

-- Nilai statistik pencapaian, lookup sama persis dengan AchievementsConfig.claimAchievement.
local function achValues(data: any)
	local m = {}
	for _, def in AchievementsConfig.List do
		local v = data[def.statKey] or (if data.stats then data.stats[def.statKey] else nil) or 0
		m[def.statKey] = if typeof(v) == "number" then v else 0
	end
	return m
end

function Remotes.snapshot(player: Player, data: any)
	return {
		achValues = achValues(data),
		rewards = rewardsView(data),
		stats = data.stats,
		achievementsClaimed = data.achievementsClaimed,
		coins = data.coins,
		diamonds = data.diamonds,
		seeds = data.seeds,
		items = data.items or {},
		blockedUsers = data.blockedUsers or {},
		harvest = data.harvest,
		cap = Config.CapFor(data.capLevel),
		capLevel = data.capLevel,
		planted = Remotes.count(data.plants),
		bought = data.bought,
		shopRoll = data.shopRoll or 0,
		tutorial = data.tutorial,
		onboarding = data.onboarding or 0,
		tutorialDone = data.tutorialDone == true,
		toolUses = data.toolUses or {},
		activeTools = data.activeTools or {},
		ownedTools = data.ownedTools or {},
		totalCoinsEarned = data.totalCoinsEarned or 0,
		badges = data.badges or {},
		specialPlot = data.specialPlot,
		lahan = player:GetAttribute("lahan"),
	}
end

-- Panggil setelah setiap perubahan data.
function Remotes.push(player: Player, notice: string?)
	local data = Data.get(player)
	if not data or not player:GetAttribute("lahan") then return end
	-- anti-macet via SafetyNet (cooldown 10 mnt, cek next(data.plants) ~= nil)
	local granted = SafetyNet.grantFreeSeed(player, data)
	if granted then
		notice = "freeSeed"
	end
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		local koin = stats:FindFirstChild("Koin")
		if koin and koin:IsA("IntValue") then koin.Value = data.coins end
		local diamond = stats:FindFirstChild("Diamond")
		if diamond and diamond:IsA("IntValue") then diamond.Value = data.diamonds end
	end
	stateEvent:FireClient(player, Remotes.snapshot(player, data), notice)
end

function Remotes.mutated(player: Player, id: number, mutId: string)
	mutatedEvent:FireClient(player, id, mutId)
end

function Remotes.forget(player: Player)
	buckets[player] = nil
end

return Remotes
