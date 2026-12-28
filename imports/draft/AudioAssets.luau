--!strict
-- imports/draft/AudioAssets.luau
-- Draft katalog Asset ID audio BGM & SFX dari Creator Store / Toolbox (AG-T6).
-- Rojo wired: ReplicatedStorage.Shared / ServerScriptService.SeedHunt

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local Config = if SharedFolder and SharedFolder:FindFirstChild("Config") then require((ReplicatedStorage :: any).Shared.Config) else nil
local _ = { Config }
-- [/AG-T8]

export type BgmSet = {
	primary: string,
	alt: string,
	alt2: string?,
	creatorStoreQuery: string,
}

export type SfxSpec = {
	id: string,
	volume: number,
	creatorStoreQuery: string,
}

local AudioAssets = {}

AudioAssets.BGM = {
	Kebun = {
		primary = "rbxassetid://0",
		alt = "rbxassetid://0",
		alt2 = "rbxassetid://0",
		creatorStoreQuery = "cheerful acoustic guitar farming cozy loop",
	},
	Toko = {
		primary = "rbxassetid://0",
		alt = "rbxassetid://0",
		creatorStoreQuery = "upbeat casual shop marimba ukulele loop",
	},
	Kompetisi = {
		primary = "rbxassetid://0",
		alt = "rbxassetid://0",
		creatorStoreQuery = "intense upbeat competition percussion loop",
	},
	Hutan = {
		primary = "rbxassetid://0",
		alt = "rbxassetid://0",
		alt2 = "rbxassetid://0",
		creatorStoreQuery = "mysterious dark ambient forest loop",
	},
	Bos = {
		primary = "rbxassetid://0",
		alt = "rbxassetid://0",
		creatorStoreQuery = "epic orchestral cartoon boss battle",
	},
	Menu = {
		primary = "rbxassetid://0",
		alt = "rbxassetid://0",
		creatorStoreQuery = "calm soft piano lobby title loop",
	},
} :: { [string]: BgmSet }

AudioAssets.SFX = {
	Harvest = { id = "rbxassetid://0", volume = 0.65, creatorStoreQuery = "cartoon crop harvest pop sfx" },
	Coin = { id = "rbxassetid://0", volume = 0.6, creatorStoreQuery = "cash register coin chime sfx" },
	Combo = { id = "rbxassetid://0", volume = 0.7, creatorStoreQuery = "level up combo rising chime" },
	Mutation = { id = "rbxassetid://127925310892841", volume = 0.75, creatorStoreQuery = "Game Collect 1 (verified Config.Sounds.mut)" },
	MutationRare = { id = "rbxassetid://4757565956", volume = 0.85, creatorStoreQuery = "TaDa (verified Config.Sounds.rare)" },
	Trade = { id = "rbxassetid://0", volume = 0.65, creatorStoreQuery = "ui confirm trade complete chime" },
	Rain = { id = "rbxassetid://0", volume = 0.45, creatorStoreQuery = "gentle rain ambient loop" },
	Storm = { id = "rbxassetid://0", volume = 0.55, creatorStoreQuery = "thunderstorm rumble rain loop" },
	Meteor = { id = "rbxassetid://0", volume = 0.7, creatorStoreQuery = "magic whoosh sparkle meteor shower" },
} :: { [string]: SfxSpec }

function AudioAssets.getBgm(areaName: string): BgmSet?
	return AudioAssets.BGM[areaName]
end

function AudioAssets.getSfx(sfxName: string): SfxSpec?
	return AudioAssets.SFX[sfxName]
end

do
	assert(AudioAssets.BGM.Kebun ~= nil and AudioAssets.BGM.Bos ~= nil, "Missing BGM areas")
	assert(AudioAssets.SFX.Mutation.id == "rbxassetid://127925310892841", "Verified Mutation SFX ID mismatch")
	assert(AudioAssets.SFX.MutationRare.id == "rbxassetid://4757565956", "Verified Rare SFX ID mismatch")
end

return AudioAssets
