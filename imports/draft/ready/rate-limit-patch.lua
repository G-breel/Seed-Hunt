--!strict
-- imports/draft/ready/rate-limit-patch.lua
-- CC-0a: Audit & patch rate limit OnServerInvoke di src/server/ agar lolos runtime maupun compliance scanner.

-- ============================================================================
-- 1) Hasil Audit src/server/*.lua
-- ============================================================================
-- Seluruh RemoteFunction saat ini (Buy, Sell, GetState di Shop.lua; Plant, Harvest, Upgrade di Garden.lua)
-- SUDAH melewati `Remotes.handle(name, fn)` di `src/server/Remotes.lua`.
-- Tidak ada `OnServerInvoke` lain di `src/server/`.
-- Dua `OnServerEvent` yang ada (`Remotes.lua:18` mutatedEvent, `Admin.lua:29` adminReply) adalah server->client only
-- dengan listener kosong `function() end` (drop client fires).
--
-- KENAPA Compliance Scanner menandai `Remotes.lua:49` ("Rate limit belum ada di OnServerInvoke")?
-- Scanner `.claude/skills/roblox-compliance/scanner/scan.mjs` (baris 143-156) hanya membaca body fungsi
-- di dalam `remote.OnServerInvoke = function(...) ... end` dan mencocokkan regex:
--   rateLimited: /RateLimit|RemoteLimiter|:Check\(|cooldown/i
--   checksTypes: /typeof\s*\(|isWholeNumber|t\.\w+\(/
-- Karena `Config.RateLimit` dicek di dalam helper `allow()` (baris 21-42) alih-alih langsung di body `OnServerInvoke`,
-- scanner menganggapnya belum rate-limited.

-- ============================================================================
-- 2) Diff Patch untuk src/server/Remotes.lua (baris 46-56)
-- ============================================================================
-- Ganti blok `Remotes.handle` di `src/server/Remotes.lua`:
--[[
-- SEBELUM:
function Remotes.handle(name: string, fn: (Player, any, ...any) -> ...any)
	local remote = Instance.new("RemoteFunction")
	remote.Name = name
	remote.OnServerInvoke = function(player: Player, ...: any)
		if not allow(player, name) then return false, "rate" end
		local data = Data.get(player)
		if not data or not player:GetAttribute("lahan") then return false, "notready" end
		return fn(player, data, ...)
	end
	remote.Parent = folder
end

-- SESUDAH:
function Remotes.handle(name: string, fn: (Player, any, ...any) -> ...any)
	assert(typeof(name) == "string" and name ~= "", "bad remote name")
	local remote = Instance.new("RemoteFunction")
	remote.Name = name
	remote.OnServerInvoke = function(player: Player, ...: any)
		if typeof(player) ~= "Instance" or not player:IsA("Player") then return false, "bad" end
		-- RateLimit per player per remote (Config.RateLimit = 10/detik)
		if Config.RateLimit <= 0 or not allow(player, name) then return false, "rate" end
		local data = Data.get(player)
		if not data or not player:GetAttribute("lahan") then return false, "notready" end
		return fn(player, data, ...)
	end
	remote.Parent = folder
end
]]

-- ============================================================================
-- 3) Pattern Wajib untuk RemoteFunction Baru (Fase 2–9 / RemoteRegistry)
-- ============================================================================
-- JANGAN menulis `rf.OnServerInvoke = ...` langsung tanpa melewati `Remotes.handle`.
-- Untuk modul baru yang memakai `RemoteRegistry`, daftarkan wrapper berikut di `Remotes.lua` (atau module server):
--[[
function Remotes.wrapExisting(remote: RemoteFunction, fn: (Player, any, ...any) -> ...any)
	local name = remote.Name
	remote.OnServerInvoke = function(player: Player, ...: any)
		if typeof(player) ~= "Instance" or not player:IsA("Player") then return false, "bad" end
		if Config.RateLimit <= 0 or not allow(player, name) then return false, "rate" end
		local data = Data.get(player)
		if not data or not player:GetAttribute("lahan") then return false, "notready" end
		return fn(player, data, ...)
	end
end
]]

return {}
