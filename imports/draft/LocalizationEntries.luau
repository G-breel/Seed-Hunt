--!strict
-- imports/draft/LocalizationEntries.luau
-- Draft compiler seluruh string dari imports/chatgpt-*.md (AG-D2).
-- Rojo wired: ReplicatedStorage.Shared / ServerScriptService.SeedHunt

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local Config = if SharedFolder and SharedFolder:FindFirstChild("Config") then require((ReplicatedStorage :: any).Shared.Config) else nil
local _ = { Config }
-- [/AG-T8]

export type LocalizationEntry = {
	Key: string,
	Source: string,
	id: string,
	Values: { [string]: string },
}

local LocalizationEntries = {}

LocalizationEntries.Entries = {
	{ Key = "desc_Wortel", Source = "Plant this seed to harvest a crunchy orange carrot.", id = "Tanam bibit ini untuk memanen wortel oranye yang renyah.", Values = { id = "Tanam bibit ini untuk memanen wortel oranye yang renyah." } }, -- chatgpt-deskripsi-bibit-20261227.md
	{ Key = "desc_Tomat", Source = "Grow this seed into a plant with juicy red tomatoes.", id = "Bibit ini tumbuh jadi tanaman dengan tomat merah yang berair.", Values = { id = "Bibit ini tumbuh jadi tanaman dengan tomat merah yang berair." } }, -- chatgpt-deskripsi-bibit-20261227.md
	{ Key = "desc_Jagung", Source = "Plant this seed to harvest an ear of golden corn.", id = "Tanam bibit ini untuk memanen tongkol berbiji kuning keemasan.", Values = { id = "Tanam bibit ini untuk memanen tongkol berbiji kuning keemasan." } }, -- chatgpt-deskripsi-bibit-20261227.md
	{ Key = "desc_Stroberi", Source = "This tiny seed grows red strawberries with seeds on the outside.", id = "Bibit mungil ini menghasilkan stroberi merah dengan biji di permukaannya.", Values = { id = "Bibit mungil ini menghasilkan stroberi merah dengan biji di permukaannya." } }, -- chatgpt-deskripsi-bibit-20261227.md
	{ Key = "desc_Labu", Source = "Plant this seed to harvest a round pumpkin with a ridged rind.", id = "Tanam bibit ini untuk memanen labu bulat dengan kulit berlekuk.", Values = { id = "Tanam bibit ini untuk memanen labu bulat dengan kulit berlekuk." } }, -- chatgpt-deskripsi-bibit-20261227.md
	{ Key = "desc_Semangka", Source = "This seed grows a refreshing watermelon with green skin and red flesh.", id = "Bibit ini tumbuh jadi semangka berkulit hijau dengan daging merah segar.", Values = { id = "Bibit ini tumbuh jadi semangka berkulit hijau dengan daging merah segar." } }, -- chatgpt-deskripsi-bibit-20261227.md
	{ Key = "desc_Cabai", Source = "This seed grows slender, spicy red peppers.", id = "Bibit ini menghasilkan cabai merah yang ramping dan pedas.", Values = { id = "Bibit ini menghasilkan cabai merah yang ramping dan pedas." } }, -- chatgpt-deskripsi-bibit-20261227.md
	{ Key = "rarity_Biasa", Source = "Common", id = "Biasa", Values = { id = "Biasa" } }, -- chatgpt-deskripsi-bibit-20261227.md
	{ Key = "rarity_Langka", Source = "Rare", id = "Langka", Values = { id = "Langka" } }, -- chatgpt-deskripsi-bibit-20261227.md
	{ Key = "rarity_Epik", Source = "Epic", id = "Epik", Values = { id = "Epik" } }, -- chatgpt-deskripsi-bibit-20261227.md
	{ Key = "rarity_Legenda", Source = "Legendary", id = "Legenda", Values = { id = "Legenda" } }, -- chatgpt-deskripsi-bibit-20261227.md
	{ Key = "shop_seed_info", Source = "{time} · Sells for {sell} coins", id = "{time} · Jual {sell} koin", Values = { id = "{time} · Jual {sell} koin" } }, -- chatgpt-deskripsi-bibit-20261227.md
	{ Key = "tool_shop_title", Source = "Tool Shop", id = "Toko Alat", Values = { id = "Toko Alat" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "tool_buy", Source = "Buy", id = "Beli", Values = { id = "Beli" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "tool_use", Source = "Use", id = "Pakai", Values = { id = "Pakai" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "tool_sprinkler", Source = "Sprinkler", id = "Sprinkler", Values = { id = "Sprinkler" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "tool_sprinkler_desc", Source = "Helps crops grow faster.", id = "Bikin tanaman tumbuh lebih cepat.", Values = { id = "Bikin tanaman tumbuh lebih cepat." } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "tool_fertilizer", Source = "Fertilizer", id = "Pupuk", Values = { id = "Pupuk" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "tool_fertilizer_desc", Source = "Boosts the chance of crop mutations.", id = "Tingkatkan peluang tanaman bermutasi.", Values = { id = "Tingkatkan peluang tanaman bermutasi." } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "tool_potion", Source = "Potion", id = "Ramuan", Values = { id = "Ramuan" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "tool_potion_desc", Source = "Gives crops a temporary effect.", id = "Beri tanaman efek sementara.", Values = { id = "Beri tanaman efek sementara." } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "tool_watering_can", Source = "Watering Can", id = "Kaleng Siram", Values = { id = "Kaleng Siram" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "tool_watering_can_desc", Source = "Water your crops.", id = "Siram tanamanmu.", Values = { id = "Siram tanamanmu." } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "odds_fertilizer", Source = "Mutation chances with fertilizer", id = "Peluang mutasi dengan pupuk", Values = { id = "Peluang mutasi dengan pupuk" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "odds_random_seed", Source = "Chance for each seed", id = "Peluang tiap bibit", Values = { id = "Peluang tiap bibit" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "odds_percent", Source = "{item} · {chance}%", id = "{item} · {chance}%", Values = { id = "{item} · {chance}%" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "daily_title", Source = "Daily Rewards", id = "Hadiah Harian", Values = { id = "Hadiah Harian" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "daily_day_1", Source = "Day 1", id = "Hari 1", Values = { id = "Hari 1" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "daily_day_2", Source = "Day 2", id = "Hari 2", Values = { id = "Hari 2" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "daily_day_3", Source = "Day 3", id = "Hari 3", Values = { id = "Hari 3" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "daily_day_4", Source = "Day 4", id = "Hari 4", Values = { id = "Hari 4" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "daily_day_5", Source = "Day 5", id = "Hari 5", Values = { id = "Hari 5" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "daily_day_6", Source = "Day 6", id = "Hari 6", Values = { id = "Hari 6" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "daily_day_7", Source = "Day 7", id = "Hari 7", Values = { id = "Hari 7" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "daily_claim", Source = "Claim", id = "Klaim", Values = { id = "Klaim" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "daily_claimed", Source = "Claimed", id = "Sudah diklaim", Values = { id = "Sudah diklaim" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "daily_reward_diamonds", Source = "+{count} Diamonds", id = "+{count} Berlian", Values = { id = "+{count} Berlian" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "notice_tool_active", Source = "This tool is still active.", id = "Alat ini masih aktif.", Values = { id = "Alat ini masih aktif." } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "notice_out_of_stock", Source = "Out of stock!", id = "Stok habis!", Values = { id = "Stok habis!" } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "notice_daily_limit", Source = "Daily limit reached.", id = "Batas harian tercapai.", Values = { id = "Batas harian tercapai." } }, -- chatgpt-lokalisasi-fase2-20261227.md
	{ Key = "ach_plant_first_name", Source = "Si Kecil Tertanam", id = "Si Kecil Tertanam", Values = { id = "Si Kecil Tertanam" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_plant_first_desc", Source = "Tanam bibit pertamamu.", id = "Tanam bibit pertamamu.", Values = { id = "Tanam bibit pertamamu." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_plant_10_name", Source = "Sepuluh Tunas", id = "Sepuluh Tunas", Values = { id = "Sepuluh Tunas" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_plant_10_desc", Source = "Tanam 10 bibit.", id = "Tanam 10 bibit.", Values = { id = "Tanam 10 bibit." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_plant_100_name", Source = "Tangan Hijau", id = "Tangan Hijau", Values = { id = "Tangan Hijau" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_plant_100_desc", Source = "Tanam 100 bibit.", id = "Tanam 100 bibit.", Values = { id = "Tanam 100 bibit." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_plant_1000_name", Source = "Kebun Seribu Tunas", id = "Kebun Seribu Tunas", Values = { id = "Kebun Seribu Tunas" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_plant_1000_desc", Source = "Tanam 1.000 bibit.", id = "Tanam 1.000 bibit.", Values = { id = "Tanam 1.000 bibit." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_harvest_first_name", Source = "Panen Perdana", id = "Panen Perdana", Values = { id = "Panen Perdana" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_harvest_first_desc", Source = "Panen tanaman pertamamu.", id = "Panen tanaman pertamamu.", Values = { id = "Panen tanaman pertamamu." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_harvest_100_name", Source = "Keranjang Penuh", id = "Keranjang Penuh", Values = { id = "Keranjang Penuh" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_harvest_100_desc", Source = "Panen 100 tanaman.", id = "Panen 100 tanaman.", Values = { id = "Panen 100 tanaman." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_harvest_1000_name", Source = "Panen Sampai Lupa", id = "Panen Sampai Lupa", Values = { id = "Panen Sampai Lupa" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_harvest_1000_desc", Source = "Panen 1.000 tanaman.", id = "Panen 1.000 tanaman.", Values = { id = "Panen 1.000 tanaman." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_mutation_first_name", Source = "Kejutan di Kebun", id = "Kejutan di Kebun", Values = { id = "Kejutan di Kebun" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_mutation_first_desc", Source = "Dapatkan mutasi pertamamu.", id = "Dapatkan mutasi pertamamu.", Values = { id = "Dapatkan mutasi pertamamu." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_mutation_5_name", Source = "Lima Rasa Kejutan", id = "Lima Rasa Kejutan", Values = { id = "Lima Rasa Kejutan" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_mutation_5_desc", Source = "Kumpulkan 5 jenis mutasi berbeda.", id = "Kumpulkan 5 jenis mutasi berbeda.", Values = { id = "Kumpulkan 5 jenis mutasi berbeda." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_mutation_10_name", Source = "Ahli Mutasi", id = "Ahli Mutasi", Values = { id = "Ahli Mutasi" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_mutation_10_desc", Source = "Kumpulkan 10 jenis mutasi berbeda.", id = "Kumpulkan 10 jenis mutasi berbeda.", Values = { id = "Kumpulkan 10 jenis mutasi berbeda." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_coins_1000_name", Source = "Celengan Pertama", id = "Celengan Pertama", Values = { id = "Celengan Pertama" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_coins_1000_desc", Source = "Raih total 1.000 koin dari bermain.", id = "Raih total 1.000 koin dari bermain.", Values = { id = "Raih total 1.000 koin dari bermain." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_coins_100000_name", Source = "Celengan Berat", id = "Celengan Berat", Values = { id = "Celengan Berat" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_coins_100000_desc", Source = "Raih total 100.000 koin dari bermain.", id = "Raih total 100.000 koin dari bermain.", Values = { id = "Raih total 100.000 koin dari bermain." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_coins_1000000_name", Source = "Jutawan Kebun", id = "Jutawan Kebun", Values = { id = "Jutawan Kebun" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_coins_1000000_desc", Source = "Raih total 1 juta koin dari bermain.", id = "Raih total 1 juta koin dari bermain.", Values = { id = "Raih total 1 juta koin dari bermain." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_coins_10000000_name", Source = "Gudang Koin", id = "Gudang Koin", Values = { id = "Gudang Koin" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_coins_10000000_desc", Source = "Raih total 10 juta koin dari bermain.", id = "Raih total 10 juta koin dari bermain.", Values = { id = "Raih total 10 juta koin dari bermain." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_coins_100000000_name", Source = "Koin Segudang", id = "Koin Segudang", Values = { id = "Koin Segudang" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_coins_100000000_desc", Source = "Raih total 100 juta koin dari bermain.", id = "Raih total 100 juta koin dari bermain.", Values = { id = "Raih total 100 juta koin dari bermain." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_trade_first_name", Source = "Tukar Yuk!", id = "Tukar Yuk!", Values = { id = "Tukar Yuk!" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_trade_first_desc", Source = "Selesaikan pertukaran pertamamu.", id = "Selesaikan pertukaran pertamamu.", Values = { id = "Selesaikan pertukaran pertamamu." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_trade_10_name", Source = "Teman Tukar", id = "Teman Tukar", Values = { id = "Teman Tukar" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_trade_10_desc", Source = "Selesaikan 10 pertukaran.", id = "Selesaikan 10 pertukaran.", Values = { id = "Selesaikan 10 pertukaran." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_stall_open_name", Source = "Lapak Buka!", id = "Lapak Buka!", Values = { id = "Lapak Buka!" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_stall_open_desc", Source = "Buka lapak jual untuk pertama kali.", id = "Buka lapak jual untuk pertama kali.", Values = { id = "Buka lapak jual untuk pertama kali." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_sell_100_name", Source = "Laris Manis", id = "Laris Manis", Values = { id = "Laris Manis" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_sell_100_desc", Source = "Jual total 100 barang.", id = "Jual total 100 barang.", Values = { id = "Jual total 100 barang." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_rank_top_10_name", Source = "Sepuluh Teratas", id = "Sepuluh Teratas", Values = { id = "Sepuluh Teratas" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_rank_top_10_desc", Source = "Masuk 10 besar papan peringkat.", id = "Masuk 10 besar papan peringkat.", Values = { id = "Masuk 10 besar papan peringkat." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_forest_enter_name", Source = "Langkah ke Rimba", id = "Langkah ke Rimba", Values = { id = "Langkah ke Rimba" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_forest_enter_desc", Source = "Masuk hutan untuk pertama kali.", id = "Masuk hutan untuk pertama kali.", Values = { id = "Masuk hutan untuk pertama kali." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_mutants_10_name", Source = "Penjaga Rimba", id = "Penjaga Rimba", Values = { id = "Penjaga Rimba" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_mutants_10_desc", Source = "Kalahkan 10 mutan di hutan.", id = "Kalahkan 10 mutan di hutan.", Values = { id = "Kalahkan 10 mutan di hutan." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_bear_boss_name", Source = "Beruang Takluk", id = "Beruang Takluk", Values = { id = "Beruang Takluk" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_bear_boss_desc", Source = "Kalahkan bos beruang di hutan.", id = "Kalahkan bos beruang di hutan.", Values = { id = "Kalahkan bos beruang di hutan." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_rare_loot_5_name", Source = "Harta Rimba", id = "Harta Rimba", Values = { id = "Harta Rimba" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_rare_loot_5_desc", Source = "Kumpulkan 5 barang jarahan langka di hutan.", id = "Kumpulkan 5 barang jarahan langka di hutan.", Values = { id = "Kumpulkan 5 barang jarahan langka di hutan." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_clear_areas_name", Source = "Rimba Tuntas", id = "Rimba Tuntas", Values = { id = "Rimba Tuntas" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_clear_areas_desc", Source = "Selesaikan semua area di hutan.", id = "Selesaikan semua area di hutan.", Values = { id = "Selesaikan semua area di hutan." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_seeds_10_name", Source = "Kantong Bibit", id = "Kantong Bibit", Values = { id = "Kantong Bibit" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_seeds_10_desc", Source = "Catat 10 jenis bibit unik di koleksimu.", id = "Catat 10 jenis bibit unik di koleksimu.", Values = { id = "Catat 10 jenis bibit unik di koleksimu." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_seeds_20_name", Source = "Tas Bibit", id = "Tas Bibit", Values = { id = "Tas Bibit" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_seeds_20_desc", Source = "Catat 20 jenis bibit unik di koleksimu.", id = "Catat 20 jenis bibit unik di koleksimu.", Values = { id = "Catat 20 jenis bibit unik di koleksimu." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_seeds_30_name", Source = "Gudang Bibit", id = "Gudang Bibit", Values = { id = "Gudang Bibit" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_seeds_30_desc", Source = "Catat 30 jenis bibit unik di koleksimu.", id = "Catat 30 jenis bibit unik di koleksimu.", Values = { id = "Catat 30 jenis bibit unik di koleksimu." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_seeds_common_all_name", Source = "Pencinta Bibit Biasa", id = "Pencinta Bibit Biasa", Values = { id = "Pencinta Bibit Biasa" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_seeds_common_all_desc", Source = "Lengkapi koleksi semua bibit kategori Biasa.", id = "Lengkapi koleksi semua bibit kategori Biasa.", Values = { id = "Lengkapi koleksi semua bibit kategori Biasa." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_seeds_all_name", Source = "Kolektor Sejati", id = "Kolektor Sejati", Values = { id = "Kolektor Sejati" } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "ach_seeds_all_desc", Source = "Lengkapi koleksi bibit hingga 100%.", id = "Lengkapi koleksi bibit hingga 100%.", Values = { id = "Lengkapi koleksi bibit hingga 100%." } }, -- chatgpt-strings-achievement-20261227.md
	{ Key = "restock_timer", Source = "New tool stock in {time}", id = "Stok alat baru dalam {time}", Values = { id = "Stok alat baru dalam {time}" } }, -- chatgpt-strings-fase2-toko-20261227.md
	{ Key = "restock_now", Source = "New stock is here!", id = "Stok baru tersedia!", Values = { id = "Stok baru tersedia!" } }, -- chatgpt-strings-fase2-toko-20261227.md
	{ Key = "skip_restock", Source = "Restock now — 15 💎", id = "Isi ulang stok — 15 💎", Values = { id = "Isi ulang stok — 15 💎" } }, -- chatgpt-strings-fase2-toko-20261227.md
	{ Key = "buy_confirm", Source = "Buy {item} for {cost}?", id = "Beli {item} seharga {cost}?", Values = { id = "Beli {item} seharga {cost}?" } }, -- chatgpt-strings-fase2-toko-20261227.md
	{ Key = "sell_confirm", Source = "Sell all for {total} coins?", id = "Jual semua seharga {total} koin?", Values = { id = "Jual semua seharga {total} koin?" } }, -- chatgpt-strings-fase2-toko-20261227.md
	{ Key = "antilock_free", Source = "You got 1 free {seed}!", id = "Kamu dapat 1 {seed} gratis!", Values = { id = "Kamu dapat 1 {seed} gratis!" } }, -- chatgpt-strings-fase2-toko-20261227.md
	{ Key = "cap_warn", Source = "Inventory almost full ({n}/500)", id = "Inventori hampir penuh ({n}/500)", Values = { id = "Inventori hampir penuh ({n}/500)" } }, -- chatgpt-strings-fase2-toko-20261227.md
	{ Key = "upgrade_confirm", Source = "Add {n} plots for {cost} coins?", id = "Tambah {n} petak seharga {cost} koin?", Values = { id = "Tambah {n} petak seharga {cost} koin?" } }, -- chatgpt-strings-fase2-toko-20261227.md
	{ Key = "upgrade_done", Source = "Now you have {cap} plots!", id = "Sekarang kamu punya {cap} petak!", Values = { id = "Sekarang kamu punya {cap} petak!" } }, -- chatgpt-strings-fase2-toko-20261227.md
	{ Key = "comp_title", Source = "Weekly Competition", id = "Kompetisi Mingguan", Values = { id = "Kompetisi Mingguan" } }, -- chatgpt-strings-kompetisi-20261227.md
	{ Key = "comp_lock", Source = "Special plot locks in {time}", id = "Petak spesial dikunci dalam {time}", Values = { id = "Petak spesial dikunci dalam {time}" } }, -- chatgpt-strings-kompetisi-20261227.md
	{ Key = "comp_locked", Source = "Special plot is locked!", id = "Petak spesial terkunci!", Values = { id = "Petak spesial terkunci!" } }, -- chatgpt-strings-kompetisi-20261227.md
	{ Key = "comp_judging", Source = "Judging in progress…", id = "Sedang dinilai…", Values = { id = "Sedang dinilai…" } }, -- chatgpt-strings-kompetisi-20261227.md
	{ Key = "comp_result", Source = "This week's results!", id = "Hasil minggu ini!", Values = { id = "Hasil minggu ini!" } }, -- chatgpt-strings-kompetisi-20261227.md
	{ Key = "comp_rank", Source = "Rank #{n}", id = "Peringkat #{n}", Values = { id = "Peringkat #{n}" } }, -- chatgpt-strings-kompetisi-20261227.md
	{ Key = "comp_reward", Source = "Reward: {coins} coins + {diamonds} 💎", id = "Hadiah: {coins} koin + {diamonds} 💎", Values = { id = "Hadiah: {coins} koin + {diamonds} 💎" } }, -- chatgpt-strings-kompetisi-20261227.md
	{ Key = "comp_participate", Source = "Participation reward: 5 💎", id = "Hadiah partisipasi: 5 💎", Values = { id = "Hadiah partisipasi: 5 💎" } }, -- chatgpt-strings-kompetisi-20261227.md
	{ Key = "lb_local", Source = "Local (Server)", id = "Lokal (Server)", Values = { id = "Lokal (Server)" } }, -- chatgpt-strings-kompetisi-20261227.md
	{ Key = "lb_asia", Source = "Asia", id = "Asia", Values = { id = "Asia" } }, -- chatgpt-strings-kompetisi-20261227.md
	{ Key = "lb_global", Source = "Global", id = "Global", Values = { id = "Global" } }, -- chatgpt-strings-kompetisi-20261227.md
	{ Key = "bracket_perunggu", Source = "Bronze", id = "Perunggu", Values = { id = "Perunggu" } }, -- chatgpt-strings-kompetisi-20261227.md
	{ Key = "bracket_perak", Source = "Silver", id = "Perak", Values = { id = "Perak" } }, -- chatgpt-strings-kompetisi-20261227.md
	{ Key = "bracket_emas", Source = "Gold", id = "Emas", Values = { id = "Emas" } }, -- chatgpt-strings-kompetisi-20261227.md
	{ Key = "bracket_berlian", Source = "Diamond", id = "Berlian", Values = { id = "Berlian" } }, -- chatgpt-strings-kompetisi-20261227.md
	{ Key = "bracket_master", Source = "Master", id = "Master", Values = { id = "Master" } }, -- chatgpt-strings-kompetisi-20261227.md
	{ Key = "comp_new_week", Source = "New week! Plant your favorite seed!", id = "Minggu baru! Tanam bibit andalanmu!", Values = { id = "Minggu baru! Tanam bibit andalanmu!" } }, -- chatgpt-strings-kompetisi-20261227.md
	{ Key = "comp_score", Source = "Score: {score}", id = "Skor: {score}", Values = { id = "Skor: {score}" } }, -- chatgpt-strings-kompetisi-20261227.md
	{ Key = "err_money", Source = "Not enough coins!", id = "Koin kurang!", Values = { id = "Koin kurang!" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "err_cap", Source = "All plots full!", id = "Petak penuh!", Values = { id = "Petak penuh!" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "err_noseed", Source = "Pick a seed first.", id = "Pilih bibit dulu.", Values = { id = "Pilih bibit dulu." } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "err_notready", Source = "Not ready to harvest.", id = "Belum siap panen.", Values = { id = "Belum siap panen." } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "err_far", Source = "Come a little closer!", id = "Mendekat dulu, ya!", Values = { id = "Mendekat dulu, ya!" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "err_stock", Source = "Out of stock!", id = "Stok habis!", Values = { id = "Stok habis!" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "err_max", Source = "Bag full!", id = "Tas penuh!", Values = { id = "Tas penuh!" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "err_bad", Source = "Invalid selection.", id = "Pilihan tidak valid.", Values = { id = "Pilihan tidak valid." } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "err_nothing", Source = "Nothing to sell yet.", id = "Belum ada yang bisa dijual.", Values = { id = "Belum ada yang bisa dijual." } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "act_harvest", Source = "Harvest", id = "Panen", Values = { id = "Panen" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "act_upgrade", Source = "Add {n} plots — {cost} coins", id = "Tambah {n} petak — {cost} koin", Values = { id = "Tambah {n} petak — {cost} koin" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "act_sell", Source = "Sell All", id = "Jual Semua", Values = { id = "Jual Semua" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "obj_ready", Source = "Ready to harvest!", id = "Siap panen!", Values = { id = "Siap panen!" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "obj_noseed", Source = "Pick a seed first", id = "Pilih bibit dulu", Values = { id = "Pilih bibit dulu" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "hud_bag", Source = "Bag ({n})", id = "Tas ({n})", Values = { id = "Tas ({n})" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "hud_plants", Source = "{planted}/{cap} crops", id = "{planted}/{cap} tanaman", Values = { id = "{planted}/{cap} tanaman" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "hud_capmax", Source = "Max Plots!", id = "Petak Maks!", Values = { id = "Petak Maks!" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "tut_0", Source = "Buy seeds at the shop!", id = "Beli bibit di Toko!", Values = { id = "Beli bibit di Toko!" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "tut_1", Source = "Harvest your crops!", id = "Panen tanamanmu!", Values = { id = "Panen tanamanmu!" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "tut_2", Source = "Sell crops at the stall!", id = "Jual panen di Lapak!", Values = { id = "Jual panen di Lapak!" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "tut_3", Source = "Buy more seeds!", id = "Beli bibit lagi!", Values = { id = "Beli bibit lagi!" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "bag_title", Source = "Harvest Bag", id = "Tas Panen", Values = { id = "Tas Panen" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "bag_empty", Source = "No crops yet", id = "Belum ada panenan", Values = { id = "Belum ada panenan" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "bag_value", Source = "{n} coins", id = "{n} koin", Values = { id = "{n} koin" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "seed_Wortel", Source = "Carrot", id = "Wortel", Values = { id = "Wortel" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "seed_Tomat", Source = "Tomato", id = "Tomat", Values = { id = "Tomat" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "seed_Jagung", Source = "Corn", id = "Jagung", Values = { id = "Jagung" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "seed_Stroberi", Source = "Strawberry", id = "Stroberi", Values = { id = "Stroberi" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "seed_Labu", Source = "Pumpkin", id = "Labu", Values = { id = "Labu" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "seed_Semangka", Source = "Watermelon", id = "Semangka", Values = { id = "Semangka" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "seed_Cabai", Source = "Chili Pepper", id = "Cabai", Values = { id = "Cabai" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "mut_basah", Source = "Wet", id = "Basah", Values = { id = "Basah" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "mut_beku", Source = "Frozen", id = "Beku", Values = { id = "Beku" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "mut_listrik", Source = "Electric", id = "Listrik", Values = { id = "Listrik" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "mut_emas", Source = "Golden", id = "Emas", Values = { id = "Emas" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "mut_pelangi", Source = "Rainbow", id = "Pelangi", Values = { id = "Pelangi" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "mut_harvest", Source = "{seed}: {mutations}!", id = "{seed}: {mutations}!", Values = { id = "{seed}: {mutations}!" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "mut_weather", Source = "Weather bonus: {n}× {mutation}!", id = "{n}× {mutation} dari cuaca!", Values = { id = "{n}× {mutation} dari cuaca!" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "band_N", Source = "Normal", id = "Normal", Values = { id = "Normal" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "band_B", Source = "Large", id = "Besar", Values = { id = "Besar" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "band_R", Source = "Giant", id = "Raksasa", Values = { id = "Raksasa" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "kg", Source = "{n} kg", id = "{n} kg", Values = { id = "{n} kg" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "wx_now", Source = "{cuaca}: {mutasi} ×{mult} — {sisa}", id = "{cuaca}: {mutasi} ×{mult} — {sisa}", Values = { id = "{cuaca}: {mutasi} ×{mult} — {sisa}" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "wx_soon", Source = "{cuaca} in {sisa}", id = "{cuaca} dalam {sisa}", Values = { id = "{cuaca} dalam {sisa}" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "shop_title", Source = "Seed Shop", id = "Toko Bibit", Values = { id = "Toko Bibit" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "shop_restock", Source = "Restock in {waktu}", id = "Stok baru dalam {waktu}", Values = { id = "Stok baru dalam {waktu}" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "sell_total", Source = "Sold for {n} coins", id = "Dijual: {n} koin", Values = { id = "Dijual: {n} koin" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "sell_mutated", Source = "Mutated: {n}", id = "{n} bermutasi", Values = { id = "{n} bermutasi" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "act_plant", Source = "Plant", id = "Tanam", Values = { id = "Tanam" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "act_close", Source = "Close", id = "Tutup", Values = { id = "Tutup" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "mut_bintang", Source = "Star", id = "Bintang", Values = { id = "Bintang" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "wx_hujan", Source = "Rain", id = "Hujan", Values = { id = "Hujan" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "wx_badai", Source = "Storm", id = "Badai", Values = { id = "Badai" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "wx_salju", Source = "Snow", id = "Salju", Values = { id = "Salju" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "wx_meteor", Source = "Meteor Shower", id = "Meteor", Values = { id = "Meteor" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "sell_title", Source = "Sell Stall", id = "Lapak Jual", Values = { id = "Lapak Jual" } }, -- chatgpt-strings-lengkap-20261227.md
	{ Key = "mut_raksasa", Source = "Giant", id = "Raksasa", Values = { id = "Raksasa" } }, -- chatgpt-strings-mutasi-cuaca-20261227.md
	{ Key = "mut_double", Source = "Twin", id = "Kembar", Values = { id = "Kembar" } }, -- chatgpt-strings-mutasi-cuaca-20261227.md
	{ Key = "mut_desc_basah", Source = "Rain-soaked crops sell for more!", id = "Terkena hujan dan laku lebih mahal!", Values = { id = "Terkena hujan dan laku lebih mahal!" } }, -- chatgpt-strings-mutasi-cuaca-20261227.md
	{ Key = "mut_desc_beku", Source = "Icy crops sell for more!", id = "Berlapis es dan laku lebih mahal!", Values = { id = "Berlapis es dan laku lebih mahal!" } }, -- chatgpt-strings-mutasi-cuaca-20261227.md
	{ Key = "mut_desc_listrik", Source = "Sparkling crops sell for more!", id = "Berkilat dan laku lebih mahal!", Values = { id = "Berkilat dan laku lebih mahal!" } }, -- chatgpt-strings-mutasi-cuaca-20261227.md
	{ Key = "mut_desc_emas", Source = "Rare crops with a golden shine!", id = "Langka dan berkilau keemasan!", Values = { id = "Langka dan berkilau keemasan!" } }, -- chatgpt-strings-mutasi-cuaca-20261227.md
	{ Key = "mut_desc_pelangi", Source = "Super rare and full of color!", id = "Super langka dan penuh warna!", Values = { id = "Super langka dan penuh warna!" } }, -- chatgpt-strings-mutasi-cuaca-20261227.md
	{ Key = "mut_desc_raksasa", Source = "Jumbo size, extra weight!", id = "Ukurannya jumbo, bobotnya ekstra!", Values = { id = "Ukurannya jumbo, bobotnya ekstra!" } }, -- chatgpt-strings-mutasi-cuaca-20261227.md
	{ Key = "mut_announce", Source = "🌟 {player} got the {mut} mutation on {seed}!", id = "🌟 {player} mendapat mutasi {mut} pada {seed}!", Values = { id = "🌟 {player} mendapat mutasi {mut} pada {seed}!" } }, -- chatgpt-strings-mutasi-cuaca-20261227.md
	{ Key = "wx_rain", Source = "☔ Rain! Crops can gain the Wet mutation.", id = "☔ Hujan! Tanaman bisa mendapat mutasi Basah.", Values = { id = "☔ Hujan! Tanaman bisa mendapat mutasi Basah." } }, -- chatgpt-strings-mutasi-cuaca-20261227.md
	{ Key = "wx_storm", Source = "⛈️ Storm! Crops can gain the Electric mutation.", id = "⛈️ Badai! Tanaman bisa mendapat mutasi Listrik.", Values = { id = "⛈️ Badai! Tanaman bisa mendapat mutasi Listrik." } }, -- chatgpt-strings-mutasi-cuaca-20261227.md
	{ Key = "wx_meteor_banner", Source = "☄️ Meteor shower! Crops can gain the Star mutation.", id = "☄️ Hujan meteor! Tanaman bisa mendapat mutasi Bintang.", Values = { id = "☄️ Hujan meteor! Tanaman bisa mendapat mutasi Bintang." } }, -- chatgpt-strings-mutasi-cuaca-20261227.md
	{ Key = "wx_clear", Source = "☀️ Clear skies! Time to garden.", id = "☀️ Cerah! Waktunya berkebun.", Values = { id = "☀️ Cerah! Waktunya berkebun." } }, -- chatgpt-strings-mutasi-cuaca-20261227.md
	{ Key = "wx_change", Source = "Weather changes in {time}…", id = "Cuaca berubah dalam {time}…", Values = { id = "Cuaca berubah dalam {time}…" } }, -- chatgpt-strings-mutasi-cuaca-20261227.md
	{ Key = "on_welcome", Source = "Selamat datang! Pak Tani di sini. Kita mulai dari bibit, nanti kebunmu ramai sendiri!", id = "Selamat datang! Pak Tani di sini. Kita mulai dari bibit, nanti kebunmu ramai sendiri!", Values = { id = "Selamat datang! Pak Tani di sini. Kita mulai dari bibit, nanti kebunmu ramai sendiri!" } }, -- chatgpt-strings-onboarding-20261227.md
	{ Key = "on_plot", Source = "Ini kebunmu! Lihat tanah kosong itu? Di situlah kita mulai.", id = "Ini kebunmu! Lihat tanah kosong itu? Di situlah kita mulai.", Values = { id = "Ini kebunmu! Lihat tanah kosong itu? Di situlah kita mulai." } }, -- chatgpt-strings-onboarding-20261227.md
	{ Key = "on_buy_first", Source = "Yuk, ke Toko Bibit. Pilih bibit pertamamu, Pak Tani tunggu di sini.", id = "Yuk, ke Toko Bibit. Pilih bibit pertamamu, Pak Tani tunggu di sini.", Values = { id = "Yuk, ke Toko Bibit. Pilih bibit pertamamu, Pak Tani tunggu di sini." } }, -- chatgpt-strings-onboarding-20261227.md
	{ Key = "on_plant", Source = "Pilih bibit dari Tas, lalu tanam di tempat kosong di kebunmu.", id = "Pilih bibit dari Tas, lalu tanam di tempat kosong di kebunmu.", Values = { id = "Pilih bibit dari Tas, lalu tanam di tempat kosong di kebunmu." } }, -- chatgpt-strings-onboarding-20261227.md
	{ Key = "on_water", Source = "Haus juga tanamanmu! Pilih Kaleng Siram, lalu pakai di tanamanmu.", id = "Haus juga tanamanmu! Pilih Kaleng Siram, lalu pakai di tanamanmu.", Values = { id = "Haus juga tanamanmu! Pilih Kaleng Siram, lalu pakai di tanamanmu." } }, -- chatgpt-strings-onboarding-20261227.md
	{ Key = "on_grow", Source = "Lihat hitung mundurnya. Kalau sudah habis, tanamanmu siap dipanen!", id = "Lihat hitung mundurnya. Kalau sudah habis, tanamanmu siap dipanen!", Values = { id = "Lihat hitung mundurnya. Kalau sudah habis, tanamanmu siap dipanen!" } }, -- chatgpt-strings-onboarding-20261227.md
	{ Key = "on_harvest", Source = "Sudah matang! Pilih tanamanmu, lalu tekan Panen.", id = "Sudah matang! Pilih tanamanmu, lalu tekan Panen.", Values = { id = "Sudah matang! Pilih tanamanmu, lalu tekan Panen." } }, -- chatgpt-strings-onboarding-20261227.md
	{ Key = "on_sell", Source = "Bawa hasil panen ke Lapak Jual. Tekan Jual Semua kalau kamu mau menukar isi Tas Panen dengan koin.", id = "Bawa hasil panen ke Lapak Jual. Tekan Jual Semua kalau kamu mau menukar isi Tas Panen dengan koin.", Values = { id = "Bawa hasil panen ke Lapak Jual. Tekan Jual Semua kalau kamu mau menukar isi Tas Panen dengan koin." } }, -- chatgpt-strings-onboarding-20261227.md
	{ Key = "on_buy_again", Source = "Tanam, panen, jual. Nah, sekarang pakai koinmu buat beli bibit lagi!", id = "Tanam, panen, jual. Nah, sekarang pakai koinmu buat beli bibit lagi!", Values = { id = "Tanam, panen, jual. Nah, sekarang pakai koinmu buat beli bibit lagi!" } }, -- chatgpt-strings-onboarding-20261227.md
	{ Key = "on_daily", Source = "Buka Misi, lalu pilih Harian. Ada tantangan baru buat kebunmu!", id = "Buka Misi, lalu pilih Harian. Ada tantangan baru buat kebunmu!", Values = { id = "Buka Misi, lalu pilih Harian. Ada tantangan baru buat kebunmu!" } }, -- chatgpt-strings-onboarding-20261227.md
	{ Key = "on_code", Source = "Nih, kode dari Pak Tani: SEEDHUNT1. Masukkan di menu Kode!", id = "Nih, kode dari Pak Tani: SEEDHUNT1. Masukkan di menu Kode!", Values = { id = "Nih, kode dari Pak Tani: SEEDHUNT1. Masukkan di menu Kode!" } }, -- chatgpt-strings-onboarding-20261227.md
} :: { LocalizationEntry }

function LocalizationEntries.getEntriesForRoblox(): { { Key: string, Source: string, Values: { [string]: string } } }
	local result: { { Key: string, Source: string, Values: { [string]: string } } } = {}
	for _, entry in LocalizationEntries.Entries do
		table.insert(result, {
			Key = entry.Key,
			Source = entry.Source,
			Values = entry.Values,
		})
	end
	return result
end

function LocalizationEntries.applyToTable(localizationTable: LocalizationTable): ()
	-- Rojo wired: ReplicatedStorage.Shared / ServerScriptService.SeedHunt
	localizationTable:SetEntries(LocalizationEntries.getEntriesForRoblox() :: any)
end

do
	local seen: { [string]: boolean } = {}
	for _, entry in LocalizationEntries.Entries do
		assert(entry.Key ~= "", "Empty localization key")
		assert(not seen[entry.Key], "Duplicate localization key: " .. entry.Key)
		seen[entry.Key] = true
		assert(entry.Values.id == entry.id, "Mismatched id value for " .. entry.Key)
	end
end

return LocalizationEntries
