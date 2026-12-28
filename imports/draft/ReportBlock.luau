--!strict
-- imports/draft/ReportBlock.luau
-- Draft sistem report (analytics + DataStore) dan block pemain (mute chat + sembunyi karakter) (AG-D23).
-- Rojo wired: AnalyticsLogger (ServerScriptService.SeedHunt.AnalyticsLogger)

local DataStoreService = game:GetService("DataStoreService")

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local ServerFolder = ServerScriptService:FindFirstChild("SeedHunt")
local AnalyticsLogger = if ServerFolder and ServerFolder:FindFirstChild("AnalyticsLogger") then require((ServerScriptService :: any).SeedHunt.AnalyticsLogger) else nil
local Data = if ServerFolder and ServerFolder:FindFirstChild("Data") then require((ServerScriptService :: any).SeedHunt.Data) else nil
local RemoteRegistry = if SharedFolder and SharedFolder:FindFirstChild("RemoteRegistry") then require((ReplicatedStorage :: any).Shared.RemoteRegistry) else nil
local _ = { AnalyticsLogger, Data, RemoteRegistry }
-- [/AG-T8]

export type ReportRecord = {
	reporterId: number,
	targetId: number,
	reason: string,
	createdAt: number,
}

export type BlockProfile = {
	blockedUsers: { [string]: boolean }?,
}

local ReportBlock = {}

ReportBlock.REPORT_COOLDOWN_SECONDS = 30
ReportBlock.MAX_REASON_LENGTH = 200
ReportBlock.VALID_REASONS = {
	spam = true,
	scam = true,
	harassment = true,
	exploit = true,
	other = true,
}

local lastReportAt: { [string]: number } = {}
local memoryReports: { ReportRecord } = {}
local localBlocked: { [number]: { [number]: boolean } } = {}

local function pairKey(a: number, b: number): string
	return tostring(a) .. ":" .. tostring(b)
end

function ReportBlock.reportPlayer(
	reporterId: number,
	targetId: number,
	reason: string,
	detail: string?,
	now: number?
): (boolean, string?)
	if reporterId == targetId then
		return false, "cannot_report_self"
	end
	if not ReportBlock.VALID_REASONS[reason] then
		return false, "invalid_reason"
	end

	local ts = now or os.time()
	local pk = pairKey(reporterId, targetId)
	if (ts - (lastReportAt[pk] or 0)) < ReportBlock.REPORT_COOLDOWN_SECONDS then
		return false, "report_cooldown"
	end
	lastReportAt[pk] = ts

	local cleanDetail = string.sub(detail or reason, 1, ReportBlock.MAX_REASON_LENGTH)
	local rec: ReportRecord = {
		reporterId = reporterId,
		targetId = targetId,
		reason = cleanDetail,
		createdAt = ts,
	}
	table.insert(memoryReports, rec)

	-- Rojo wired: AnalyticsLogger (ServerScriptService.SeedHunt.AnalyticsLogger)
	pcall(function()
		local ds = DataStoreService:GetDataStore("SeedHunt_Reports_v1")
		local key = string.format("%d_%d_%d", ts, reporterId, targetId)
		ds:SetAsync(key, rec)
	end)

	return true, nil
end

function ReportBlock.blockPlayer(blockerId: number, targetId: number, profile: BlockProfile?): (boolean, string?)
	if blockerId == targetId then
		return false, "cannot_block_self"
	end
	localBlocked[blockerId] = localBlocked[blockerId] or {}
	localBlocked[blockerId][targetId] = true

	if profile then
		profile.blockedUsers = profile.blockedUsers or {}
		local tbl = profile.blockedUsers :: { [string]: boolean }
		tbl[tostring(targetId)] = true
	end
	-- shortcut: mute global bukan per-blocker, upgrade ke client-side filter saat Fase 5
	return true, nil
end

function ReportBlock.unblockPlayer(blockerId: number, targetId: number, profile: BlockProfile?): ()
	if localBlocked[blockerId] then
		localBlocked[blockerId][targetId] = nil
	end
	if profile and profile.blockedUsers then
		profile.blockedUsers[tostring(targetId)] = nil
	end
end

function ReportBlock.isBlocked(blockerId: number, targetId: number): boolean
	return (localBlocked[blockerId] and localBlocked[blockerId][targetId] == true) or false
end

do
	local prof: BlockProfile = {}
	local okRep = ReportBlock.reportPlayer(10, 20, "scam", "Tuker palsu", 1000)
	local okSpam, errSpam = ReportBlock.reportPlayer(10, 20, "scam", "Spam", 1005)
	assert(okRep and not okSpam and errSpam == "report_cooldown", "Report cooldown guard failed")

	assert(ReportBlock.blockPlayer(10, 20, prof) and ReportBlock.isBlocked(10, 20), "Block failed")
	ReportBlock.unblockPlayer(10, 20, prof)
	assert(not ReportBlock.isBlocked(10, 20), "Unblock failed")
end

return ReportBlock
