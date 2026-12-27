# Referensi UI — Seed Hunt

Gaya yang diincar: pet simulator modern (tombol besar, warna cerah, kartun, ramah HP).
Tool: **ForgeGUI** (bukan Game UI Design / Subframe).

## Layar referensi (dari pet sim)

| File | Layar | Pola yang diambil untuk Seed Hunt |
|---|---|---|
| 01-shop-eggs | Toko (tab Eggs) | Tab kategori di kiri, kartu item + stok + harga + kelangkaan, timer restock |
| 02-hud-main | HUD utama | Profil kiri atas (avatar, level, XP, rebirth), mata uang kanan atas, quest sidebar, bottom nav bar, tombol aksi besar kanan bawah |
| 03-cash-shop | Toko mata uang (Cash) | Grid 2×3, bonus %, badge "Popular"/"Best value", tab Cash/Gems |
| 04-settings | Settings | Slider musik/SFX dengan %, toggle ON/OFF, 2 kolom, tombol Reset |
| 05-trade | Trade | Panel kiri/kanan simetris, slot grid 3×3, gems di bawah, Decline/Accept |
| 06-leaderboard | Leaderboard | Podium top 3, daftar 4–8, tab kategori, posisi sendiri di bawah |
| 07-codes | Codes | Input + Redeem, daftar kode + status (Redeemed/Expired) |
| 08-daily-rewards | Daily Rewards | Streak bar, 7 hari grid, Claim, timer reset |
| 09-quests | Quests | Tab Daily/Weekly, progress bar, hadiah, Go/Claim/Done |
| 10-menu | Menu | Grid ikon 5 kolom (Playtime, Codes, Leaders, Trade, Settings) |
| 11-rebirth | Rebirth | Now → Next dengan panah, keep/reset list, progress bar, tombol Rebirth |
| 12-season-pass | Season Pass | Free + Premium track, tier XP bar, ikon hadiah, harga premium |
| 13-index | Index (koleksi) | Grid per kategori (Basic/Gift/Royal/Secret), found/total, bonus koleksi |
| 14-pets | Pets (inventori) | Grid + detail panel kanan (nama, stats, level), Equip/Sell |

## Pola umum yang dipakai

- **Modal tengah** dengan judul bergaya banner + ikon + tombol X
- **Warna border = warna kelangkaan** (abu biasa, biru langka, ungu epik, emas legenda)
- **Bottom nav bar** tetap ada: ikon + label, item aktif naik/bercahaya, badge notif merah
- **Tombol bulat besar** untuk aksi utama (Hatch → Panen di game kita)
- **Starter Pack / promo** di kanan atas dengan timer
- **Profil + quest** selalu terlihat di kiri
- **Warna latar modal**: biru tua semi-transparan, bukan hitam
- **Font**: bold, tebal, bayangan, semua huruf besar untuk judul

## Adaptasi untuk Seed Hunt

| Pet Sim | Seed Hunt |
|---|---|
| Pets tab | Inventori (bibit + hasil panen) |
| Index (koleksi pet) | Seed Index (bibit × mutasi) |
| Hatch button | Tombol Panen / Tanam |
| Eggs shop | Toko Bibit (tab: Biasa, Langka, Epik, Legenda) |
| Season Pass | Bisa ditambah Fase 7+ |
| Pet stats (Cash, Luck, Level) | Tanaman stats (mutasi, berat, harga jual) |
