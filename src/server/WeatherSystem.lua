--!strict
-- ServerScriptService.SeedHunt.WeatherSystem
-- Draft sistem cuaca acak server-side (AG-D4).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RemoteRegistry = require(ReplicatedStorage.Shared.RemoteRegistry)
local _ = { RemoteRegistry }

local Config = require(ReplicatedStorage.Shared.Config)

export type WeatherId = "Hujan" | "Badai" | "Salju" | "Meteor" | "Cerah"

export type WeatherConfig = {
	id: WeatherId,
	growthMultiplier: number,
	mutationMultiplier: number,
	randomPlotBonus: boolean,
	weight: number,
}

export type WeatherState = {
	id: WeatherId,
	config: WeatherConfig,
	slot: number,
	startedAt: number,
	endsAt: number,
	isTransition: boolean,
	isAnnouncingNext: boolean,
}

local WeatherSystem = {}

WeatherSystem.CYCLE_SECONDS = Config.WeatherCycle -- 450 detik (selaras Config.lua)
WeatherSystem.TRANSITION_SECONDS = Config.WeatherWarn -- 30 detik sebelum ganti

WeatherSystem.Order = { "Hujan", "Badai", "Salju", "Meteor" } :: { WeatherId }

WeatherSystem.Weathers = {
	Hujan = {
		id = "Hujan",
		growthMultiplier = 1.20,
		mutationMultiplier = 1.0,
		randomPlotBonus = false,
		weight = 50,
	},
	Badai = {
		id = "Badai",
		growthMultiplier = 0.90,
		mutationMultiplier = 2.0,
		randomPlotBonus = false,
		weight = 25,
	},
	Salju = {
		id = "Salju",
		growthMultiplier = 0.95,
		mutationMultiplier = 1.5,
		randomPlotBonus = false,
		weight = 20,
	},
	Meteor = {
		id = "Meteor",
		growthMultiplier = 1.0,
		mutationMultiplier = 1.5,
		randomPlotBonus = true,
		weight = 5,
	},
} :: { [WeatherId]: WeatherConfig }

local function pickWeatherForSlot(slot: number): WeatherId
	local idx = Config.WeatherFor(slot)
	local w = Config.Weathers[idx]
	return (if w then w.id else "Hujan") :: WeatherId
end

function WeatherSystem.getTimeRemaining(now: number?): number
	local t = now or os.time()
	local elapsed = t % WeatherSystem.CYCLE_SECONDS
	return WeatherSystem.CYCLE_SECONDS - elapsed
end

function WeatherSystem.getCurrentWeather(now: number?): WeatherState
	local t = now or os.time()
	local slot = math.floor(t / WeatherSystem.CYCLE_SECONDS)
	local id = pickWeatherForSlot(slot)
	local startedAt = slot * WeatherSystem.CYCLE_SECONDS
	local endsAt = startedAt + WeatherSystem.CYCLE_SECONDS
	local elapsed = t - startedAt
	local remaining = endsAt - t

	return {
		id = id,
		config = WeatherSystem.Weathers[id],
		slot = slot,
		startedAt = startedAt,
		endsAt = endsAt,
		isTransition = elapsed < WeatherSystem.TRANSITION_SECONDS,
		isAnnouncingNext = remaining <= WeatherSystem.TRANSITION_SECONDS,
	}
end

function WeatherSystem.getNextWeather(now: number?): WeatherState
	local t = now or os.time()
	local nextSlot = math.floor(t / WeatherSystem.CYCLE_SECONDS) + 1
	local id = pickWeatherForSlot(nextSlot)
	local startedAt = nextSlot * WeatherSystem.CYCLE_SECONDS
	return {
		id = id,
		config = WeatherSystem.Weathers[id],
		slot = nextSlot,
		startedAt = startedAt,
		endsAt = startedAt + WeatherSystem.CYCLE_SECONDS,
		isTransition = false,
		isAnnouncingNext = false,
	}
end

-- Pilih 1 petak acak saat cuaca Meteor aktif.
function WeatherSystem.pickMeteorBonusPlot(activePlotIds: { string }, now: number?): string?
	if #activePlotIds == 0 then
		return nil
	end
	local current = WeatherSystem.getCurrentWeather(now)
	if not current.config.randomPlotBonus then
		return nil
	end
	local rng = Random.new(current.slot * 3571 + #activePlotIds)
	return activePlotIds[rng:NextInteger(1, #activePlotIds)]
end

-- Server loop helper (jalankan hanya di server!).
function WeatherSystem.startServerLoop(broadcastRemote: ((eventName: string, payload: { [string]: any }) -> ())?): ()
	local ServerScriptService = game:GetService("ServerScriptService")
	local serverFolder = ServerScriptService:FindFirstChild("SeedHunt")
	local LiveConfig = if serverFolder and serverFolder:FindFirstChild("LiveConfig")
		then require((ServerScriptService :: any).SeedHunt.LiveConfig)
		else nil
	local lastSlot = -1
	local lastAnnouncedSlot = -1

	task.spawn(function()
		while true do
			if not LiveConfig or LiveConfig.flag("WeatherEnabled") then
				local now = os.time()
				local current = WeatherSystem.getCurrentWeather(now)
				local nextW = WeatherSystem.getNextWeather(now)

				if current.slot ~= lastSlot then
					lastSlot = current.slot
					if broadcastRemote then
						broadcastRemote("WeatherChanged", {
							weather = current.id,
							endsAt = current.endsAt,
							isTransition = current.isTransition,
						})
					end
				end

				if current.isAnnouncingNext and lastAnnouncedSlot ~= nextW.slot then
					lastAnnouncedSlot = nextW.slot
					if broadcastRemote then
						broadcastRemote("WeatherAnnounce", {
							nextWeather = nextW.id,
							secondsRemaining = WeatherSystem.getTimeRemaining(now),
						})
					end
				end
			end

			task.wait(1)
		end
	end)
end

do
	local st0 = WeatherSystem.getCurrentWeather(0)
	local st1 = WeatherSystem.getNextWeather(0)
	assert(st0.slot == 0 and st1.slot == 1, "Weather slot math wrong")
	assert(WeatherSystem.getTimeRemaining(420) == 30, "Remaining time wrong")
	assert(WeatherSystem.getCurrentWeather(425).isAnnouncingNext == true, "Should announce at <=30s")
	assert(WeatherSystem.getCurrentWeather(10).isTransition == true, "Should be in transition at <30s")
end

return WeatherSystem
