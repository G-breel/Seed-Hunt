# Seed Hunt — Audit Key UI Ronde 10

Cakupan: 17 layar dari [spesifikasi ForgeGUI](chatgpt-ui-spec-20261227.md) dan label umum. Spesifikasi menyebut komponen layar dalam bentuk prose, jadi daftar ini adalah pemetaan key untuk integrasi, bukan hasil pemindaian UI yang sedang berjalan. Key yang sudah ada diperiksa terhadap paket teks dan CSV, sedangkan yang belum ada ditambahkan ke CSV v2. Baris rujukan silang menunjukkan key yang digunakan ulang oleh lebih dari satu layar.

CSV v2 berisi 419 key unik: 312 key asal dan 107 key BARU.

| Screen | Key yang dibutuhkan | Sudah ada di v1? | ID (jika belum) | EN (jika belum) |
|---|---|---|---|---|
| Umum | `act_close` | Ada | — | — |
| Umum | `ui_player` | Belum · BARU | Pemain | Player |
| Umum | `ui_loading` | Belum · BARU | Memuat… | Loading… |
| Umum | `ui_cancel` | Belum · BARU | Batal | Cancel |
| Umum | `ui_done` | Belum · BARU | Selesai | Done |
| Umum | `ui_progress_count` | Belum · BARU | {current}/{total} | {current}/{total} |
| Umum | `ui_price_coins` | Belum · BARU | {cost} koin | {cost} coins |
| Umum | `ui_owned` | Belum · BARU | Dimiliki | Owned |
| Umum | `ui_status_active` | Belum · BARU | Aktif | On |
| Umum | `ui_status_inactive` | Belum · BARU | Nonaktif | Off |
| Umum | `ui_select_item` | Belum · BARU | Pilih barang | Select an item |
| HUD | `hud_bag`, `hud_plants`, `hud_capmax`, `act_harvest`, `act_plant`, `shop_title`, `tool_shop_title`, `daily_title` | Ada | — | — |
| HUD | `hud_label_coins` | Belum · BARU | Koin | Coins |
| HUD | `hud_label_diamonds` | Belum · BARU | Berlian | Diamonds |
| HUD | `hud_level` | Belum · BARU | Level {level} | Level {level} |
| HUD | `hud_xp` | Belum · BARU | {current}/{total} XP | {current}/{total} XP |
| HUD | `hud_minimap` | Belum · BARU | Peta Mini | Minimap |
| HUD | `hud_open_map` | Belum · BARU | Buka Peta | Open Map |
| HUD | `hud_nav_garden` | Belum · BARU | Kebun | Garden |
| Toko Bibit | `shop_title`, `shop_restock`, `tool_buy`, `shop_seed_info`, `buy_confirm`, `err_money`, `err_stock`, `err_max`, `odds_random_seed`, `odds_percent`, `seed_Wortel`, `seed_Tomat`, `seed_Jagung`, `seed_Stroberi`, `seed_Labu`, `seed_Semangka`, `seed_Cabai`, `rarity_Biasa`, `rarity_Langka`, `rarity_Epik`, `rarity_Legenda`, `desc_Wortel`, `desc_Tomat`, `desc_Jagung`, `desc_Stroberi`, `desc_Labu`, `desc_Semangka`, `desc_Cabai` | Ada | — | — |
| Toko Bibit | `shop_seed_owned` | Belum · BARU | Punya {count} | Owned: {count} |
| Toko Bibit | `shop_seed_stock` | Belum · BARU | Stok: {count} | In stock: {count} |
| Toko Alat | `tool_shop_title`, `tool_buy`, `tool_use`, `tool_sprinkler`, `tool_sprinkler_desc`, `tool_fertilizer`, `tool_fertilizer_desc`, `tool_potion`, `tool_potion_desc`, `tool_watering_can`, `tool_watering_can_desc`, `restock_timer`, `restock_now`, `skip_restock`, `notice_tool_active`, `notice_out_of_stock`, `notice_daily_limit`, `buy_confirm`, `err_money`, `err_max`, `odds_fertilizer`, `odds_percent`, `tool_watering_can_short`, `tool_watering_can_tooltip`, `tool_sprinkler_short`, `tool_sprinkler_tooltip`, `tool_basic_fertilizer_short`, `tool_basic_fertilizer_tooltip`, `tool_super_fertilizer_short`, `tool_super_fertilizer_tooltip`, `tool_luck_potion_short`, `tool_luck_potion_tooltip`, `tool_growth_potion_short`, `tool_growth_potion_tooltip`, `tool_shears_short`, `tool_shears_tooltip`, `tool_hoe_short`, `tool_hoe_tooltip` | Ada | — | — |
| Toko Alat | `tool_active_time` | Belum · BARU | Aktif: {time} | Active: {time} |
| Toko Alat | `tool_uses_left` | Belum · BARU | Sisa pakai: {count} | Uses left: {count} |
| Inventori | `bag_title`, `bag_empty`, `bag_value`, `act_plant`, `act_sell`, `tool_use`, `kg`, `cap_warn`, `err_max`, `seed_Wortel`, `seed_Tomat`, `seed_Jagung`, `seed_Stroberi`, `seed_Labu`, `seed_Semangka`, `seed_Cabai`, `rarity_Biasa`, `rarity_Langka`, `rarity_Epik`, `rarity_Legenda`, `band_N`, `band_B`, `band_R` | Ada | — | — |
| Inventori | `inventory_title` | Belum · BARU | Tas | Bag |
| Inventori | `inventory_tab_seeds` | Belum · BARU | Bibit | Seeds |
| Inventori | `inventory_tab_harvest` | Belum · BARU | Panen | Harvest |
| Inventori | `inventory_tab_tools` | Belum · BARU | Alat | Tools |
| Inventori | `inventory_empty_seeds` | Belum · BARU | Belum ada bibit. | No seeds yet. |
| Inventori | `inventory_empty_tools` | Belum · BARU | Belum ada alat. | No tools yet. |
| Inventori | `inventory_quantity` | Belum · BARU | Jumlah: {count} | Quantity: {count} |
| Ranking | `lb_local`, `lb_asia`, `lb_global`, `comp_rank`, `comp_score`, `bracket_perunggu`, `bracket_perak`, `bracket_emas`, `bracket_berlian`, `bracket_master` | Ada | — | — |
| Ranking | `lb_title` | Belum · BARU | Papan Peringkat | Leaderboard |
| Ranking | `lb_scope` | Belum · BARU | Wilayah | Region |
| Ranking | `lb_bracket_filter` | Belum · BARU | Bracket | Bracket |
| Ranking | `lb_own_rank` | Belum · BARU | Peringkatmu: #{rank} | Your rank: #{rank} |
| Ranking | `lb_no_rank` | Belum · BARU | Kamu belum masuk peringkat. | You aren't ranked yet. |
| Ranking | `lb_empty` | Belum · BARU | Belum ada peringkat. | No rankings yet. |
| Trade | `trade_title`, `trade_accept`, `trade_decline`, `trade_both_accept`, `trade_confirm`, `trade_waiting`, `trade_success`, `trade_cancelled`, `trade_err_offline`, `trade_err_inventory_full`, `trade_err_cooldown`, `trade_offer_updated` | Ada | — | — |
| Trade | `trade_your_offer` | Belum · BARU | Tawaranmu | Your Offer |
| Trade | `trade_their_offer` | Belum · BARU | Tawaran Mereka | Their Offer |
| Trade | `trade_player_accepted` | Belum · BARU | {player} sudah setuju. | {player} accepted. |
| Trade | `trade_empty_offer` | Belum · BARU | Belum ada barang. | No items offered yet. |
| Kompetisi | `comp_title`, `comp_lock`, `comp_locked`, `comp_judging`, `comp_result`, `comp_rank`, `comp_reward`, `comp_participate`, `comp_score`, `comp_judging_lock`, `comp_bracket_placement`, `comp_reward_bronze`, `comp_reward_silver`, `comp_reward_gold`, `comp_reward_diamond`, `comp_reward_master`, `comp_badge_awarded`, `bracket_perunggu`, `bracket_perak`, `bracket_emas`, `bracket_berlian`, `bracket_master` | Ada | — | — |
| Kompetisi | `comp_plot_preview` | Belum · BARU | Pratinjau Petak | Plot Preview |
| Kompetisi | `comp_action_enter` | Belum · BARU | Ikut Kompetisi | Enter Competition |
| Kompetisi | `comp_bracket_label` | Belum · BARU | Bracket: {bracket} | Bracket: {bracket} |
| Kompetisi | `comp_wait_result` | Belum · BARU | Hadiah muncul setelah hasil diumumkan. | Rewards appear when results are final. |
| Pengaturan | `settings_title` | Belum · BARU | Pengaturan | Settings |
| Pengaturan | `settings_music` | Belum · BARU | Musik | Music |
| Pengaturan | `settings_sfx` | Belum · BARU | Efek Suara | Sound Effects |
| Pengaturan | `settings_reduced_effects` | Belum · BARU | Efek Ringan | Reduced Effects |
| Pengaturan | `settings_volume_pct` | Belum · BARU | {percent}% | {percent}% |
| Tutorial | `on_welcome`, `on_plot`, `on_buy_first`, `on_plant`, `on_water`, `on_grow`, `on_harvest`, `on_sell`, `on_buy_again`, `on_daily`, `on_code`, `antilock_free`, `act_plant`, `act_harvest`, `act_sell`, `sell_title`, `shop_title`, `obj_ready` | Ada | — | — |
| Tutorial | `on_step_progress` | Belum · BARU | Langkah {step}/{total} | Step {step}/{total} |
| Tutorial | `on_next` | Belum · BARU | Lanjut | Next |
| Tutorial | `on_skip` | Belum · BARU | Lewati | Skip |
| Tutorial | `on_plot_camera` | Belum · BARU | Lihat! Kamera akan menunjukkan letak kebunmu. | Look! The camera will show you where your garden is. |
| Tutorial | `on_free_seed_arrow` | Belum · BARU | Ikuti panah ke bibit gratismu. Pilih Wortel untuk mulai! | Follow the arrow to your free seeds. Pick Carrot to start! |
| Tutorial | `on_grow_timer` | Belum · BARU | Wortelmu siap dipanen dalam {time}. Lihat timernya, ya! | Your carrot will be ready in {time}. Watch the timer! |
| Tutorial | `on_sell_arrow` | Belum · BARU | Ikuti panah ke Lapak Jual, lalu pilih Jual Semua saat siap. | Follow the arrow to the Sell Stall, then choose Sell All when you're ready. |
| Tutorial | `on_shop_arrow` | Belum · BARU | Ikuti panah ke Toko Bibit. Pakai koinmu untuk membeli bibit lagi! | Follow the arrow to the Seed Shop. Use your coins to buy more seeds! |
| Kode Redeem | `redeem_title` | Belum · BARU | Kode Promo | Promo Codes |
| Kode Redeem | `redeem_instruction` | Belum · BARU | Masukkan kode untuk mengambil hadiahmu. | Enter a code to get your reward. |
| Kode Redeem | `redeem_placeholder` | Belum · BARU | Tulis kode di sini | Enter code here |
| Kode Redeem | `redeem_submit` | Belum · BARU | Tukar Kode | Redeem Code |
| Kode Redeem | `redeem_success` | Belum · BARU | Kode berhasil ditukar! | Code redeemed! |
| Kode Redeem | `redeem_err_invalid` | Belum · BARU | Kode ini tidak ditemukan. | Code not found. |
| Kode Redeem | `redeem_err_expired` | Belum · BARU | Kode ini sudah kedaluwarsa. | This code has expired. |
| Kode Redeem | `redeem_err_used` | Belum · BARU | Kamu sudah memakai kode ini. | You've already redeemed this code. |
| Kode Redeem | `redeem_err_limit` | Belum · BARU | Kuota kode ini sudah habis. | This code has reached its redemption limit. |
| Login Streak | `daily_title`, `daily_day_1`, `daily_day_2`, `daily_day_3`, `daily_day_4`, `daily_day_5`, `daily_day_6`, `daily_day_7`, `daily_claim`, `daily_claimed`, `daily_reward_diamonds` | Ada | — | — |
| Login Streak | `daily_reset_in` | Belum · BARU | Hadiah berikutnya dalam {time} | Next reward in {time} |
| Login Streak | `daily_reward_item` | Belum · BARU | Hadiah: {count}× {item} | Reward: {count}× {item} |
| Login Streak | `daily_locked` | Belum · BARU | Belum tersedia | Unavailable yet |
| Misi Harian | `daily_claim`, `daily_claimed`, `comp_reward` | Ada | — | — |
| Misi Harian | `quest_title` | Belum · BARU | Misi Harian | Daily Quests |
| Misi Harian | `quest_count` | Belum · BARU | Misi selesai: {completed}/{total} | Quests complete: {completed}/{total} |
| Misi Harian | `quest_bonus` | Belum · BARU | Bonus Tiga Misi | Three-Quest Bonus |
| Misi Harian | `quest_claim_bonus` | Belum · BARU | Klaim Bonus | Claim Bonus |
| Misi Harian | `quest_bonus_item` | Belum · BARU | Bonus: {item} | Bonus: {item} |
| Misi Harian | `quest_reset_in` | Belum · BARU | Misi berganti dalam {time} | Quests reset in {time} |
| Misi Harian | `quest_plant_8_desc` | Belum · BARU | Tanam 8 bibit. | Plant 8 seeds. |
| Misi Harian | `quest_harvest_6_desc` | Belum · BARU | Panen 6 tanaman. | Harvest 6 crops. |
| Misi Harian | `quest_sell_5_desc` | Belum · BARU | Jual 5 hasil panen. | Sell 5 crops. |
| Misi Harian | `quest_buy_4_desc` | Belum · BARU | Beli 4 bibit di Toko Bibit. | Buy 4 seeds at the Seed Shop. |
| Misi Harian | `quest_plant_15_desc` | Belum · BARU | Tanam 15 bibit. | Plant 15 seeds. |
| Misi Harian | `quest_harvest_14_desc` | Belum · BARU | Panen 14 tanaman. | Harvest 14 crops. |
| Misi Harian | `quest_sell_18_desc` | Belum · BARU | Jual 18 hasil panen. | Sell 18 crops. |
| Misi Harian | `quest_harvest_22_desc` | Belum · BARU | Panen 22 tanaman. | Harvest 22 crops. |
| Pencapaian | `fx_achievement`, `daily_claim`, `daily_claimed`, `comp_reward` | Ada | — | — |
| Pencapaian | `ach_plant_first_name`, `ach_plant_first_desc`, `ach_plant_10_name`, `ach_plant_10_desc`, `ach_plant_100_name`, `ach_plant_100_desc`, `ach_plant_1000_name`, `ach_plant_1000_desc`, `ach_harvest_first_name`, `ach_harvest_first_desc`, `ach_harvest_100_name`, `ach_harvest_100_desc`, `ach_harvest_1000_name`, `ach_harvest_1000_desc`, `ach_mutation_first_name`, `ach_mutation_first_desc`, `ach_mutation_5_name`, `ach_mutation_5_desc`, `ach_mutation_10_name`, `ach_mutation_10_desc`, `ach_coins_1000_name`, `ach_coins_1000_desc`, `ach_coins_100000_name`, `ach_coins_100000_desc`, `ach_coins_1000000_name`, `ach_coins_1000000_desc`, `ach_coins_10000000_name`, `ach_coins_10000000_desc`, `ach_coins_100000000_name`, `ach_coins_100000000_desc`, `ach_trade_first_name`, `ach_trade_first_desc`, `ach_trade_10_name`, `ach_trade_10_desc`, `ach_stall_open_name`, `ach_stall_open_desc`, `ach_sell_100_name`, `ach_sell_100_desc`, `ach_rank_top_10_name`, `ach_rank_top_10_desc`, `ach_forest_enter_name`, `ach_forest_enter_desc`, `ach_mutants_10_name`, `ach_mutants_10_desc`, `ach_bear_boss_name`, `ach_bear_boss_desc`, `ach_rare_loot_5_name`, `ach_rare_loot_5_desc`, `ach_clear_areas_name`, `ach_clear_areas_desc`, `ach_seeds_10_name`, `ach_seeds_10_desc`, `ach_seeds_20_name`, `ach_seeds_20_desc`, `ach_seeds_30_name`, `ach_seeds_30_desc`, `ach_seeds_common_all_name`, `ach_seeds_common_all_desc`, `ach_seeds_all_name`, `ach_seeds_all_desc` | Ada | — | — |
| Pencapaian | `ach_title` | Belum · BARU | Pencapaian | Achievements |
| Pencapaian | `ach_locked` | Belum · BARU | Terkunci | Locked |
| Pencapaian | `ach_unlocked` | Belum · BARU | Terbuka | Unlocked |
| Pencapaian | `ach_category_farming` | Belum · BARU | Berkebun | Farming |
| Pencapaian | `ach_category_economy` | Belum · BARU | Ekonomi | Economy |
| Pencapaian | `ach_category_social` | Belum · BARU | Sosial | Social |
| Pencapaian | `ach_category_exploration` | Belum · BARU | Eksplorasi | Exploration |
| Pencapaian | `ach_category_collection` | Belum · BARU | Koleksi | Collection |
| Game Pass Shop | `tool_buy`, `product_buy_confirm`, `product_potion_pack_odds`, `odds_percent`, `pass_extra_plot_name`, `pass_extra_plot_desc`, `pass_growth_name`, `pass_growth_desc`, `pass_vip_sprinkler_name`, `pass_vip_sprinkler_desc`, `product_diamond_100_name`, `product_diamond_100_desc`, `product_diamond_500_name`, `product_diamond_500_desc`, `product_diamond_1000_name`, `product_diamond_1000_desc`, `product_diamond_5000_name`, `product_diamond_5000_desc`, `product_potion_pack_name`, `product_potion_pack_desc` | Ada | — | — |
| Game Pass Shop | `pass_shop_title` | Belum · BARU | Toko Game Pass | Game Pass Shop |
| Game Pass Shop | `product_price_robux` | Belum · BARU | {price} Robux | {price} Robux |
| Gifting | `gift_send_confirm`, `gift_received`, `gift_inventory_added`, `gift_err_player_not_found`, `gift_err_item_missing`, `gift_sent`, `gift_pending`, `gift_buy_confirm` | Ada | — | — |
| Gifting | `gift_title` | Belum · BARU | Kirim Hadiah | Send a Gift |
| Gifting | `gift_pick_player` | Belum · BARU | Pilih penerima | Select a recipient |
| Gifting | `gift_pick_item` | Belum · BARU | Pilih hadiah | Select a gift |
| Gifting | `gift_send` | Belum · BARU | Kirim | Send |
| Gifting | `gift_summary` | Belum · BARU | {item} untuk {player} · {cost} | {item} for {player} · {cost} |
| Banner Cuaca | `wx_now`, `wx_soon`, `wx_hujan`, `wx_badai`, `wx_salju`, `wx_meteor`, `wx_rain`, `wx_storm`, `wx_meteor_banner`, `wx_clear`, `wx_change`, `wx_announce_rain`, `wx_announce_storm`, `wx_announce_meteor`, `wx_effect_rain`, `wx_effect_storm`, `wx_effect_meteor`, `wx_transition` | Ada | — | — |
| Banner Cuaca | `wx_title` | Belum · BARU | Cuaca | Weather |
| Banner Cuaca | `wx_effect_label` | Belum · BARU | Efek: {effect} | Effect: {effect} |
| Popup Mutasi | `mut_basah`, `mut_beku`, `mut_listrik`, `mut_bintang`, `mut_emas`, `mut_pelangi`, `mut_raksasa`, `mut_double`, `mut_desc_basah`, `mut_desc_beku`, `mut_desc_listrik`, `mut_desc_emas`, `mut_desc_pelangi`, `mut_desc_raksasa`, `mut_harvest`, `mut_weather`, `mut_announce`, `fx_rare_mutation` | Ada | — | — |
| Popup Mutasi | `mut_popup_title` | Belum · BARU | Mutasi! | Mutation! |
| Popup Mutasi | `mut_gigantisme` | Belum · BARU | Gigantisme | Gigantism |
| Popup Mutasi | `mut_kerdil` | Belum · BARU | Kerdil | Dwarf |
| Popup Mutasi | `mut_bercahaya` | Belum · BARU | Bercahaya | Radiant |
| Popup Mutasi | `mut_beracun` | Belum · BARU | Beracun | Toxic |
| Popup Mutasi | `mut_kristal` | Belum · BARU | Kristal | Crystal |
| Popup Mutasi | `mut_api` | Belum · BARU | Api | Fire |
| Popup Mutasi | `mut_es` | Belum · BARU | Es | Ice |
| Popup Mutasi | `mut_bayangan` | Belum · BARU | Bayangan | Shadow |
| HUD | `settings_title`, `inventory_title`, `quest_title`, `hud_label_coins`, `hud_label_diamonds`, `hud_level`, `hud_xp`, `hud_minimap`, `hud_open_map`, `hud_nav_garden` | Rujukan silang ke baris di atas | — | — |
| Toko Bibit | `ui_price_coins`, `ui_loading` | Rujukan silang ke baris di atas | — | — |
| Toko Alat | `ui_price_coins`, `ui_owned`, `ui_status_active` | Rujukan silang ke baris di atas | — | — |
| Inventori | `ui_select_item`, `ui_loading`, `mut_emas`, `mut_pelangi` | Rujukan silang ke baris di atas | — | — |
| Ranking | `ui_player`, `ui_loading` | Rujukan silang ke baris di atas | — | — |
| Trade | `ui_status_active`, `ui_status_inactive`, `ui_cancel` | Rujukan silang ke baris di atas | — | — |
| Kompetisi | `ui_loading` | Rujukan silang ke baris di atas | — | — |
| Pengaturan | `ui_status_active`, `ui_status_inactive` | Rujukan silang ke baris di atas | — | — |
| Tutorial | `ui_progress_count` | Rujukan silang ke baris di atas | — | — |
| Kode Redeem | `ui_loading` | Rujukan silang ke baris di atas | — | — |
| Login Streak | `ui_loading` | Rujukan silang ke baris di atas | — | — |
| Misi Harian | `ui_progress_count` | Rujukan silang ke baris di atas | — | — |
| Pencapaian | `ui_progress_count` | Rujukan silang ke baris di atas | — | — |
| Game Pass Shop | `ui_owned`, `ui_loading` | Rujukan silang ke baris di atas | — | — |
| Gifting | `ui_select_item`, `ui_cancel`, `ui_loading`, `product_price_robux` | Rujukan silang ke baris di atas | — | — |

| Tahap | Momen | Key | Status | Target dan kondisi tampil |
|---:|---|---|---|---|
| 1 | Masuk | `on_welcome` | Ada | Saat masuk dan HUD siap. |
| 1 | Dapat lahan | `on_plot` | Ada | Sorot lahan pemain setelah server mengonfirmasi kepemilikan. |
| 1 | Kamera menyorot kebun | `on_plot_camera` | BARU | Tampilkan saat kamera menyorot kebun. Langkah tetap bisa dilanjutkan saat efek gerak dikurangi. |
| 1 | Panah ke bibit gratis | `on_free_seed_arrow` | BARU | Arahkan panah ke slot Wortel di Tas atau hotbar setelah bibit sudah ada. |
| 2 | Tanam | `on_plant` | Ada | Sorot bibit terpilih, lalu titik tanah yang valid. |
| 2 | Hitung mundur | `on_grow_timer` | BARU | Isi {time} dari timer Wortel awal, misalnya 30 detik. Lewati jika tanaman sudah matang. |
| 2 | Panen | `on_harvest` | Ada | Sorot tanaman setelah statusnya siap panen. |
| 2 | Panah ke Lapak Jual | `on_sell_arrow` | BARU | Nyalakan panah setelah panen masuk Tas; arahkan ke Lapak Jual. |
| 2 | Panah ke Toko Bibit | `on_shop_arrow` | BARU | Nyalakan panah setelah penjualan berhasil; arahkan ke kios. |

| Key BARU | Dialog ID | Dialog EN |
|---|---|---|
| `on_plot_camera` | Lihat! Kamera akan menunjukkan letak kebunmu. | Look! The camera will show you where your garden is. |
| `on_free_seed_arrow` | Ikuti panah ke bibit gratismu. Pilih Wortel untuk mulai! | Follow the arrow to your free seeds. Pick Carrot to start! |
| `on_grow_timer` | Wortelmu siap dipanen dalam {time}. Lihat timernya, ya! | Your carrot will be ready in {time}. Watch the timer! |
| `on_sell_arrow` | Ikuti panah ke Lapak Jual, lalu pilih Jual Semua saat siap. | Follow the arrow to the Sell Stall, then choose Sell All when you're ready. |
| `on_shop_arrow` | Ikuti panah ke Toko Bibit. Pakai koinmu untuk membeli bibit lagi! | Follow the arrow to the Seed Shop. Use your coins to buy more seeds! |

## Catatan integrasi

- HUD memakai label saldo untuk aksesibilitas ikon. Kuantitas dan progres memakai nilai runtime.
- Sepuluh nama mutasi Ronde 8 memanfaatkan kembali Emas dan Pelangi. Es, Gigantisme, dan nama lain di paket baru hanya digunakan jika katalog aktif memakai istilah tersebut. Pertahankan key Basah, Beku, Listrik, Bintang, serta Raksasa untuk katalog lama saat masih dipakai.
- Nama dan kondisi delapan misi mengikuti draf balance; sinkronkan angka target dengan misi aktif. Harga dan status produk mengikuti katalog serta [keputusan Ronde 9](chatgpt-gamepass-final-20261228.md).
- Seluruh nilai v1 dipertahankan. Format Source adalah penanda paket sesuai handoff. Petakan Source ke teks bahasa sumber untuk pemakaian Cloud Localization Table.
