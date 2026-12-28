--!strict
-- DIFF (AG-R1 Fix #8): Panggil Garden.unbind(player) sebelum return jika Data.load(player) gagal / nil agar Lahan tidak tertahan.
-- ServerScriptService.SeedHunt.Main: masuk dan keluar pemain.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RemoteRegistry = require(Shared:WaitForChild("RemoteRegistry"))
RemoteRegistry.setupRemotes()

local Data = require(script.Parent.Data)
local Remotes = require(script.Parent.Remotes)
local Garden = require(script.Parent.Garden)
require(script.Parent.Shop)
require(script.Parent.Weather)
local Admin = require(script.Parent.Admin)
Admin.init()

local AnalyticsLogger = require(script.Parent.AnalyticsLogger)
local ChatSetup = require(script.Parent.ChatSetup)
local ReceiptHandler = require(script.Parent.ReceiptHandler)
local PolicyCheck = require(script.Parent.PolicyCheck)
local GamePassHandler = require(script.Parent.GamePassHandler)
local ServerValidation = require(script.Parent.ServerValidation)
local ForestMatchmaking = require(script.Parent.ForestMatchmaking)
local SafetyNet = require(script.Parent.SafetyNet)

local ServerFull = require(script.Parent.ServerFull)
local SystemsWire = require(script.Parent.SystemsWire)
local TradeSystem = require(script.Parent.TradeSystem)
local WeeklyJudging = require(script.Parent.WeeklyJudging)

AnalyticsLogger.bindErrorListener()
ChatSetup.setupChat()
SystemsWire.init()
ReceiptHandler.setProfileResolver(function(userId: number)
	local player = Players:GetPlayerByUserId(userId)
	return if player then Data.get(player) :: any else nil
end)
ReceiptHandler.bind()

task.spawn(function()
	while true do
		ServerFull.publishCapacity()
		task.wait(20)
	end
end)

local function onJoin(player: Player)
	if player:GetAttribute("lahan") then return end
	if not Garden.assign(player) then -- tidak boleh ada yield sebelum ini
		ServerFull.redirectFullServer(player)
		return
	end

	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local koin = Instance.new("IntValue")
	koin.Name = "Koin"
	koin.Parent = stats
	local diamond = Instance.new("IntValue")
	diamond.Name = "Diamond"
	diamond.Parent = stats
	stats.Parent = player

	local data = Data.load(player)
	if not data or not player.Parent then
		Garden.unbind(player)
		return
	end
	player:SetAttribute("onboardingStep", data.onboarding or 0)
	Data.onMessage(player, function(message, processed)
		if message.kind ~= "competition" then return end
		WeeklyJudging.claim(player, data, message)
		processed()
		Remotes.push(player)
	end)
	SystemsWire.loadBlocks(player, data)
	SystemsWire.claimGifts(player, data)
	koin.Value = data.coins
	diamond.Value = data.diamonds
	Garden.bind(player, data)
	Remotes.push(player)
	ServerFull.publishCapacity()
end

local function onLeave(player: Player)
	Garden.unbind(player)
	Remotes.forget(player)
	TradeSystem.cleanupPlayer(player.UserId)
	PolicyCheck.clearCache(player)
	GamePassHandler.clearCache(player)
	ServerValidation.clearPlayer(player.UserId)
	ForestMatchmaking.leaveQueue(player.UserId)
	SafetyNet.clearSession(player)
	Data.release(player)
	ServerFull.publishCapacity(#Players:GetPlayers() - 1)
end

Players.PlayerAdded:Connect(onJoin)
Players.PlayerRemoving:Connect(onLeave)
for _, player in Players:GetPlayers() do task.spawn(onJoin, player) end
