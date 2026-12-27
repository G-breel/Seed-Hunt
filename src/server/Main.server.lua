--!strict
-- ServerScriptService.SeedHunt.Main: masuk dan keluar pemain.
local Players = game:GetService("Players")

local Data = require(script.Parent.Data)
local Remotes = require(script.Parent.Remotes)
local Garden = require(script.Parent.Garden)
require(script.Parent.Shop)
require(script.Parent.Weather)

local function onJoin(player: Player)
	if player:GetAttribute("lahan") then return end
	if not Garden.assign(player) then -- tidak boleh ada yield sebelum ini
		player:Kick("Server penuh / Server full")
		return
	end

	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local koin = Instance.new("IntValue")
	koin.Name = "Koin"
	koin.Parent = stats
	stats.Parent = player

	local data = Data.load(player)
	if not data or not player.Parent then return end
	Garden.bind(player, data)
	Remotes.push(player)
end

local function onLeave(player: Player)
	Garden.unbind(player)
	Remotes.forget(player)
	Data.release(player)
end

Players.PlayerAdded:Connect(onJoin)
Players.PlayerRemoving:Connect(onLeave)
for _, player in Players:GetPlayers() do task.spawn(onJoin, player) end
