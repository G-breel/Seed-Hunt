--!strict
-- ReplicatedStorage.Shared.Config: semua angka game ada di sini.
local Config = {}

export type Seed = {
	rarity: string,
	price: number, -- koin per bibit
	grow: number, -- detik sampai siap panen
	sell: number, -- koin per buah
	color: Color3, -- warna buah di tahap akhir
	stock: { number }, -- {min, max} per restock
	chance: number, -- peluang (0..1) muncul di toko per restock
	kg: number, -- berat dasar, hanya tampilan
}

Config.Seeds = {
	Wortel = { rarity = "Biasa", price = 15, grow = 30, sell = 22, color = Color3.fromRGB(255, 140, 40), stock = { 3, 8 }, chance = 1, kg = 0.2 },
	Tomat = { rarity = "Biasa", price = 40, grow = 60, sell = 70, color = Color3.fromRGB(220, 50, 40), stock = { 2, 6 }, chance = 1, kg = 0.3 },
	Jagung = { rarity = "Biasa", price = 90, grow = 120, sell = 170, color = Color3.fromRGB(255, 215, 60), stock = { 1, 5 }, chance = 1, kg = 0.5 },
	Stroberi = { rarity = "Langka", price = 400, grow = 300, sell = 1100, color = Color3.fromRGB(255, 70, 120), stock = { 0, 3 }, chance = 0.5, kg = 0.05 },
	Labu = { rarity = "Langka", price = 900, grow = 600, sell = 2600, color = Color3.fromRGB(255, 120, 20), stock = { 0, 2 }, chance = 0.5, kg = 6 },
	Semangka = { rarity = "Epik", price = 2500, grow = 1800, sell = 11000, color = Color3.fromRGB(70, 170, 70), stock = { 1, 1 }, chance = 0.25, kg = 8 },
	Cabai = { rarity = "Legenda", price = 20000, grow = 7200, sell = 180000, color = Color3.fromRGB(230, 20, 20), stock = { 1, 1 }, chance = 0.05, kg = 0.05 },
} :: { [string]: Seed }

Config.Order = { "Wortel", "Tomat", "Jagung", "Stroberi", "Labu", "Semangka", "Cabai" }
Config.Cheapest = "Wortel"

Config.RarityColor = {
	Biasa = Color3.fromHex("B0B0B0"),
	Langka = Color3.fromHex("3FA9F5"),
	Epik = Color3.fromHex("A259FF"),
	Legenda = Color3.fromHex("FFB800"),
}

Config.StartCoins = 50
Config.StartSeeds = { Wortel = 3 }
Config.StartCap = 6 -- jumlah tanaman maksimum awal
Config.CapStep = 4
Config.MaxCapLevel = 18 -- cap 6 -> 78
Config.PlantSpacing = 2.5
Config.PlantMargin = 1
Config.RenderDistance = 160
Config.LahanCount = 6
Config.RestockSeconds = 300
Config.CompetitionAnchor = 1798290000 -- deadlineAwal: Sabtu 26 Des 2026 13:00 UTC; jangan diubah setelah rilis (indeks minggu bergeser)
Config.OfflineCap = 43200 -- detik tumbuh maksimum saat offline
Config.RateLimit = 10 -- panggilan per detik per Remote
Config.MaxBuy = 10
Config.MaxStacks = 500
Config.UseDistance = 45 -- 6-stud plots: whole lahan reachable from its middle
Config.CounterDistance = 20
Config.SoilColor = Color3.fromHex("6B4423")

-- Mutasi: cuaca saling menambah, warna saling eksklusif. Urutan MutOrder = urutan tampil + key; id belakangan = prioritas visual.
Config.Mutations = {
	basah = { mult = 2, group = "cuaca", color = Color3.fromHex("8FD3FF") },
	beku = { mult = 3, group = "cuaca", color = Color3.fromHex("A8E6FF") },
	listrik = { mult = 4, group = "cuaca", color = Color3.fromHex("7DF9FF") },
	bintang = { mult = 6, group = "cuaca", color = Color3.fromHex("A259FF") },
	emas = { mult = 20, group = "warna", color = Color3.fromHex("FFD23F") },
	pelangi = { mult = 50, group = "warna", color = Color3.fromHex("FF66CC") }, -- client memutar hue
} :: { [string]: { mult: number, group: string, color: Color3 } }
Config.MutOrder = { "basah", "beku", "listrik", "bintang", "emas", "pelangi" }
Config.ChanceEmas = 1 / 500
Config.ChancePelangi = 1 / 5000
Config.MaxMut = 3 -- mutasi maksimum per tanaman; data lama yang lebih tetap sah
Config.BandFactor = { N = 1, B = 1.5, R = 3 } :: { [string]: number }
Config.MaxEmitters = 20
Config.Sounds = { mut = "rbxassetid://127925310892841", rare = "rbxassetid://4757565956" } -- free Creator Store: "Game Collect 1", "TaDa"

function Config.Band(w: number): string
	return if w >= 2.5 then "R" elseif w >= 1.5 then "B" else "N"
end

function Config.MutKey(m: { [string]: boolean }?): string
	local ids = {}
	for _, id in Config.MutOrder do
		if m and m[id] then table.insert(ids, id) end
	end
	return table.concat(ids, "+")
end

-- Tambah mutasi ke entry.m; false kalau tidak berubah.
function Config.AddMut(entry: any, mutId: string): boolean
	local m = entry.m or {}
	if not Config.Mutations[mutId] or m[mutId] then return false end
	if mutId == "basah" and m.beku then return false end
	if mutId == "emas" and m.pelangi then return false end
	local replaces = (mutId == "beku" and m.basah) or (mutId == "pelangi" and m.emas)
	local n = 0
	for _ in m do n += 1 end
	if not replaces and n >= Config.MaxMut then return false end
	if mutId == "beku" then m.basah = nil end
	if mutId == "pelangi" then m.emas = nil end
	m[mutId] = true
	entry.m = m
	return true
end

function Config.Multiplier(m: { [string]: boolean }, band: string): number
	local colour, weather = 1, 1
	for id in m do
		local mut = Config.Mutations[id]
		if mut and mut.group == "warna" then
			colour = math.max(colour, mut.mult)
		elseif mut then
			weather += mut.mult - 1
		end
	end
	return colour * weather * Config.BandFactor[band]
end

function Config.HarvestKey(s: string, mkey: string, band: string): string
	if mkey == "" and band == "N" then return s end
	return s .. "|" .. mkey .. "|" .. band
end

function Config.ParseKey(key: string): (string, { [string]: boolean }, string)
	local parts = string.split(key, "|")
	local m: { [string]: boolean } = {}
	for _, id in string.split(parts[2] or "", "+") do
		if Config.Mutations[id] then m[id] = true end
	end
	local band = parts[3]
	return parts[1], m, if band and Config.BandFactor[band] then band else "N"
end

-- Harga jual satu buah; nil kalau bibit tidak dikenal.
function Config.Value(key: string): number?
	local s, m, band = Config.ParseKey(key)
	local seed = Config.Seeds[s]
	if not seed then return nil end
	return math.floor(seed.sell * Config.Multiplier(m, band))
end

-- Cuaca: jadwal sama di semua server, dari waktu server.
Config.WeatherCycle = 450
Config.WeatherLen = 90
Config.WeatherWarn = 30
Config.WeatherTick = 10
Config.Weathers = {
	{ id = "Hujan", mut = "basah", p = 0.03, w = 50 },
	{ id = "Badai", mut = "listrik", p = 0.03, w = 25 },
	{ id = "Salju", mut = "beku", p = 0.03, w = 20 },
	{ id = "Meteor", mut = "bintang", p = 0.015, w = 5 },
}

function Config.WeatherFor(slot: number): (number, number)
	local rng = Random.new(slot * 7919 + 1)
	local total = 0
	for _, weather in Config.Weathers do total += weather.w end
	local roll, index = rng:NextInteger(1, total), 1
	while roll > Config.Weathers[index].w do
		roll -= Config.Weathers[index].w
		index += 1
	end
	return index, slot * Config.WeatherCycle + rng:NextInteger(Config.WeatherWarn, Config.WeatherCycle - Config.WeatherLen)
end

-- (indeks aktif?, selesai?, indeks berikutnya, mulai berikutnya)
function Config.WeatherAt(now: number): (number?, number?, number, number)
	local slot = math.floor(now / Config.WeatherCycle)
	local index, start = Config.WeatherFor(slot)
	if now < start then return nil, nil, index, start end
	local nextIndex, nextStart = Config.WeatherFor(slot + 1)
	if now < start + Config.WeatherLen then return index, start + Config.WeatherLen, nextIndex, nextStart end
	return nil, nil, nextIndex, nextStart
end

function Config.CapFor(level: number): number
	return Config.StartCap + Config.CapStep * level
end

-- Harga upgrade ke level l (l = 1..MaxCapLevel).
function Config.CapCost(level: number): number
	return math.floor(300 * 1.5 ^ (level - 1))
end

function Config.StockWindow(now: number): number
	return math.floor(now / Config.RestockSeconds)
end

-- Stok sama di semua server untuk jendela waktu yang sama (cegah farming lompat server).
function Config.StockFor(window: number): { [string]: number }
	local rng = Random.new(window)
	local s = {}
	for _, id in Config.Order do
		local seed = Config.Seeds[id]
		-- selalu ambil dua angka acak supaya urutannya sama di semua server
		local roll = rng:NextNumber()
		local n = rng:NextInteger(seed.stock[1], seed.stock[2])
		s[id] = if roll < seed.chance then n else 0
	end
	s[Config.Cheapest] = math.max(s[Config.Cheapest], 3) -- bibit termurah selalu ada
	return s
end

-- Self-check: untung per menit harus naik tiap bibit lebih mahal, dan stok harus deterministik.
do
	local count = 0
	for _ in Config.Seeds do count += 1 end
	assert(count == #Config.Order, "jumlah Order dan Seeds beda")
	for _, id in Config.Order do assert(Config.Seeds[id], "bibit tidak ada: " .. id) end
	assert(Config.CapCost(1) == 300 and Config.CapCost(2) == 450, "harga upgrade salah")
	assert(Config.CapFor(Config.MaxCapLevel) == 78, "cap maksimum salah")

	local last = 0
	for _, id in Config.Order do
		local s = Config.Seeds[id]
		local perMin = (s.sell - s.price) / (s.grow / 60)
		assert(perMin > last, "untung/menit tidak naik di " .. id)
		last = perMin
	end
	local a, b = Config.StockFor(123), Config.StockFor(123)
	for id, n in a do assert(b[id] == n, "stok tidak deterministik") end

	for slot = 0, 999 do
		local i, start = Config.WeatherFor(slot)
		local j, again = Config.WeatherFor(slot)
		assert(i == j and start == again and Config.Weathers[i], "cuaca tidak deterministik")
		local offset = start - slot * Config.WeatherCycle
		assert(offset >= Config.WeatherWarn and offset + Config.WeatherLen <= Config.WeatherCycle, "cuaca keluar slot")
	end
	assert(Config.Multiplier({}, "N") == 1, "multiplier dasar salah")
	assert(Config.Multiplier({ basah = true, listrik = true }, "N") == 5, "cuaca tidak aditif")
	assert(Config.Multiplier({ pelangi = true, beku = true, listrik = true, bintang = true }, "R") == 1650, "kombo maksimum salah")
	local key = Config.HarvestKey("Wortel", Config.MutKey({ listrik = true, emas = true }), "R")
	local s, m, band = Config.ParseKey(key)
	assert(key == "Wortel|listrik+emas|R" and s == "Wortel" and m.listrik and m.emas and band == "R", "round-trip key salah")
	s, m, band = Config.ParseKey("Wortel")
	assert(s == "Wortel" and next(m) == nil and band == "N" and Config.HarvestKey(s, "", band) == "Wortel", "key polos salah")
	local frozen: any = { m = { beku = true } }
	assert(not Config.AddMut(frozen, "basah") and not frozen.m.basah, "basah menimpa beku")
	local wet: any = { m = { basah = true } }
	assert(Config.AddMut(wet, "beku") and wet.m.beku and not wet.m.basah, "beku tidak menghapus basah")
	local full: any = { m = { basah = true, listrik = true, emas = true } }
	assert(not Config.AddMut(full, "bintang") and Config.AddMut(full, "beku") and Config.MutKey(full.m) == "beku+listrik+emas", "batas tumpukan mutasi salah")
end

return Config
