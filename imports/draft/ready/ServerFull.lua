--!strict
-- ServerScriptService.SeedHunt.ServerFull
-- CC-1k: Penanganan server penuh (coba teleport ke server publik lain, lalu fallback Kick).
-- Catatan: Di Main.server.lua, panggil setelah `Garden.assign(player)` mengembalikan nil (jangan yield sebelum Garden.assign).

local TeleportService = game:GetService("TeleportService")

local ServerFull = {}

function ServerFull.handle(player: Player): ()
	-- TeleportAsync gagal di Studio atau saat tidak ada server tujuan lain; fallback ke Kick.
	local ok, err = pcall(function()
		TeleportService:TeleportAsync(game.PlaceId, { player })
	end)
	if not ok then
		warn("[ServerFull] TeleportAsync gagal:", err)
		if player.Parent then
			player:Kick("Server penuh / Server full")
		end
		return
	end

	-- Guard jika pemain masih tertahan di server setelah teleport dijadwalkan.
	task.delay(8, function()
		if player.Parent then
			player:Kick("Server penuh / Server full")
		end
	end)
end

-- Snippet pengganti di src/server/Main.server.lua:
-- local ServerFull = require(script.Parent.ServerFull)
-- if not Garden.assign(player) then -- tidak boleh ada yield sebelum ini
-- 	ServerFull.handle(player)
-- 	return
-- end

do
	assert(typeof(ServerFull.handle) == "function", "ServerFull.handle must be exported")
end

return ServerFull
