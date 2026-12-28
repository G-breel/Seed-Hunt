--!strict
-- DIFF (AG-R1 Fix #1): Pindahkan cek LiveConfig.flag("WeatherEnabled") sebelum ReplicatedStorage:SetAttribute("weather", ...) agar kill switch tidak bocor ke client.
-- ServerScriptService.SeedHunt.Weather: cuaca aktif (attribute "weather" di ReplicatedStorage) dan tick mutasi.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Garden = require(script.Parent.Garden)
local LiveConfig = require(script.Parent.LiveConfig)

local function current(): any
	-- Studio saja: paksa cuaca lewat workspace:SetAttribute("forceWeather", "Hujan")
	local forced = RunService:IsStudio() and workspace:GetAttribute("forceWeather")
	if forced then
		for _, weather in Config.Weathers do
			if weather.id == forced then return weather end
		end
	end
	local index = Config.WeatherAt(os.time())
	return if index then Config.Weathers[index] else nil
end

task.spawn(function()
	local active: any, nextTick = nil, 0
	while true do
		task.wait(1)
		local weather = current()
		if not LiveConfig.flag("WeatherEnabled") then weather = nil end
		ReplicatedStorage:SetAttribute("weather", if weather then weather.id else "")
		if weather ~= active then
			active, nextTick = weather, os.clock() + Config.WeatherTick
		elseif weather and os.clock() >= nextTick then
			nextTick += Config.WeatherTick
			task.spawn(Garden.weatherTick, weather.mut, weather.p) -- error tidak mematikan loop
		end
	end
end)

return {}
