# Rancangan Fase 0 — Fondasi Teknis

## Skema Data v3 (ProfileStore)

```lua
{
  version = 3,
  coins = 50,          -- mata uang biasa
  diamonds = 0,        -- mata uang premium
  seeds = {},          -- [seedId] = jumlah
  harvest = {},        -- [harvestKey] = jumlah buah (harvestKey = "Wortel|listrik+emas|R")
  plants = {},         -- [tostring(id)] = { x, z, s = seedId, t = plantedAt, m = {[mutId]=true}?, w = berat? }
  nextPlant = 1,       -- counter ID tanaman berikutnya
  capLevel = 0,        -- level upgrade kapasitas (0..18, cap = 6 + 4*level)
  bought = { w = -1 }, -- pembelian per jendela restock: { w = window, [seedId] = n }
  harvests = 0,        -- total panen (untuk trigger mutasi pertama)
  firstMut = false,    -- sudah pernah panen bermutasi
  lastSeen = 0,        -- os.time() terakhir; untuk hitung offline growth
  tutorial = 0,        -- langkah onboarding terakhir
  items = {},          -- alat: { sprinkler = n, pupuk = n, potion = n, kaleng = n }
  pending = {},        -- hadiah yang belum diambil
  purchases = {},      -- [receiptId] = true (ProcessReceipt idempotent)
  loginStreak = 0,     -- hari berturut-turut login
  lastLogin = "",      -- "YYYY-MM-DD" UTC terakhir login
}
```

### Migrasi v2 → v3
- Tambah field baru dengan default: `loginStreak = 0`, `lastLogin = ""`
- Field lama tetap ada, tidak ada yang dihapus
- `Reconcile()` ProfileStore otomatis mengisi field nil dari template

## Daftar Remote + Rate Limit

| Remote | Tipe | Fungsi | Rate Limit |
|---|---|---|---|
| Plant | RemoteFunction | Tanam bibit di posisi (x,z) | 10/dtk |
| Harvest | RemoteFunction | Panen tanaman by ID | 10/dtk |
| Upgrade | RemoteFunction | Upgrade kapasitas | 10/dtk |
| Buy | RemoteFunction | Beli bibit dari toko | 10/dtk |
| Sell | RemoteFunction | Jual semua buah | 10/dtk |
| GetState | RemoteFunction | Ambil snapshot state | 10/dtk |
| State | RemoteEvent | Server → client: push state | — |
| Mutated | RemoteEvent | Server → client: notif mutasi | — |

Semua rate limit: 10 panggilan/detik per Remote per pemain. Lebih = abaikan + warn sekali.

## ConfigService Flags

Kill switch (boolean, default true = aktif):
- `TradeEnabled` — trade 2 pihak (Fase 3)
- `HutanEnabled` — akses hutan (Fase 8)
- `PurchaseEnabled` — pembelian Robux
- `CompetitionEnabled` — kompetisi mingguan (Fase 4)
- `WeatherEnabled` — cuaca aktif

## ProfileStore Flow

```
PlayerAdded → Garden.assign() → ProfileStore:StartSessionAsync("User_<userId>")
  → Reconcile() → migrasi → Garden.bind() → Remotes.push()

Auto-save: ProfileStore internal (default 30 detik)

PlayerRemoving → Garden.unbind() → Profile:EndSession()

BindToClose → semua profile EndSession, tunggu
```

## DataStore Key Format
- Key: `"User_" .. player.UserId`
- UserIds metadata: `{player.UserId}` (RTBF compatible)
- DataStore name: `"SeedHunt"`
