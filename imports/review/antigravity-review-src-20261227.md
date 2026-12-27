# Review Kode Luau `src/` — Seed Hunt (2026-12-27)

Direview oleh **Antigravity** (read-only terhadap `src/`, sesuai aturan anti-nabrak di `docs/panduan-delegasi.md`).
Cakupan: 16 file di `src/shared/`, `src/server/`, dan `src/client/`. Fokus: bug, exploit, race condition, memory leak, dan kepatuhan aturan proyek.

---

## Ringkasan Kepatuhan Aturan Proyek

| Aturan | Status | Catatan |
|---|---|---|
| `--!strict` di semua file | Lulus | Semua 16 file memakai `--!strict`. |
| Hitungan uang & panen di server | Lulus | `Plant`, `Harvest`, `Upgrade`, `Buy`, `Sell` seluruhnya divalidasi dan dihitung di server. |
| Rate limit 10 panggilan/dtk per Remote per pemain | Lulus | `Remotes.handle` memakai `Config.RateLimit = 10` per player per remote. |
| Data: ProfileStore, session locking, skema berversi | Sebagian | Skema `VERSION = 2` + migrasi v1→v2 dan session lock ada, tetapi masih memakai wrapper `DataStoreService` sendiri (`-- shortcut`), belum `ProfileStore`, dan ada 1 race condition lock di bawah. |
| Tumbuh dari `now - plantedAt` (tanpa `task.wait`) | Lulus | Server memakai `os.time() - entry.t`; client memakai `workspace:GetServerTimeNow() - t`. |
| Batas offline 12 jam dari `lastSeen` | Lulus | `Config.OfflineCap = 43200` diterapkan di `Garden.bind`. |
| Inventori stack per `(seedId, mutasi, berat)`, batas 500 | Lulus | `Config.HarvestKey` + batas `Config.MaxStacks = 500` untuk jumlah key dan jumlah per key. |

---

## Temuan Bug, Race Condition, dan Potensi Masalah

### 1. [Penting / Race Condition] Lock bisa terhapus saat rejoin cepat ke server yang sama
- **Lokasi:** [Data.lua](../../src/server/Data.lua#L101-L141), [Data.lua](../../src/server/Data.lua#L147-L172), [Main.server.lua](../../src/server/Main.server.lua#L25-L35)
- **Penyebab:**
  1. Pemain (`player1`) masuk; `Data.load(player1)` sedang yield menunggu `UpdateAsync`.
  2. Pemain langsung keluar sebelum `UpdateAsync` selesai. `onLeave(player1)` memanggil `Data.release(player1)`, tetapi `profiles[player1]` masih `nil`, sehingga `Data.save` langsung return dan `releasing[UserId]` langsung kembali `nil` tanpa yield.
  3. Pemain langsung masuk lagi ke **server yang sama** sebagai `player2` sementara `UpdateAsync` milik `player1` masih berjalan. Karena `releasing[UserId]` sudah `nil`, `Data.load(player2)` jalan paralel.
  4. Ketika `UpdateAsync` milik `player1` selesai dan mendeteksi `not player1.Parent` (`Data.lua` baris 121–125), ia mengisi `profiles[player1] = result` lalu memanggil `Data.release(player1)` → `Data.save(player1, true)`. Karena `old.lock.job == game.JobId` sama dengan milik `player2`, `Data.save` menganggap lock masih miliknya, menulis data lama `player1`, dan **mengeset `old.lock = nil`** padahal `player2` sedang aktif bermain.
- **Saran fix:** Simpan ID sesi unik per pemanggilan `load` (bukan hanya `game.JobId`) di dalam `lock`, dan cegah `Data.load` berjalan paralel untuk `UserId` yang sama saat `loading[UserId]` masih aktif.

### 2. [Sedang / Concurrency] `BindToClose` dan `PlayerRemoving` bisa memicu double `Data.save(..., true)`
- **Lokasi:** [Data.lua](../../src/server/Data.lua#L165-L195)
- **Penyebab:** Di `Data.release`, `Data.save(player, true)` dijalankan sebelum `profiles[player] = nil`. Saat server shutdown, `PlayerRemoving` memicu `Data.release` (yield di `UpdateAsync`), dan pada saat yang sama `game:BindToClose` mengiterasi `profiles` sehingga ikut men-spawn `Data.save(player, true)` kedua untuk pemain yang sama. Tidak merusak data (panggilan kedua akan melihat `old.lock == nil` dan return `nil`), tetapi menggandakan request DataStore saat shutdown.
- **Saran fix:** Simpan `profiles[player]` ke variabel lokal lalu kosongkan `profiles[player] = nil` (atau tandai `releasing`) sebelum `Data.save` di `Data.release`, dan pastikan `BindToClose` menunggu `releasing` juga.

### 3. [Sedang / Bug UI & Input] `TouchTapInWorld` double inset & klik tembus HUD atas
- **Lokasi:** [Garden.client.lua](../../src/client/Garden.client.lua#L387-L397), [Garden.client.lua](../../src/client/Garden.client.lua#L416-L429), [Hud.client.lua](../../src/client/Hud.client.lua#L67-L167)
- **Penyebab:**
  - `onButton(point)` mengurangi `GuiService:GetGuiInset()`. Ini benar untuk `UserInputService:GetMouseLocation()`, tetapi pada `TouchTapInWorld(screen, processedByUI)`, `screen` sudah berupa posisi viewport (bukan koordinat dengan inset topbar seperti `GetMouseLocation`), sehingga `onButton(screen)` berpotensi menggeser hit-test ke atas. (Perlu verifikasi di emulator HP.)
  - Di `Hud.client.lua`, frame `top` (bar koin), `hint`, dan `banner` tidak diset `Active = true`. Klik pada area koin atau banner di luar `bagButton` lolos `onButton` dan dapat menanam di tanah di belakang HUD.
- **Saran fix:** Pisahkan konversi inset khusus `GetMouseLocation()` saja, dan set `Active = true` pada `top`, `hint`, dan `banner` di `Hud.client.lua`.

### 4. [Kecil / Yield & Leak] `toSpawn` bisa menunggu permanen jika pemain keluar sebelum karakter masuk `workspace`
- **Lokasi:** [Garden.lua](../../src/server/Garden.lua#L78-L85)
- **Penyebab:** `if not character:IsDescendantOf(workspace) then character.AncestryChanged:Wait() end` tidak memiliki timeout maupun cek `player.Parent`. Jika pemain disconnect tepat saat `CharacterAdded` sebelum karakter di-parent ke `workspace`, coroutine dapat menggantung.
- **Saran fix:** Cek `player.Parent` dan gunakan batas tunggu atau berhenti jika `not character.Parent` setelah frame berikutnya.

### 5. [Kecil / Leak] `Attachment` awal di `Onboarding.client.lua` tidak dipakai / tidak dihapus
- **Lokasi:** [Onboarding.client.lua](../../src/client/Onboarding.client.lua#L16), [Onboarding.client.lua](../../src/client/Onboarding.client.lua#L91-L96)
- **Penyebab:** `local start = Instance.new("Attachment")` dibuat dengan `Parent = nil`, lalu ditimpa `start = new` saat `root` pertama kali ditemukan. Satu instance `Attachment` tertinggal di memori tanpa parent.
- **Saran fix:** Mulai dengan `local start: Attachment? = nil` dan cek `if not start or start.Parent ~= root`.

### 6. [Kecil / Batas Data] Key buah tidak dikenal di `data.harvest` tidak bisa dibersihkan
- **Lokasi:** [Shop.lua](../../src/server/Shop.lua#L37-L44), [Garden.lua](../../src/server/Garden.lua#L183)
- **Penyebab:** Jika suatu saat ada bibit yang dihapus dari `Config.Seeds`, `Config.Value(key)` mengembalikan `nil` di `Sell`, sehingga item lama di `data.harvest` tidak terjual dan tetap memakan slot terhadap batas `Config.MaxStacks` (500).
- **Saran fix:** Saat `Garden.bind` atau `Sell`, tentukan kebijakan pembersihan/migrasi key usang bila ada bibit yang dipensiunkan.

---

## Catatan Ketidaksesuaian Dokumen vs Kode
- Di `docs/panduan-delegasi.md` (Tugas 1), contoh prompt masih menyebut 8 bibit termasuk **terong**, sedangkan di `src/shared/Config.lua` saat ini hanya ada 7 bibit (`Wortel, Tomat, Jagung, Stroberi, Labu, Semangka, Cabai`).
