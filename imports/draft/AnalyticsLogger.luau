--!strict
-- imports/draft/AnalyticsLogger.luau
-- Draft wrapper AnalyticsService.LogEconomyEvent + ScriptContext.Error logging (AG-D24).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

local AnalyticsService = game:GetService("AnalyticsService")
local ScriptContext = game:GetService("ScriptContext")

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local RemoteRegistry = if SharedFolder and SharedFolder:FindFirstChild("RemoteRegistry") then require((ReplicatedStorage :: any).Shared.RemoteRegistry) else nil
local _ = { RemoteRegistry }
-- [/AG-T8]

export type CurrencyName = "Coins" | "Diamonds"
export type FlowDirection = "Source" | "Sink"

local AnalyticsLogger = {}

export type LoggedError = {
	scriptName: string,
	message: string,
	stack: string,
	timestamp: number,
}

local MAX_BUFFERED_ERRORS = 100
local errorBuffer: { LoggedError } = {}
local recentErrorTimestamps: { [string]: number } = {}
local errorBound = false

function AnalyticsLogger.logEconomy(
	player: Player?,
	flowType: FlowDirection,
	currency: CurrencyName,
	amount: number,
	endingBalance: number,
	transactionType: string,
	itemSku: string?
): boolean
	if not player or amount <= 0 then
		return false
	end

	local enumFlow = if flowType == "Source"
		then Enum.AnalyticsEconomyFlowType.Source
		else Enum.AnalyticsEconomyFlowType.Sink

	local ok = pcall(function()
		AnalyticsService:LogEconomyEvent(
			player,
			enumFlow,
			currency,
			math.floor(amount),
			math.max(0, math.floor(endingBalance)),
			transactionType,
			itemSku
		)
	end)
	return ok
end

function AnalyticsLogger.logError(scriptName: string, message: string, stack: string?, now: number?): boolean
	local ts = now or os.time()
	local sig = scriptName .. "|" .. string.sub(message, 1, 80)
	-- Rate limit error identik agar tidak membanjiri kuota event (1x per 15 detik per signature).
	if (ts - (recentErrorTimestamps[sig] or 0)) < 15 then
		return false
	end
	recentErrorTimestamps[sig] = ts

	if #errorBuffer >= MAX_BUFFERED_ERRORS then
		table.remove(errorBuffer, 1)
	end
	table.insert(errorBuffer, {
		scriptName = scriptName,
		message = message,
		stack = stack or "",
		timestamp = ts,
	})

	pcall(function()
		AnalyticsService:LogCustomEvent(nil :: any, "ServerScriptError", 1, {
			script = scriptName,
			message = string.sub(message, 1, 120),
		})
	end)
	return true
end

function AnalyticsLogger.bindErrorListener(): ()
	if errorBound then
		return
	end
	errorBound = true
	ScriptContext.Error:Connect(function(message, stackTrace, scriptInst)
		local name = if scriptInst then scriptInst:GetFullName() else "UnknownScript"
		AnalyticsLogger.logError(name, message, stackTrace)
	end)
end

function AnalyticsLogger.getRecentErrors(): { LoggedError }
	return table.clone(errorBuffer)
end

do
	local ok1 = AnalyticsLogger.logError("TestScript", "Nil index", "line 10", 1000)
	local ok2 = AnalyticsLogger.logError("TestScript", "Nil index", "line 10", 1005)
	assert(ok1 and not ok2, "Duplicate error within 15s should be deduplicated")
	assert(#AnalyticsLogger.getRecentErrors() >= 1, "Error buffer failed")
end

return AnalyticsLogger
