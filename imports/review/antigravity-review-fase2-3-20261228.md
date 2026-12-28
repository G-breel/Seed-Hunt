# Review Kode & Balance Fase 2–3 (`AG-N`, `AG-R2`, `AG-R3`) — 2026-12-28

Scope yang diperiksa di `imports/draft/`:
- [SeedShop.luau](file:///c:/Users/breel/Documents/roblox/imports/draft/SeedShop.luau)
- [ToolShop.luau](file:///c:/Users/breel/Documents/roblox/imports/draft/ToolShop.luau) & [ToolShopConfig.luau](file:///c:/Users/breel/Documents/roblox/imports/draft/ToolShopConfig.luau)
- [SafetyNet.luau](file:///c:/Users/breel/Documents/roblox/imports/draft/SafetyNet.luau)
- [ReceiptHandler.luau](file:///c:/Users/breel/Documents/roblox/imports/draft/ReceiptHandler.luau)
- [DiamondEconomy.luau](file:///c:/Users/breel/Documents/roblox/imports/draft/DiamondEconomy.luau)
- [TradeSystem.luau](file:///c:/Users/breel/Documents/roblox/imports/draft/TradeSystem.luau)
- [MutationSystem.luau](file:///c:/Users/breel/Documents/roblox/imports/draft/MutationSystem.luau)
- [WeatherSystem.luau](file:///c:/Users/breel/Documents/roblox/imports/draft/WeatherSystem.luau)

*(Dibandingkan dengan skema & konstanta aktif di [Config.lua](file:///c:/Users/breel/Documents/roblox/src/shared/Config.lua) dan [Data.lua](file:///c:/Users/breel/Documents/roblox/src/server/Data.lua).)*

---

## Ringkasan Temuan

| # | Temuan | Severity | File:Line | Saran |
|---|---|---|---|---|
| 1 | **Potensi inflasi / infinite-coin spike:** `getTotalMultiplier` mengalikan semua mutasi yang tertumpuk (`total *= def.multiplier`), dan `Emas` (`20×`), `Bayangan` (`25×`), serta `Pelangi` (`50×`) tidak punya `conflictsWith`. Kombo ketiganya = **25.000×** (1 `Cabai` 180k = **4,5 miliar koin**). | **Tinggi** | `MutationSystem.luau:111-130`, `MutationSystem.luau:175-188` | Batasi warna langka saling eksklusif (`group = "warna"`, ambil maks seperti `Config.Multiplier`) dan buat mutasi minor bersifat aditif (`weather += mult - 1`). |
| 2 | **Abuse SafetyNet (free seed loop):** `checkSafetyNet` membaca `profile.plantedCount` padahal skema `Data.lua:20` memakai dictionary `profile.plants` (bukan `plantedCount`). Jika di-wire langsung ke `Data.get(player)`, `plantedCount` bernilai `nil` sehingga pemain dengan 78 tanaman tertanam tetap bisa klaim `Wortel` gratis tiap 10 menit (dan rejoin me-reset `sessionTracker`). | **Tinggi** | `SafetyNet.luau:36`, `SafetyNet.luau:61` | Hitung tanaman tertanam dengan `next(profile.plants) ~= nil` (fallback ke `plantedCount`), dan simpan cooldown/limit `safetyNet` di `profile.Data` jika ingin persisten lintas rejoin. |
| 3 | **Inkonsistensi & placeholder `ProcessReceipt`:** `Products[100003]` (`potion_pack`) menulis `amount = 3` dengan `itemIds = { "PotionLuck", "PotionGrowth" }`, namun loop hanya memberi 1 masing-masing (= **2 ramuan**). Key `Products` masih placeholder `100001..100004`, nama field `processedReceipts` tidak cocok dengan `purchases` di `Data.lua:29`, dan `handleReceipt` melakukan `task.wait(1)` tanpa lock per `PurchaseId`. | **Tinggi** | `ReceiptHandler.luau:45-48`, `ReceiptHandler.luau:78-123` | Samakan isi `potion_pack` dengan copy toko (3 ramuan atau ubah deskripsi menjadi 2), pakai `profile.purchases`, tambahkan table `inFlight[PurchaseId] = true` sebelum retry, dan isi ID DevProduct asli sebelum rilis. |
| 4 | **Trade overflow & duplikasi offer:** `addItem` mengecek stok per baris offer tanpa menjumlahkan baris `itemKey` yang sama (bisa tambah 6× stok yang sama hingga gagal saat `execute`), dan `transferOffers` tidak mengecek batas `MaxStacks` (`500`) di penerima. `activeTrades` juga tidak pernah di-purge, `PlayerRemoving` cleanup belum ada, dan `LiveConfig.flag("TradeEnabled")` belum dicek. | **Sedang** | `TradeSystem.luau:113-119`, `TradeSystem.luau:154-162`, `TradeSystem.luau:164-184` | Validasi total per `itemKey` saat `addItem`, tolak `execute` jika penerima melewati `MaxStacks` (`500`), hapus entry `activeTrades` setelah selesai/batal/expired, bersihkan di `PlayerRemoving`, dan cek `LiveConfig.flag("TradeEnabled")`. |
| 5 | **ROI Alat tidak seimbang di early game (`AG-N`):** `PupukBiasa` (`55` koin, `+20%` tumbuh 1 tanaman) rugi bersih pada `Wortel` (profit `7`), `Tomat` (`30`), dan bahkan `Jagung` (`80`); baru impas di `Stroberi`/`Labu`+ (`profit ≥ 700`). `PotionGrowth` (`200` koin, 2× selama 5 menit) juga rugi jika dipakai di 6 petak awal `Wortel`–`Jagung` (pendapatan kotor 6 petak Jagung/5 mnt ≈ `240` koin). Sebaliknya `Sprinkler` (`230` koin, 15 mnt area 3×3 = 9 petak) sangat tinggi ROI-nya begitu pemain punya `≥6` petak `Tomat`/`Jagung`. | **Sedang** | `ToolShop.luau:51-99`, `ToolShopConfig.luau:41-95` | Turunkan harga `PupukBiasa` ke `20–30` koin (atau beri +50% kecepatan / berlaku 1 petak 10 menit), dan tampilkan info rekomendasi tahap/keuntungan atau batasi buka `PotionGrowth` setelah upgrade petak pertama. |
| 6 | **Shop & Diamond belum sinkron `LiveConfig` / `MaxStacks` / `Analytics`:** `SeedShop.buySeed` hardcode `qty > 10` (bukan `LiveConfig.get("MaxBuy")`), tidak cek `MaxStacks` (`500`) pada `seeds`, dan `CATALOG.Jagung.chance` (`0.85`) beda dari `Config.lua:20` (`1.0`). `ToolShop.buyTool` belum membatasi `toolUses` ke `MaxStacks`. `DiamondEconomy.spendDiamonds` tidak memvalidasi `amount` terhadap `SinkCosts`. Ketiganya belum memanggil `AnalyticsLogger`. | **Sedang** | `SeedShop.luau:59`, `SeedShop.luau:136-165`, `ToolShop.luau:147`, `DiamondEconomy.luau:68-87` | Baca batas dari `Config`/`LiveConfig`, tambahkan cek `MaxStacks`, paksa `spendDiamonds` mengambil harga dari `SinkCosts` (kecuali kosmetik dalam rentang min–max), dan panggil `AnalyticsService:LogEconomyEvent`. |
| 7 | **`WeatherSystem` duplikat & tanpa kill switch:** `WeatherSystem.CYCLE_SECONDS = 300` (3 cuaca: Hujan, Badai, Meteor) bentrok dengan `src/shared/Config.lua:130-139` (`WeatherCycle = 450`, 4 cuaca termasuk `Salju`), dan `startServerLoop` belum mengecek `LiveConfig.flag("WeatherEnabled")`. | **Kecil** | `WeatherSystem.luau:30-59`, `WeatherSystem.luau:135-166` | Jadikan `Config.Weathers` sebagai satu-satunya sumber jadwal cuaca dan cek `LiveConfig.flag("WeatherEnabled")` sebelum broadcast. |

---

## Ringkasan Audit Ekonomi & ROI Alat (`AG-N`)

| Item / Alat | Harga | Efek | Break-even Minimum (tanpa mutasi) | Status ROI |
|---|---:|---|---|---|
| `PupukBiasa` | 55 koin | 1 tanaman `+20%` speed | Rugi di Wortel–Jagung; mulai layak di `Stroberi` (`+700` profit) / `Labu` (`+1.700` profit) | Perlu penyesuaian harga/cakupan |
| `PupukSuper` | 125 koin | 1 tanaman `+50%` speed | Layak di `Labu` (`600s` → `400s`), `Semangka`, `Cabai` | Wajar untuk late game |
| `Sprinkler` | 230 koin | Area 3×3 (hingga 9 petak), 15 menit | `≥ 6` petak `Tomat`/`Jagung` sudah menutup biaya | Sehat, dorong upgrade petak |
| `PotionGrowth` | 200 koin | Seluruh kebun `2×` speed, 5 menit | Butuh `≥ 6` petak `Stroberi`+ agar nilai waktu > 200 koin | Wajar untuk mid–late game |
| `PotionLuck` | 220 koin | `2×` peluang mutasi, 5 menit | Nilai sangat tergantung panen `Stroberi`–`Cabai` selama jendela 5 mnt | Wajar (sink mid–late game) |
| `Gunting` (5×) | 35 koin | Cabut 1 tanaman / pakai (`7` koin/pakai) | Biaya rendah (`7` koin/slot) untuk mengganti bibit murah ke mahal | Sehat |
