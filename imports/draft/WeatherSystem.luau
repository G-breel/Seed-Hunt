--!strict
-- imports/draft/WeatherSystem.luau
-- Draft sistem cuaca acak server-side (AG-D4).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local RemoteRegistry = if SharedFolder and SharedFolder:FindFirstChild("RemoteRegistry") then require((ReplicatedStorage :: any).Shared.RemoteRegistry) else nil
local _ = { RemoteRegistry }
-- [/AG-T8]

export type WeatherId = "Hujan" | "Badai" | "Meteor"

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

WeatherSystem.CYCLE_SECONDS = 300 -- 5 menit per cuaca
WeatherSystem.TRANSITION_SECONDS = 30 -- 30 detik transisi/announce sebelum ganti

WeatherSystem.Order = { "Hujan", "Badai", "Meteor" } :: { WeatherId }

WeatherSystem.Weathers = {
	Hujan = {
		id = "Hujan",
		growthMultiplier = 1.20, -- +20% growth
		mutationMultiplier = 1.0,
		randomPlotBonus = false,
		weight = 55,
	},
	Badai = {
		id = "Badai",
		growthMultiplier = 0.90, -- -10% growth
		mutationMultiplier = 2.0, -- 2x mutasi
		randomPlotBonus = false,
		weight = 30,
	},
	Meteor = {
		id = "Meteor",
		growthMultiplier = 1.0,
		mutationMultiplier = 1.5,
		randomPlotBonus = true, -- 1 petak random bonus
		weight = 15,
	},
} :: { [WeatherId]: WeatherConfig }

local function pickWeatherForSlot(slot: number): WeatherId
	local rng = Random.new(slot * 7919 + 17)
	local totalWeight = 0
	for _, id in WeatherSystem.Order do
		totalWeight += WeatherSystem.Weathers[id].weight
	end
	local roll = rng:NextInteger(1, totalWeight)
	for _, id in WeatherSystem.Order do
		roll -= WeatherSystem.Weathers[id].weight
		if roll <= 0 then
			return id
		end
	end
	return "Hujan"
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
	-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)
	-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)
	local lastSlot = -1
	local lastAnnouncedSlot = -1

	task.spawn(function()
		while true do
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

			task.wait(1)
		end
	end)
end

do
	local st0 = WeatherSystem.getCurrentWeather(0)
	local st1 = WeatherSystem.getNextWeather(0)
	assert(st0.slot == 0 and st1.slot == 1, "Weather slot math wrong")
	assert(WeatherSystem.getTimeRemaining(270) == 30, "Remaining time wrong")
	assert(WeatherSystem.getCurrentWeather(275).isAnnouncingNext == true, "Should announce at <=30s")
	assert(WeatherSystem.getCurrentWeather(10).isTransition == true, "Should be in transition at <30s")
end

return WeatherSystem
