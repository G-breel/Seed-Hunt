# Review Kode Fase 0+1 (`AG-R1`) — 2026-12-28

Scope yang diperiksa:
- [Data.lua](file:///c:/Users/breel/Documents/roblox/src/server/Data.lua)
- [LiveConfig.lua](file:///c:/Users/breel/Documents/roblox/src/server/LiveConfig.lua)
- [Admin.lua](file:///c:/Users/breel/Documents/roblox/src/server/Admin.lua)
- [Main.server.lua](file:///c:/Users/breel/Documents/roblox/src/server/Main.server.lua)
- [Remotes.lua](file:///c:/Users/breel/Documents/roblox/src/server/Remotes.lua)
- [Weather.lua](file:///c:/Users/breel/Documents/roblox/src/server/Weather.lua)

*(Catatan: `imports/draft/ready/` belum disalin CC ke `src/`, jadi review ini mengevaluasi kode `src/server/` yang sedang aktif saat ini.)*

---

## Ringkasan Temuan

| # | Temuan | Severity | File:Line | Saran Fix |
|---|---|---|---|---|
| 1 | Kill switch `WeatherEnabled` bocor ke client: `ReplicatedStorage:SetAttribute("weather", ...)` dipanggil sebelum cek `LiveConfig.flag("WeatherEnabled")`, sehingga banner & VFX cuaca client tetap aktif saat flag dimatikan. | **Tinggi** | `src/server/Weather.lua:25-26` | Pindahkan `if not LiveConfig.flag("WeatherEnabled") then weather = nil end` ke sebelum `ReplicatedStorage:SetAttribute("weather", ...)`. |
| 2 | `ConfigService:GetConfigAsync()` dipanggil sinkron di top-level modul; dapat menahan startup `Main.server.lua` sebelum `Players.PlayerAdded:Connect(onJoin)` dan `Admin.init()`. | **Sedang** | `src/server/LiveConfig.lua:24-39` | Bungkus `ConfigService:GetConfigAsync()` dalam `task.spawn(...)` agar `require(LiveConfig)` langsung kembali dengan `DEFAULTS`. |
| 3 | Nilai live-tunable di `LiveConfig` (`RestockSeconds`, `OfflineCap`, `MaxBuy`, `MaxStacks`, `RateLimit`) tidak dipakai oleh `Remotes`/`Shop`/`Garden` (masih baca konstanta statis `Config.*`). | **Sedang** | `src/server/LiveConfig.lua:12-16`, `src/server/Remotes.lua:34` | Gunakan `LiveConfig.get("...")` pada pembacaan angka runtime atau sinkronkan saat `UpdateAvailable`. |
| 4 | `lastSeen` hanya diperbarui di `Data.release()`; jika server crash sebelum release atau sesi berlangsung lama, `OnSave` menyimpan `lastSeen` lama sehingga batas offline 12 jam di `Garden.bind()` bisa meleset. | **Sedang** | `src/server/Data.lua:136-139` | Perbarui `profile.Data.lastSeen = os.time()` di `profile.OnSave:Connect(...)` (dan set `os.time()` awal saat `Data.load` bila `0`). |
| 5 | Compliance scanner (`scan.mjs:155`) menandai `OnServerInvoke` di `Remotes:49` belum rate-limited karena `Config.RateLimit` dicek di dalam helper `allow()`, bukan di body `OnServerInvoke`. | **Sedang** | `src/server/Remotes.lua:49-53` | Terapkan patch di `imports/draft/ready/rate-limit-patch.lua` (cek eksplisit `Config.RateLimit` + validasi `typeof(player)` di dalam `OnServerInvoke`). |
| 6 | `cmdBan` memanggil `Players:GetUserIdFromNameAsync` sebelum `findOnline`; di Studio Test (`Player1`/`Player2`) atau target DisplayName, berisiko me-resolve user Roblox publik atau gagal. | **Sedang** | `src/server/Admin.lua:149-157` | Cek `findOnline(targetName, admin)` lebih dulu saat input bukan numeric UserId, baru fallback ke `resolveUserId()`. |
| 7 | `cmdReset` tidak mereset seluruh field skema v3 (`loginStreak`, `lastLogin`, `items`, `pending`, `purchases`), dan `ALLOWLIST` masih kosong `{}`. | **Kecil** | `src/server/Admin.lua:13`, `src/server/Admin.lua:115-126` | Tambahkan reset untuk `loginStreak = 0`, `lastLogin = ""`, `items = {}`, `pending = {}`, `purchases = {}`; isi UserId admin saat staging. |
| 8 | Jika `Data.load(player)` mengembalikan `nil`, `Main.server.lua` langsung `return` tanpa memanggil `Garden.unbind(player)` (mengandalkan `PlayerRemoving` untuk mengosongkan `Lahan` yang sudah di-assign). | **Kecil** | `src/server/Main.server.lua:30-31` | Panggil `Garden.unbind(player)` sebelum `return` ketika `not data or not player.Parent`. |

---

## Catatan Positif (Sudah Aman)

- **Session locking & mock Studio (`Data.lua`):** `StartSessionAsync` + `Cancel` check + fallback `store.Mock` saat `NoAccess` sudah tepat dan mencegah data korup saat rejoin cepat.
- **Anti-exploit Remotes (`Remotes.lua`):** `allow()` membatasi 10 req/dtk per remote per pemain, `isInt()` menolak `NaN`/`inf`/desimal, dan `mutatedEvent` membuang event dari client.
- **Admin security (`Admin.lua`):** Cek `ALLOWLIST[player.UserId]`, rate limit 5 perintah / 5 detik, `MAX_AMOUNT` cap `10_000_000`, serta tidak ada backdoor client.
