# Seed Hunt — Daftar Game Pass dan Developer Product

Harga Robux adalah usulan awal. Tabel membaca [GamePassHandler](draft/GamePassHandler.luau), [ReceiptHandler](draft/ReceiptHandler.luau), dan [DiamondEconomy](draft/DiamondEconomy.luau). Kolom ID mencantumkan nilai pada draft. ID katalog 0 dan nomor receipt 100001–100004 adalah placeholder. Masukkan ID Creator Dashboard yang berlaku sebelum menghubungkan produk ke toko.

| Nama | Tipe | Harga Robux | Deskripsi | Dipakai di module |
|---|---|---:|---|---|
| Petak Ekstra | Game Pass | 99 | +2 petak reguler. ID draft 0, key PetakEkstra. | GamePassHandler.PassIds |
| Tumbuh 2× | Game Pass | 249 | Laju tumbuh ×2 di kebun reguler. ID draft 0, key Speed2x. | GamePassHandler.PassIds |
| Sprinkler VIP | Game Pass | 149 | Area sprinkler 5 × 5. ID draft 0, key SprinklerVIP. | GamePassHandler.PassIds |
| 100 Berlian | Developer Product | 49 | Tambah 100 berlian. ID katalog 0, receipt draft 100001. | GamePassHandler.DevProductIds, ReceiptHandler.Products |
| 500 Berlian | Developer Product | 199 | Tambah 500 berlian. ID katalog 0, receipt draft 100002. | GamePassHandler.DevProductIds, ReceiptHandler.Products |
| Paket Ramuan | Developer Product | 79 | Target UI 3 ramuan acak. Receipt draft 100003 saat ini memberi masing-masing 1 Potion Luck dan 1 Potion Growth. | GamePassHandler.DevProductIds, ReceiptHandler.Products |
| Petak Ekstra — jalur alternatif | Developer Product draft | — | Receipt draft 100004 menulis PetakEkstra ke profil. Tahan produk ini sampai penghitung manfaat membaca hak yang sama, atau singkirkan jalur alternatif dari katalog. | ReceiptHandler.Products |
| 1.000 Berlian | Developer Product rencana | 349 | Ada di copy Ronde 4. Perlu ID katalog dan entri receipt sebelum ditampilkan. | Target GamePassHandler, ReceiptHandler |
| 5.000 Berlian | Developer Product rencana | 1.499 | Ada di copy Ronde 4. Perlu ID katalog dan entri receipt sebelum ditampilkan. | Target GamePassHandler, ReceiptHandler |

### Catatan integrasi

- Ketiga manfaat Game Pass dikecualikan pada petak kompetisi. Periksa pembacaan hak Petak Ekstra di dua jalur. Draft GamePassHandler mengambil kepemilikan dari Marketplace atau override, sedangkan alternatif receipt menulis ke profil.
- Untuk Paket Ramuan, tentukan isi final dan pastikan jumlah checkout, hadiah aktual, dan peluang yang ditampilkan konsisten. Angka usulan 79 Robux memakai target tiga ramuan.
- DiamondEconomy mencatat sumber Robux dan penyerap berlian. Isi ulang stok 15 berlian, paket Legenda 80 berlian, dan kosmetik 100–1.000 berlian adalah harga saldo dalam game. Receipt diamond saat ini menambah saldo profil langsung.
- Kurva harga paket memberi biaya per 100 berlian sekitar 49 → 39,80 → 34,90 → 29,98 Robux. Harga akhir dan ID aktual ditetapkan di Creator Dashboard.
