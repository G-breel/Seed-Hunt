--!strict
-- ReplicatedStorage.Shared.Strings: semua teks UI. Strings.t(key, ...) memakai string.format.
-- shortcut: Lua table, move to LocalizationTable before launch
local LocalizationService = game:GetService("LocalizationService")

local Strings = {}

local tables: { [string]: { [string]: string } } = {
	id = {
		act_harvest = "Panen",
		act_shop = "Beli bibit",
		act_sell = "Jual panen",

		obj_ready = "Siap panen!",
		obj_noseed = "Tidak ada bibit",

		hud_bag = "Panen: %d",
		hud_plants = "Tanaman %d/%d",
		hud_capmax = "Kebun maksimal",
		act_upgrade = "+%d tempat (%d koin)",

		shop_title = "Toko Bibit",
		shop_restock = "Stok baru dalam %s",
		shop_buy = "Beli",
		shop_soldout = "Habis",
		shop_price = "%d koin",
		shop_stock = "Stok %d",
		shop_grow = "Tumbuh %s",

		sell_done = "Panen terjual: +%d koin",
		notice_freeSeed = "Kamu dapat 1 bibit Wortel gratis!",

		tut_0 = "Pilih bibit, lalu klik/ketuk tanah kebunmu",
		tut_1 = "Tunggu tumbuh, lalu panen",
		tut_2 = "Jual hasil panen di lapak",
		tut_3 = "Beli bibit baru di toko",

		err_rate = "Pelan-pelan dulu",
		err_notready = "Data belum siap, tunggu sebentar",
		err_bad = "Permintaan tidak valid",
		err_far = "Kamu terlalu jauh",
		err_noseed = "Kamu tidak punya bibit itu",
		err_notripe = "Belum siap dipanen",
		err_empty = "Tanaman tidak ada",
		err_cap = "Kebun penuh, upgrade dulu",
		err_spot = "Tidak bisa tanam di situ",
		err_max = "Sudah mencapai batas",
		err_money = "Koin tidak cukup",
		err_stock = "Stok habis",
		err_nothing = "Tidak ada panen untuk dijual",

		seed_Wortel = "Wortel",
		seed_Tomat = "Tomat",
		seed_Jagung = "Jagung",
		seed_Stroberi = "Stroberi",
		seed_Labu = "Labu",
		seed_Semangka = "Semangka",
		seed_Cabai = "Cabai",

		rarity_Biasa = "Biasa",
		rarity_Langka = "Langka",
		rarity_Epik = "Epik",
		rarity_Legenda = "Legenda",

		mut_basah = "Basah",
		mut_beku = "Beku",
		mut_listrik = "Listrik",
		mut_bintang = "Bintang",
		mut_emas = "Emas",
		mut_pelangi = "Pelangi",
		band_B = "Besar",
		band_R = "Raksasa",
		wx_Hujan = "Hujan",
		wx_Badai = "Badai",
		wx_Salju = "Salju",
		wx_Meteor = "Hujan Meteor",
		wx_now = "%s! Tanaman bisa jadi %s ×%d (%s)",
		wx_soon = "%s dalam %s",
		mut_label = "%s! ×%d",
		mut_weather = "%d tanaman jadi %s!",
		mut_harvest = "Panen langka: %s (%s)!",
		kg = "%.1f kg",
		bag_title = "Tas",
		bag_value = "≈ %d koin",
		bag_empty = "Tas kosong",
		sell_mut = "Panen terjual: +%d koin (%d bermutasi)",
	},
	en = {
		act_harvest = "Harvest",
		act_shop = "Buy seeds",
		act_sell = "Sell harvest",

		obj_ready = "Ready to harvest!",
		obj_noseed = "No seeds",

		hud_bag = "Harvest: %d",
		hud_plants = "Plants %d/%d",
		hud_capmax = "Garden maxed",
		act_upgrade = "+%d spots (%d coins)",

		shop_title = "Seed Shop",
		shop_restock = "Restock in %s",
		shop_buy = "Buy",
		shop_soldout = "Sold out",
		shop_price = "%d coins",
		shop_stock = "Stock %d",
		shop_grow = "Grows %s",

		sell_done = "Harvest sold: +%d coins",
		notice_freeSeed = "You got 1 free Carrot seed!",

		tut_0 = "Pick a seed, then click/tap your soil",
		tut_1 = "Wait for it to grow, then harvest",
		tut_2 = "Sell your harvest at the stall",
		tut_3 = "Buy a new seed at the shop",

		err_rate = "Slow down",
		err_notready = "Data not ready, please wait",
		err_bad = "Invalid request",
		err_far = "You are too far away",
		err_noseed = "You don't have that seed",
		err_notripe = "Not ready to harvest yet",
		err_empty = "Plant not found",
		err_cap = "Garden full, upgrade first",
		err_spot = "Can't plant there",
		err_max = "Limit reached",
		err_money = "Not enough coins",
		err_stock = "Out of stock",
		err_nothing = "Nothing to sell",

		seed_Wortel = "Carrot",
		seed_Tomat = "Tomato",
		seed_Jagung = "Corn",
		seed_Stroberi = "Strawberry",
		seed_Labu = "Pumpkin",
		seed_Semangka = "Watermelon",
		seed_Cabai = "Chili",

		rarity_Biasa = "Common",
		rarity_Langka = "Rare",
		rarity_Epik = "Epic",
		rarity_Legenda = "Legendary",

		mut_basah = "Wet",
		mut_beku = "Frozen",
		mut_listrik = "Shocked",
		mut_bintang = "Starlit",
		mut_emas = "Golden",
		mut_pelangi = "Rainbow",
		band_B = "Big",
		band_R = "Huge",
		wx_Hujan = "Rain",
		wx_Badai = "Storm",
		wx_Salju = "Snow",
		wx_Meteor = "Meteor Shower",
		wx_now = "%s! Plants may turn %s ×%d (%s)",
		wx_soon = "%s in %s",
		mut_label = "%s! ×%d",
		mut_weather = "%d plants turned %s!",
		mut_harvest = "Rare harvest: %s (%s)!",
		kg = "%.1f kg",
		bag_title = "Bag",
		bag_value = "≈ %d coins",
		bag_empty = "Bag empty",
		sell_mut = "Harvest sold: +%d coins (%d mutated)",
	},
}

local lang = if string.sub(string.lower(LocalizationService.RobloxLocaleId), 1, 2) == "id" then "id" else "en"
local current = tables[lang]

-- Key yang tidak dikenal dikembalikan apa adanya.
function Strings.t(key: string, ...: any): string
	local s = current[key]
	if not s then
		return key
	end
	if select("#", ...) == 0 then
		return s
	end
	local ok, out = pcall(string.format, s, ...)
	return if ok then out else s
end

-- Self-check: kedua bahasa harus punya key yang sama.
for key in tables.id do
	assert(tables.en[key], "en kurang key " .. key)
end
for key in tables.en do
	assert(tables.id[key], "id kurang key " .. key)
end

return Strings
