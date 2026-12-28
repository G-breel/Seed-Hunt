--!strict
-- DRAFT ModuleScript: ServerScriptService.SeedHunt.Admin
-- Dikerjakan oleh Antigravity (Tugas B di imports/tugas-berikutnya.md).
-- JANGAN taruh langsung sebelum direview Claude Code; integrasikan lewat Main.server.lua (`Admin.init()` atau `require`).
--
-- Catatan integrasi untuk Claude Code:
-- 1. Tambahkan field `AdminNotice` (RemoteEvent server->client) atau teruskan ke client TextChatService RBXSystem
--    supaya balasan `/adm ...` tampil di chat admin saja (`adminNotice:FireClient(admin, msg)`).
-- 2. Pada perintah `reset`, jika target sedang online dan punya tanaman di Workspace, panggil `Garden.unbind(target)` +
--    `Garden.bind(target, newData)` (atau ekspos `Garden.refresh(target)`) agar folder `Plants` dan UI ikut sinkron.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Data = require(script.Parent.Data)
local Remotes = require(script.Parent.Remotes)

local Admin = {}

-- Allowlist UserId admin yang boleh menjalankan perintah `/adm`.
local ALLOWLIST: { [number]: boolean } = {
	-- [12345678] = true, -- isi UserId pemilik/admin game
}

local MAX_AMOUNT = 10_000_000
local RATE_WINDOW = 5 -- detik
local RATE_MAX = 5 -- maks perintah per jendela waktu per admin

local rateBuckets: { [number]: { start: number, count: number } } = {}

-- RemoteEvent khusus balasan privat ke admin (server -> client saja).
local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local adminReply = remotesFolder:FindFirstChild("AdminReply") :: RemoteEvent?
if not adminReply then
	local ev = Instance.new("RemoteEvent")
	ev.Name = "AdminReply"
	ev.OnServerEvent:Connect(function() end) -- abaikan fire dari client
	ev.Parent = remotesFolder
	adminReply = ev
end

local function reply(admin: Player, message: string)
	if adminReply and admin.Parent then
		(adminReply :: RemoteEvent):FireClient(admin, "[ADM] " .. message)
	end
	-- Tetap log di server output untuk jejak audit.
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

local function findOnlinePlayer(query: string): Player?
	local lower = string.lower(query)
	if lower == "me" then
		return nil -- ditangani di caller
	end
	local uid = tonumber(query)
	if uid then
		return Players:GetPlayerByUserId(uid)
	end
	for _, p in Players:GetPlayers() do
		if string.lower(p.Name) == lower or string.lower(p.DisplayName) == lower then
			return p
		end
	end
	return nil
end

local function resolveUserId(query: string): (number?, string?)
	local online = findOnlinePlayer(query)
	if online then
		return online.UserId, online.Name
	end
	local asNum = tonumber(query)
	if asNum and asNum > 0 and asNum % 1 == 0 then
		return asNum, tostring(asNum)
	end
	local ok, uid = pcall(Players.GetUserIdFromNameAsync, Players, query)
	if ok and typeof(uid) == "number" then
		return uid, query
	end
	return nil, nil
end

local function parseInt(raw: string?, min: number, max: number): number?
	local n = tonumber(raw)
	if typeof(n) ~= "number" or n ~= n or n % 1 ~= 0 or n < min or n > max then
		return nil
	end
	return n
end

local function cmdGive(admin: Player, args: { string })
	-- Format:
	--   /adm give <player> coins <amount>
	--   /adm give <player> diamonds <amount>
	--   /adm give <player> seeds <seedId> <amount>
	local targetName = args[2]
	local kind = args[3] and string.lower(args[3])
	if not targetName or not kind then
		reply(admin, "Format: /adm give <player> <coins|diamonds|seeds> [seedId] <amount>")
		return
	end
	local target = if string.lower(targetName) == "me" then admin else findOnlinePlayer(targetName)
	if not target then
		reply(admin, "Pemain tidak ditemukan di server: " .. targetName)
		return
	end
	local data = Data.get(target)
	if not data then
		reply(admin, "Data pemain belum siap: " .. target.Name)
		return
	end

	if kind == "coins" or kind == "diamonds" then
		local amount = parseInt(args[4], 1, MAX_AMOUNT)
		if not amount then
			reply(admin, "Jumlah tidak valid (1.." .. MAX_AMOUNT .. ")")
			return
		end
		data[kind] += amount
		Remotes.push(target)
		reply(admin, string.format("Berhasil beri %d %s ke %s", amount, kind, target.Name))
	elseif kind == "seeds" then
		local seedId = args[4]
		local amount = parseInt(args[5], 1, Config.MaxStacks)
		if not seedId or not Config.Seeds[seedId] then
			reply(admin, "Bibit tidak dikenal: " .. tostring(seedId))
			return
		end
		if not amount then
			reply(admin, "Jumlah bibit tidak valid (1.." .. Config.MaxStacks .. ")")
			return
		end
		local nextCount = (data.seeds[seedId] or 0) + amount
		if nextCount > Config.MaxStacks then
			reply(admin, string.format("Melebihi batas stack (%d)", Config.MaxStacks))
			return
		end
		data.seeds[seedId] = nextCount
		Remotes.push(target)
		reply(admin, string.format("Berhasil beri %d bibit %s ke %s", amount, seedId, target.Name))
	else
		reply(admin, "Jenis tidak dikenal: " .. kind .. " (pakai coins, diamonds, atau seeds)")
	end
end

local function cmdReset(admin: Player, args: { string })
	-- Format: /adm reset <player>
	local targetName = args[2]
	if not targetName then
		reply(admin, "Format: /adm reset <player>")
		return
	end
	local target = if string.lower(targetName) == "me" then admin else findOnlinePlayer(targetName)
	if not target then
		reply(admin, "Pemain harus online di server untuk reset: " .. targetName)
		return
	end
	local data = Data.get(target)
	if not data then
		reply(admin, "Data pemain belum siap: " .. target.Name)
		return
	end

	local startSeeds = {}
	for id, n in Config.StartSeeds do
		startSeeds[id] = n
	end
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

	-- Bersihkan model replica di Workspace milik target (jika ada) agar sinkron.
	local lahanIdx = target:GetAttribute("lahan")
	if typeof(lahanIdx) == "number" then
		local lahan = workspace:FindFirstChild("Lahan" .. lahanIdx)
		local plantsFolder = lahan and lahan:FindFirstChild("Plants")
		if plantsFolder then
			plantsFolder:ClearAllChildren()
		end
	end
	Remotes.push(target)
	reply(admin, "Data direset ke awal untuk " .. target.Name)
end

local function cmdBan(admin: Player, args: { string })
	-- Format: /adm ban <player|userId> [alasan...]
	local targetName = args[2]
	if not targetName then
		reply(admin, "Format: /adm ban <player|userId> [alasan]")
		return
	end
	local uid, label = resolveUserId(targetName)
	if not uid then
		reply(admin, "UserId tidak ditemukan untuk: " .. targetName)
		return
	end
	if ALLOWLIST[uid] then
		reply(admin, "Tidak bisa ban sesama admin.")
		return
	end
	local reason = if #args >= 3 then table.concat(args, " ", 3) else "Pelanggaran aturan Seed Hunt"
	if RunService:IsStudio() then
		local p = Players:GetPlayerByUserId(uid)
		if p then
			p:Kick("[Studio Ban Test] " .. reason)
		end
		reply(admin, string.format("[Studio] Simulasi ban %s (%d): %s", tostring(label), uid, reason))
		return
	end
	local ok, err = pcall(function()
		Players:BanAsync({
			UserIds = { uid },
			Duration = -1, -- permanen
			DisplayReason = reason,
			PrivateReason = string.format("Banned by admin %s (%d): %s", admin.Name, admin.UserId, reason),
			ExcludeAltAccounts = false,
			ApplyToUniverse = true,
		})
	end)
	if ok then
		reply(admin, string.format("Ban sukses untuk %s (%d)", tostring(label), uid))
	else
		reply(admin, "BanAsync gagal: " .. tostring(err))
	end
end

local function cmdUnban(admin: Player, args: { string })
	-- Format: /adm unban <player|userId>
	local targetName = args[2]
	if not targetName then
		reply(admin, "Format: /adm unban <player|userId>")
		return
	end
	local uid, label = resolveUserId(targetName)
	if not uid then
		reply(admin, "UserId tidak ditemukan untuk: " .. targetName)
		return
	end
	if RunService:IsStudio() then
		reply(admin, string.format("[Studio] Simulasi unban %s (%d)", tostring(label), uid))
		return
	end
	local ok, err = pcall(function()
		Players:UnbanAsync({
			UserIds = { uid },
			ApplyToUniverse = true,
		})
	end)
	if ok then
		reply(admin, string.format("Unban sukses untuk %s (%d)", tostring(label), uid))
	else
		reply(admin, "UnbanAsync gagal: " .. tostring(err))
	end
end

local function handleChat(player: Player, message: string)
	if not ALLOWLIST[player.UserId] then
		return -- bukan admin: abaikan diam-diam tanpa respon
	end
	if string.sub(message, 1, 5) ~= "/adm " and message ~= "/adm" then
		return
	end
	if not allowRate(player.UserId) then
		reply(player, "Terlalu cepat (rate limit admin).")
		return
	end

	local raw = string.sub(message, 6)
	local args: { string } = {}
	for token in string.gmatch(raw, "%S+") do
		table.insert(args, token)
	end
	local cmd = args[1] and string.lower(args[1])
	if cmd == "give" then
		cmdGive(player, args)
	elseif cmd == "reset" then
		cmdReset(player, args)
	elseif cmd == "ban" then
		cmdBan(player, args)
	elseif cmd == "unban" then
		cmdUnban(player, args)
	else
		reply(adminHelp(player))
	end
end

function adminHelp(_: Player): string
	return "Perintah: /adm give <player> <coins|diamonds|seeds> [seedId] <n> | reset <player> | ban <player> [alasan] | unban <player>"
end

local initialized = false

function Admin.init()
	if initialized then
		return
	end
	initialized = true
	local function hook(player: Player)
		player.Chatted:Connect(function(msg)
			handleChat(player, msg)
		end)
	end
	Players.PlayerAdded:Connect(hook)
	Players.PlayerRemoving:Connect(function(player)
		rateBuckets[player.UserId] = nil
	end)
	for _, p in Players:GetPlayers() do
		hook(p)
	end
end

--[[ Client snippet (pasang di LocalScript client agar pesan AdminReply muncul di chat admin saja):
local TextChatService = game:GetService("TextChatService")
local AdminReply = game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("AdminReply") :: RemoteEvent
AdminReply.OnClientEvent:Connect(function(text: string)
	local sys = TextChatService:FindFirstChild("TextChannels") and TextChatService.TextChannels:FindFirstChild("RBXSystem")
	if sys and sys:IsA("TextChannel") then
		sys:DisplaySystemMessage(text)
	end
end)
]]

return Admin
