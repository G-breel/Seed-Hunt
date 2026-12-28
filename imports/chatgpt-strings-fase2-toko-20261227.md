# Seed Hunt — String Detail Toko Alat Fase 2

| key | ID | EN |
|---|---|---|
| `restock_timer` | Stok alat baru dalam {time} | New tool stock in {time} |
| `restock_now` | Stok baru tersedia! | New stock is here! |
| `skip_restock` | Isi ulang stok — 15 💎 | Restock now — 15 💎 |
| `buy_confirm` | Beli {item} seharga {cost}? | Buy {item} for {cost}? |
| `sell_confirm` | Jual semua seharga {total} koin? | Sell all for {total} coins? |
| `antilock_free` | Kamu dapat 1 {seed} gratis! | You got 1 free {seed}! |
| `cap_warn` | Inventori hampir penuh ({n}/500) | Inventory almost full ({n}/500) |
| `upgrade_confirm` | Tambah {n} petak seharga {cost} koin? | Add {n} plots for {cost} coins? |
| `upgrade_done` | Sekarang kamu punya {cap} petak! | Now you have {cap} plots! |

- `restock_timer` untuk Toko Alat. `shop_restock` dari paket sebelumnya untuk Toko Bibit.
- Format `{cost}` pada `buy_confirm` sebagai harga lengkap beserta mata uangnya. Pada `upgrade_confirm`, `{cost}` cukup angka karena satuan koin sudah ada. `{time}` adalah durasi dalam bahasa pemain.
- Harga isi ulang 15 berlian dan kapasitas inventori 500 mengikuti brief. Cocokkan kedua angka dengan konfigurasi saat memasang teks.
