--!strict
-- imports/draft/PolicyCheck.luau
-- Draft PolicyService cek kepatuhan item acak berbayar & tampilan peluang % (AG-D13).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

local PolicyService = game:GetService("PolicyService")

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local RemoteRegistry = if SharedFolder and SharedFolder:FindFirstChild("RemoteRegistry") then require((ReplicatedStorage :: any).Shared.RemoteRegistry) else nil
local _ = { RemoteRegistry }
-- [/AG-T8]

export type PoolEntry = {
	name: string,
	chancePercent: number,
}

type PolicyInfo = {
	ArePaidRandomItemsRestricted: boolean?,
}

local PolicyCheck = {}

local cachedAllowed: { [number]: boolean } = {}

function PolicyCheck.canBuyRandomItem(player: Player): boolean
	local userId = player.UserId
	if cachedAllowed[userId] ~= nil then
		return cachedAllowed[userId]
	end

	local ok, info = pcall(function()
		return PolicyService:GetPolicyInfoForPlayerAsync(player) :: PolicyInfo
	end)
	if not ok or type(info) ~= "table" then
		-- Fail-safe: tolak item acak berbayar bila policy gagal diambil.
		return false
	end

	local allowed = not (info.ArePaidRandomItemsRestricted == true)
	cachedAllowed[userId] = allowed
	return allowed
end

function PolicyCheck.clearCache(player: Player): ()
	cachedAllowed[player.UserId] = nil
end

function PolicyCheck.getOddsDisplay(itemPool: { PoolEntry }): string
	if #itemPool == 0 then
		return ""
	end
	local parts: { string } = {}
	for _, entry in itemPool do
		local pct = math.max(0, entry.chancePercent)
		table.insert(parts, string.format("%s: %.1f%%", entry.name, pct))
	end
	return table.concat(parts, " | ")
end

do
	local text = PolicyCheck.getOddsDisplay({
		{ name = "Biasa", chancePercent = 60 },
		{ name = "Langka", chancePercent = 25 },
		{ name = "Epik", chancePercent = 12 },
		{ name = "Legenda", chancePercent = 3 },
	})
	assert(string.find(text, "Legenda: 3.0%%", 1, true) ~= nil, "Odds display formatting failed")
end

return PolicyCheck
