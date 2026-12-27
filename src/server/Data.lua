--!strict
-- ServerScriptService.SeedHunt.Data: simpan data pemain dengan session lock.
-- shortcut: wrapper sendiri, bukan ProfileStore; ganti ke ProfileStore saat Rojo + Wally dipasang (Fase 0).
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local Config = require(game:GetService("ReplicatedStorage").Shared.Config)

local VERSION = 2
local LOCK_EXPIRE = 600 -- detik; lock server yang crash dianggap kedaluwarsa
local storeOk, storeResult = pcall(function()
	return DataStoreService:GetDataStore("SeedHunt")
end)
local store: DataStore? = if storeOk then storeResult else nil

local Data = {}
local profiles: { [Player]: any } = {}
local volatile: { [Player]: boolean } = {} -- true = tidak disimpan (Studio tanpa akses API)
local releasing: { [number]: boolean } = {} -- UserId yang save lepasnya belum selesai

local function default()
	local seeds = {}
	for id, n in Config.StartSeeds do seeds[id] = n end
	return {
		version = VERSION,
		coins = Config.StartCoins,
		diamonds = 0,
		seeds = seeds, -- [seedId] = jumlah
		harvest = {}, -- [Config.HarvestKey] = jumlah buah
		plants = {}, -- ["<id>"] = { x, z (Base-local), s = seedId, t = waktuTanam, m = {[mutId]=true}?, w = berat? }
		nextPlant = 1,
		capLevel = 0,
		bought = { w = -1 }, -- pembelian di jendela restock ini: { w = window, [seedId] = n }
		harvests = 0,
		firstMut = false, -- sudah pernah panen buah bermutasi
		lastSeen = 0,
		tutorial = 0,
		items = {}, -- cadangan (juga: special = nil)
		pending = {},
		purchases = {},
	}
end

local function migrate(d: any)
	if d.plots or d.unlocked then
		if d.plants == nil then -- hanya v1 asli: petak jadi tanaman di posisi grid lama (harus sebelum isi default); jangan timpa tanaman v2
			local plants, id = {}, 1
			for i = 1, 24 do
				local old = d.plots and d.plots[tostring(i)]
				if old then
					local c, r = (i - 1) % 6 + 1, (i - 1) // 6 + 1
					plants[tostring(id)] = { x = (c - 3.5) * 5, z = (r - 2.5) * 5, s = old.s, t = old.t }
					id += 1
				end
			end
			d.plants, d.nextPlant = plants, id
		end
		d.capLevel = math.max(d.capLevel or 0, math.clamp(math.ceil(((d.unlocked or 6) - 6) / Config.CapStep), 0, Config.MaxCapLevel))
		d.plots, d.unlocked = nil, nil
	end
	local base = default()
	for k, v in base do
		if d[k] == nil then d[k] = v end
	end
	d.version = VERSION
	return d
end

do
	local d = migrate({ unlocked = 8, plots = { ["1"] = { s = "Wortel", t = 1 }, ["2"] = { s = "Tomat", t = 2 }, ["8"] = { s = "Jagung", t = 3 } } })
	local p = d.plants["3"]
	assert(d.nextPlant == 4 and d.capLevel == 1 and d.plots == nil and d.unlocked == nil, "migrasi v1 salah")
	assert(p.x == -7.5 and p.z == -2.5 and p.s == "Jagung" and p.t == 3, "posisi migrasi salah")
	local v2 = migrate({ plants = { ["7"] = p }, capLevel = 3, plots = {}, unlocked = 6 })
	assert(v2.plants["7"] == p and v2.capLevel == 3 and v2.plots == nil, "migrasi menimpa data v2")
end

local function key(userId: number): string
	return "User_" .. userId
end

local function update(k: string, userId: number, fn: (any) -> any): boolean
	for attempt = 1, 4 do
		local ok, err = pcall(function()
			(store :: DataStore):UpdateAsync(k, function(old)
				local new = fn(old)
				if new == nil then return nil end
				return new, { userId }
			end)
		end)
		if ok then return true end
		warn("[Data] UpdateAsync gagal (" .. attempt .. "): " .. tostring(err))
		if RunService:IsStudio() then break end -- tanpa akses API, mengulang percuma
		if attempt < 4 then task.wait(2 ^ attempt) end
	end
	return false
end

local function loadVolatile(player: Player): any?
	if not player.Parent then return nil end
	if not RunService:IsStudio() then
		player:Kick("Data gagal dimuat. Coba masuk lagi sebentar lagi.")
		return nil
	end
	warn("[Data] DataStore tidak bisa dipakai; data tes tidak disimpan. Nyalakan Game Settings > Security > Enable Studio Access to API Services.")
	volatile[player] = true
	profiles[player] = default()
	return profiles[player]
end

-- Muat data. Mengembalikan data, atau nil kalau gagal (pemain sudah di-kick).
function Data.load(player: Player): any?
	local k, job = key(player.UserId), game.JobId
	while releasing[player.UserId] do task.wait(0.5) end -- masuk lagi ke server yang sama
	if not store then return loadVolatile(player) end
	for _ = 1, 6 do
		local result, locked = nil, false
		local ok = update(k, player.UserId, function(old)
			result, locked = nil, false -- transform bisa dijalankan ulang
			old = old or { data = default() }
			local lock = old.lock
			if lock and lock.job ~= job and os.time() - lock.time < LOCK_EXPIRE then
				locked = true
				return nil
			end
			old.data = migrate(old.data or default())
			old.lock = { job = job, time = os.time() }
			result = old.data
			return old
		end)
		if ok and result and not player.Parent then
			profiles[player] = result
			Data.release(player) -- keluar saat loading: lepas lock lagi
			return nil
		end
		if not player.Parent then return nil end
		if ok and result then
			profiles[player] = result
			return result
		end
		if not ok then
			if RunService:IsStudio() then return loadVolatile(player) end
			break
		end
		if locked then task.wait(5) end -- server lama masih menyimpan
	end
	player:Kick("Data gagal dimuat. Coba masuk lagi sebentar lagi.")
	return nil
end

function Data.get(player: Player): any?
	return profiles[player]
end

function Data.save(player: Player, release: boolean)
	local d = profiles[player]
	if not d or volatile[player] then return end
	d.lastSeen = os.time()
	local job = game.JobId
	update(key(player.UserId), player.UserId, function(old)
		if not (old and old.lock and old.lock.job == job) then return nil end -- lock bukan milik kita
		if not release and profiles[player] ~= d then return nil end -- sudah dilepas
		old.data = d
		old.lock = if release then nil else { job = job, time = os.time() }
		return old
	end)
end

function Data.release(player: Player)
	releasing[player.UserId] = true
	local ok, err = pcall(Data.save, player, true)
	if not ok then warn("[Data] save saat keluar gagal: " .. tostring(err)) end
	profiles[player] = nil
	volatile[player] = nil
	releasing[player.UserId] = nil
end

task.spawn(function()
	while true do
		task.wait(60)
		for player in profiles do
			task.spawn(Data.save, player, false)
		end
	end
end)

game:BindToClose(function()
	local pending = 0
	for player in profiles do
		pending += 1
		task.spawn(function()
			Data.save(player, true)
			pending -= 1
		end)
	end
	while pending > 0 do task.wait() end
end)

return Data
