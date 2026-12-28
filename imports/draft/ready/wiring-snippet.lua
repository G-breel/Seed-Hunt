--!strict
-- imports/draft/ready/wiring-snippet.lua
-- Snippet untuk disisipkan ke src/server/Main.server.lua setelah menyalin modul dari imports/draft/ready/ ke src/.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Shared modules baru (ReplicatedStorage.Shared)
local Shared = ReplicatedStorage:WaitForChild("Shared")
local MutationSystem = require(Shared:WaitForChild("MutationSystem"))
local CompetitionScoring = require(Shared:WaitForChild("CompetitionScoring"))
local ToolShopConfig = require(Shared:WaitForChild("ToolShopConfig"))
local AchievementsConfig = require(Shared:WaitForChild("AchievementsConfig"))
local RemoteRegistry = require(Shared:WaitForChild("RemoteRegistry"))
local AudioAssets = require(Shared:WaitForChild("AudioAssets"))
local BalanceSheet = require(Shared:WaitForChild("BalanceSheet"))
local EventSystem = require(Shared:WaitForChild("EventSystem"))

-- Server modules baru (ServerScriptService.SeedHunt)
local WeatherSystem = require(script.Parent.WeatherSystem)
local LoginStreak = require(script.Parent.LoginStreak)
local DailyQuests = require(script.Parent.DailyQuests)
local CodeRedeemSystem = require(script.Parent.CodeRedeemSystem)
local SeedShop = require(script.Parent.SeedShop)
local ToolShop = require(script.Parent.ToolShop)
local SafetyNet = require(script.Parent.SafetyNet)
local ReceiptHandler = require(script.Parent.ReceiptHandler)
local PolicyCheck = require(script.Parent.PolicyCheck)
local DiamondEconomy = require(script.Parent.DiamondEconomy)
local TradeSystem = require(script.Parent.TradeSystem)
local LeaderboardStore = require(script.Parent.LeaderboardStore)
local WeeklyJudging = require(script.Parent.WeeklyJudging)
local GamePassHandler = require(script.Parent.GamePassHandler)
local GiftingSystem = require(script.Parent.GiftingSystem)
local ChatSetup = require(script.Parent.ChatSetup)
local ReportBlock = require(script.Parent.ReportBlock)
local AnalyticsLogger = require(script.Parent.AnalyticsLogger)
local ForestMatchmaking = require(script.Parent.ForestMatchmaking)
local WildSeeds = require(script.Parent.WildSeeds)
local CombatSystem = require(script.Parent.CombatSystem)
local PvPSystem = require(script.Parent.PvPSystem)
local ServerValidation = require(script.Parent.ServerValidation)

-- Silence unused warnings for config/on-demand modules before Remote handlers are wired.
local _ = {
	MutationSystem,
	CompetitionScoring,
	ToolShopConfig,
	AchievementsConfig,
	AudioAssets,
	BalanceSheet,
	EventSystem,
	LoginStreak,
	DailyQuests,
	CodeRedeemSystem,
	SeedShop,
	ToolShop,
	DiamondEconomy,
	TradeSystem,
	LeaderboardStore,
	WeeklyJudging,
	GiftingSystem,
	ReportBlock,
	WildSeeds,
	CombatSystem,
	PvPSystem,
}

-- 1) Inisialisasi startup server (panggil sekali di Main.server.lua)
RemoteRegistry.setupRemotes()
AnalyticsLogger.bindErrorListener()
ChatSetup.setupChat()

-- Hubungkan ProcessReceipt ke resolver Data.get(player) saat Fase 2/6 aktif:
-- local Data = require(script.Parent.Data)
-- ReceiptHandler.setProfileResolver(function(userId: number)
-- 	local player = Players:GetPlayerByUserId(userId)
-- 	return if player then Data.get(player) :: any else nil
-- end)
ReceiptHandler.bind()

-- Opsional: aktifkan loop cuaca server (mengirim WeatherChanged via RemoteRegistry)
-- WeatherSystem.startServerLoop(function(eventName: string, payload: any)
-- 	local remote = RemoteRegistry.getRemote(eventName)
-- 	if remote and remote:IsA("RemoteEvent") then
-- 		remote:FireAllClients(payload)
-- 	end
-- end)

-- 2) Cleanup per pemain (panggil di dalam onLeave(player) sebelum Data.release(player))
local function cleanupExtendedModules(player: Player): ()
	PolicyCheck.clearCache(player)
	GamePassHandler.clearCache(player)
	ServerValidation.clearPlayer(player.UserId)
	ForestMatchmaking.leaveQueue(player.UserId)
	SafetyNet.clearSession(player)
end
local _cleanup = cleanupExtendedModules
local _playersRef = Players
local _weatherRef = WeatherSystem
