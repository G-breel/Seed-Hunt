--!strict
-- DIFF (AG-R1 Fix #6 & #7):
-- 1) cmdReset: ikut mereset field skema v3 (loginStreak, lastLogin, items, pending, purchases).
-- 2) cmdBan: cek findOnline(targetName, admin) lebih dulu sebelum resolveUserId() agar target online / Studio Test tidak salah resolve.
-- ServerScriptService.SeedHunt.Admin: perintah /adm untuk admin game.
-- Berdasarkan draft AG, diintegrasikan oleh Claude Code.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Data = require(script.Parent.Data)
local Remotes = require(script.Parent.Remotes)

local Admin = {}

local ALLOWLIST: { [number]: boolean } = {
	-- Isi UserId pemilik/admin game di sini
}

local MAX_AMOUNT = 10_000_000
local RATE_WINDOW = 5
local RATE_MAX = 5

local rateBuckets: { [number]: { start: number, count: number } } = {}

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local adminReply = remotesFolder:FindFirstChild("AdminReply") :: RemoteEvent?
if not adminReply then
	local ev = Instance.new("RemoteEvent")
	ev.Name = "AdminReply"
	ev.OnServerEvent:Connect(function() end)
	ev.Parent = remotesFolder
	adminReply = ev
end

local function reply(admin: Player, message: string)
	if adminReply and admin.Parent then
		(adminReply :: RemoteEvent):FireClient(admin, "[ADM] " .. message)
	end
	print(string.format("[Admin -> %s (%d)] %s", admin.Name, admin.UserId, message))
end

local function allowRate(userId: number): boolean
	local now = os.clock()
	local b = rateBuckets[userId]
	if not b or now - b.start >= RATE_WINDOW then
		b = { start = now, count = 0 }
		rateBuckets[userId] = b
	end
	b.count += 1
	return b.count <= RATE_MAX
end

local function findOnline(query: string, admin: Player): Player?
	if string.lower(query) == "me" then return admin end
	local uid = tonumber(query)
	if uid then return Players:GetPlayerByUserId(uid) end
	local lower = string.lower(query)
	for _, p in Players:GetPlayers() do
		if string.lower(p.Name) == lower or string.lower(p.DisplayName) == lower then return p end
	end
	return nil
end

local function resolveUserId(query: string): (number?, string?)
	local asNum = tonumber(query)
	if asNum and asNum > 0 and asNum % 1 == 0 then return asNum, tostring(asNum) end
	local ok, uid = pcall(Players.GetUserIdFromNameAsync, Players, query)
	if ok and typeof(uid) == "number" then return uid, query end
	return nil, nil
end

local function parseInt(raw: string?, min: number, max: number): number?
	local n = tonumber(raw)
	if typeof(n) ~= "number" or n ~= n or n % 1 ~= 0 or n < min or n > max then return nil end
	return n
end

local HELP = "Perintah: /adm give <player> <coins|diamonds|seeds> [seedId] <n> | reset <player> | ban <player> [alasan] | unban <player>"

local function cmdGive(admin: Player, args: { string })
	local targetName = args[2]
	local kind = args[3] and string.lower(args[3])
	if not targetName or not kind then reply(admin, "Format: /adm give <player> <coins|diamonds|seeds> [seedId] <n>"); return end
	local target = findOnline(targetName, admin)
	if not target then reply(admin, "Pemain tidak ditemukan: " .. targetName); return end
	local data = Data.get(target)
	if not data then reply(admin, "Data belum siap: " .. target.Name); return end

	if kind == "coins" or kind == "diamonds" then
		local amount = parseInt(args[4], 1, MAX_AMOUNT)
		if not amount then reply(admin, "Jumlah tidak valid (1.." .. MAX_AMOUNT .. ")"); return end
		data[kind] += amount
		Remotes.push(target)
		reply(admin, string.format("+%d %s ke %s", amount, kind, target.Name))
	elseif kind == "seeds" then
		local seedId = args[4]
		local amount = parseInt(args[5], 1, Config.MaxStacks)
		if not seedId or not Config.Seeds[seedId] then reply(admin, "Bibit tidak dikenal: " .. tostring(seedId)); return end
		if not amount then reply(admin, "Jumlah tidak valid"); return end
		local next = (data.seeds[seedId] or 0) + amount
		if next > Config.MaxStacks then reply(admin, "Melebihi batas stack"); return end
		data.seeds[seedId] = next
		Remotes.push(target)
		reply(admin, string.format("+%d bibit %s ke %s", amount, seedId, target.Name))
	else
		reply(admin, "Jenis: coins, diamonds, seeds")
	end
end

local function cmdReset(admin: Player, args: { string })
	local targetName = args[2]
	if not targetName then reply(admin, "Format: /adm reset <player>"); return end
	local target = findOnline(targetName, admin)
	if not target then reply(admin, "Pemain harus online: " .. targetName); return end
	local data = Data.get(target)
	if not data then reply(admin, "Data belum siap"); return end

	local startSeeds = {}
	for id, n in Config.StartSeeds do startSeeds[id] = n end
	data.coins = Config.StartCoins
	data.diamonds = 0
	data.seeds = startSeeds
	data.harvest = {}
	data.plants = {}
	data.nextPlant = 1
	data.capLevel = 0
	data.bought = { w = -1 }
	data.harvests = 0
	data.firstMut = false
	data.tutorial = 0
	data.items = {}
	data.pending = {}
	data.purchases = {}
	data.loginStreak = 0
	data.lastLogin = ""

	local lahanIdx = target:GetAttribute("lahan")
	if typeof(lahanIdx) == "number" then
		local lahan = workspace:FindFirstChild("Lahan" .. lahanIdx)
		local plantsFolder = lahan and lahan:FindFirstChild("Plants")
		if plantsFolder then plantsFolder:ClearAllChildren() end
	end
	Remotes.push(target)
	reply(admin, "Data direset: " .. target.Name)
end

local function cmdBan(admin: Player, args: { string })
	local targetName = args[2]
	if not targetName then reply(admin, "Format: /adm ban <player|userId> [alasan]"); return end
	local online = findOnline(targetName, admin)
	local uid: number?, label: string? = nil, nil
	if online then
		uid, label = online.UserId, online.Name
	else
		uid, label = resolveUserId(targetName)
	end
	if not uid then reply(admin, "Tidak ditemukan: " .. targetName); return end
	if ALLOWLIST[uid] then reply(admin, "Tidak bisa ban admin"); return end
	local reason = if #args >= 3 then table.concat(args, " ", 3) else "Pelanggaran aturan"
	if RunService:IsStudio() then
		local p = Players:GetPlayerByUserId(uid)
		if p then p:Kick("[Studio Ban] " .. reason) end
		reply(admin, string.format("[Studio] Ban %s (%d)", tostring(label), uid))
		return
	end
	local ok, err = pcall(function()
		Players:BanAsync({
			UserIds = { uid },
			Duration = -1,
			DisplayReason = reason,
			PrivateReason = string.format("Admin %s (%d): %s", admin.Name, admin.UserId, reason),
			ExcludeAltAccounts = false,
			ApplyToUniverse = true,
		})
	end)
	reply(admin, if ok then string.format("Ban: %s (%d)", tostring(label), uid) else "BanAsync gagal: " .. tostring(err))
end

local function cmdUnban(admin: Player, args: { string })
	local targetName = args[2]
	if not targetName then reply(admin, "Format: /adm unban <player|userId>"); return end
	local uid, label = resolveUserId(targetName)
	if not uid then reply(admin, "Tidak ditemukan: " .. targetName); return end
	if RunService:IsStudio() then
		reply(admin, string.format("[Studio] Unban %s (%d)", tostring(label), uid))
		return
	end
	local ok, err = pcall(function()
		Players:UnbanAsync({ UserIds = { uid }, ApplyToUniverse = true })
	end)
	reply(admin, if ok then string.format("Unban: %s (%d)", tostring(label), uid) else "UnbanAsync gagal: " .. tostring(err))
end

local initialized = false

function Admin.init()
	if initialized then return end
	initialized = true
	local function hook(player: Player)
		player.Chatted:Connect(function(msg)
			if not ALLOWLIST[player.UserId] then return end
			if string.sub(msg, 1, 5) ~= "/adm " and msg ~= "/adm" then return end
			if not allowRate(player.UserId) then reply(player, "Rate limit"); return end
			local args: { string } = {}
			for token in string.gmatch(string.sub(msg, 6), "%S+") do table.insert(args, token) end
			local cmd = args[1] and string.lower(args[1])
			if cmd == "give" then cmdGive(player, args)
			elseif cmd == "reset" then cmdReset(player, args)
			elseif cmd == "ban" then cmdBan(player, args)
			elseif cmd == "unban" then cmdUnban(player, args)
			else reply(player, HELP) end
		end)
	end
	Players.PlayerAdded:Connect(hook)
	Players.PlayerRemoving:Connect(function(p) rateBuckets[p.UserId] = nil end)
	for _, p in Players:GetPlayers() do hook(p) end
end

return Admin
