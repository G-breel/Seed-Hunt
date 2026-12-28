--!strict
-- imports/draft/ServerFull.luau
-- Penanganan server penuh: kirim pesan lalu teleport ke server lain via MemoryStore / ReserveServer fallback.

local MemoryStoreService = game:GetService("MemoryStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")

export type OpenServerInfo = {
	jobId: string?,
	accessCode: string?,
	playerCount: number,
	maxPlayers: number,
}

local ServerFull = {}

ServerFull.SERVER_MAP_NAME = "SeedHunt_OpenServers"
ServerFull.ENTRY_TTL_SECONDS = 45
ServerFull.FULL_MESSAGE = "Server penuh! Memindahkanmu ke kebun yang tersedia..."

local serverMap = if RunService:IsServer() then MemoryStoreService:GetSortedMap(ServerFull.SERVER_MAP_NAME) else nil

-- Daftarkan kapasitas server ini secara berkala ke MemoryStore agar findOpenServer() dapat menemukannya.
function ServerFull.publishCapacity(playerCount: number?): boolean
	if not serverMap or game.JobId == "" then
		return false
	end
	local count = if typeof(playerCount) == "number" then playerCount else #Players:GetPlayers()
	local maxP = math.max(1, Players.MaxPlayers)
	if count >= maxP then
		pcall(function()
			serverMap:RemoveAsync(game.JobId)
		end)
		return true
	end
	local ok = pcall(function()
		serverMap:SetAsync(game.JobId, {
			jobId = game.JobId,
			playerCount = count,
			maxPlayers = maxP,
			updatedAt = os.time(),
		}, ServerFull.ENTRY_TTL_SECONDS, count)
	end)
	return ok
end

function ServerFull.findOpenServer(): OpenServerInfo?
	if not serverMap then
		return nil
	end
	local ok, entries = pcall(function()
		return serverMap:GetRangeAsync(Enum.SortDirection.Ascending, 25)
	end)
	if ok and typeof(entries) == "table" then
		for _, item in entries do
			local val = item.value
			if typeof(val) == "table"
				and typeof(val.jobId) == "string"
				and val.jobId ~= ""
				and val.jobId ~= game.JobId
				and typeof(val.playerCount) == "number"
				and typeof(val.maxPlayers) == "number"
				and val.playerCount < val.maxPlayers
			then
				return {
					jobId = val.jobId,
					playerCount = val.playerCount,
					maxPlayers = val.maxPlayers,
				}
			end
		end
	end

	-- Fallback ke ReserveServer jika tidak ada server publik longgar yang terdaftar.
	local okReserve, accessCode = pcall(function()
		return TeleportService:ReserveServer(game.PlaceId)
	end)
	if okReserve and typeof(accessCode) == "string" and accessCode ~= "" then
		return {
			accessCode = accessCode,
			playerCount = 0,
			maxPlayers = math.max(1, Players.MaxPlayers),
		}
	end
	return nil
end

local function notifyPlayer(player: Player): ()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local stateEvent = remotes and remotes:FindFirstChild("State")
	if stateEvent and stateEvent:IsA("RemoteEvent") then
		pcall(function()
			stateEvent:FireClient(player, nil, "serverFull")
		end)
	end
	player:SetAttribute("serverFullNotice", ServerFull.FULL_MESSAGE)
end

function ServerFull.redirectFullServer(player: Player): boolean
	if not player or not player.Parent then
		return false
	end
	notifyPlayer(player)

	local target = ServerFull.findOpenServer()
	local options = Instance.new("TeleportOptions")
	if target and target.jobId then
		options.ServerInstanceId = target.jobId
	elseif target and target.accessCode then
		options.ReservedServerAccessCode = target.accessCode
	end

	local ok, err = pcall(function()
		TeleportService:TeleportAsync(game.PlaceId, { player }, options)
	end)
	if not ok then
		warn("[ServerFull] TeleportAsync gagal:", err)
		if player.Parent then
			player:Kick(ServerFull.FULL_MESSAGE)
		end
		return false
	end

	task.delay(8, function()
		if player.Parent then
			player:Kick(ServerFull.FULL_MESSAGE)
		end
	end)
	return true
end

do
	assert(typeof(ServerFull.findOpenServer) == "function", "findOpenServer missing")
	assert(typeof(ServerFull.redirectFullServer) == "function", "redirectFullServer missing")
	assert(ServerFull.ENTRY_TTL_SECONDS > 0, "Invalid TTL")
end

return ServerFull
