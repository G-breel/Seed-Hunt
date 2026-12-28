--!strict
-- DIFF (AG-R1 Fix #2): Bungkus ConfigService:GetConfigAsync() dalam task.spawn agar require(LiveConfig) langsung return dengan DEFAULTS tanpa menahan startup.
-- ServerScriptService.SeedHunt.LiveConfig: ConfigService wrapper dengan fallback ke default.
-- Kill switch dan angka game yang bisa diganti tanpa restart.
local ConfigService = game:GetService("ConfigService")

local DEFAULTS: { [string]: any } = {
	TradeEnabled = true,
	HutanEnabled = false,
	PurchaseEnabled = true,
	CompetitionEnabled = true,
	EventEnabled = true,
	WeatherEnabled = true,
	RestockSeconds = 300,
	OfflineCap = 43200,
	MaxBuy = 10,
	MaxStacks = 500,
	RateLimit = 10,
}

local cache: { [string]: any } = {}
for k, v in DEFAULTS do cache[k] = v end

local snapshot: any = nil

task.spawn(function()
	local ok, result = pcall(function()
		return ConfigService:GetConfigAsync()
	end)
	if ok and result then
		snapshot = result
		for k in DEFAULTS do
			local val = snapshot:GetValue(k)
			if val ~= nil then cache[k] = val end
		end
		snapshot.UpdateAvailable:Connect(function()
			snapshot:Refresh()
			for k in DEFAULTS do
				local val = snapshot:GetValue(k)
				if val ~= nil then cache[k] = val end
			end
		end)
	end
end)

local LiveConfig = {}

function LiveConfig.get(key: string): any
	return cache[key]
end

function LiveConfig.flag(key: string): boolean
	local v = cache[key]
	return if typeof(v) == "boolean" then v else (DEFAULTS[key] == true)
end

return LiveConfig
