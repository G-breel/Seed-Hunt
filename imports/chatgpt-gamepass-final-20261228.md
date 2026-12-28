# Seed Hunt — Harga Final Game Pass dan Developer Product

Harga dasar untuk staging. Status siap staging berarti nama, harga, dan manfaat sudah ditetapkan untuk pengujian.

## 1. Harga dan keputusan

| Produk | Harga dasar (Robux) | Alasan | Status |
|---|---:|---|---|
| Petak Ekstra | 99 | Manfaat +2 petak reguler memberi ruang tambahan dengan harga masuk terendah di antara pass. | Siap staging |
| Tumbuh 2× | 249 | Pengali kebun reguler memberi dampak terbesar pada panen per menit dan perlu diuji terhadap progres ekonomi. | Siap staging |
| Sprinkler VIP | 149 | Luas 5 × 5 memberi kenyamanan dan tetap bergantung pada mekanik sprinkler. | Siap staging |
| 100 Berlian | 49 | Paket awal memberi volume pembelian terkecil agar tambahan saldo tetap terbatas. | Siap staging |
| 500 Berlian | 199 | Biaya per 100 berlian turun menjadi 39,80 Robux tanpa membuka paket besar saat rilis. | Siap staging |
| Paket Ramuan | 49 untuk 2 ramuan tetap, atau 79 untuk 3 acak | Harga mengikuti isi, dan opsi tetap 49 cocok dengan dua ramuan yang diberikan draft saat ini. | Keputusan user: pilih isi; usulan rilis adalah 2 tetap |
| Petak Ekstra, alternatif receipt | 99 jika menggantikan Game Pass | Hak yang setara memakai harga yang sama dan sebaiknya hanya tersedia melalui satu jalur. | Keputusan user: usulan gunakan Game Pass saja |
| 1.000 Berlian | 349 | Harga 34,90 Robux per 100 berlian memberi opsi menengah setelah aliran ekonomi terukur. | Keputusan user: jadwal rilis; katalog dan receipt belum tersedia |
| 5.000 Berlian | 1.499 | Paket terbesar, 29,98 Robux per 100 berlian, layak ditahan hingga kapasitas penyerap berlian terukur. | Keputusan user: jadwal rilis; katalog dan receipt belum tersedia |

**Paket setara.** Biaya per 100 berlian adalah 49,00 → 39,80 → 34,90 → 29,98 Robux, dengan rasio tertinggi terhadap terendah **1,63×**, di bawah batas 2×. Dua jalur Petak Ekstra dihargai sama jika alternatif dipilih sebagai pengganti. Ketiga pass punya manfaat berbeda.

**Cek ekonomi di staging.** Uji waktu upgrade, panen per menit, dan saldo berlian dengan tiga pass serta paket 100 dan 500. Dengan acuan sekitar 20 berlian gratis per hari, paket 1.000 dan 5.000 setara sekitar 50 dan 250 hari perolehan rata-rata. Pastikan manfaat pass dikecualikan pada petak kompetisi.

## 2. Daftar ID untuk Creator Hub

Buka Creations, pilih Seed Hunt, lalu Monetization. Isi ID hasil dari menu **Copy Asset ID** pada produk yang sesuai. Buat tiga pass dan dua paket awal terlebih dulu. Paket Ramuan serta paket berlian besar mengikuti keputusan di atas. [Game Pass](https://create.roblox.com/docs/production/monetization/passes) · [Developer Product](https://create.roblox.com/docs/production/monetization/developer-products)

| Nama | Tipe | Harga Robux | Dibuat di (Creator Hub) | ID hasil |
|---|---|---:|---|---|
| Petak Ekstra | Game Pass | 99 | Monetization → Passes | |
| Tumbuh 2× | Game Pass | 249 | Monetization → Passes | |
| Sprinkler VIP | Game Pass | 149 | Monetization → Passes | |
| 100 Berlian | Developer Product | 49 | Monetization → Developer Products | |
| 500 Berlian | Developer Product | 199 | Monetization → Developer Products | |
| Paket Ramuan | Developer Product | 49 atau 79 sesuai pilihan | Monetization → Developer Products setelah isi dipilih | |
| 1.000 Berlian | Developer Product | 349 | Monetization → Developer Products setelah jadwal disetujui | |
| 5.000 Berlian | Developer Product | 1.499 | Monetization → Developer Products setelah jadwal disetujui | |

- **GamePassHandler.PassIds:** isi `PetakEkstra`, `Speed2x`, dan `SprinklerVIP`.
- **GamePassHandler.DevProductIds dan ReceiptHandler.Products:** pakai ID yang sama untuk `Diamond100` (receipt draft 100001), `Diamond500` (100002), dan `PotionPack` (100003) setelah isi final dipilih. Tambahkan dua paket besar ke katalog dan receipt sebelum tersedia untuk dibeli.
- **Petak Ekstra alternatif:** 100004 adalah placeholder Developer Product. Buat ID alternatif hanya jika user memilih jalur ini sebagai pengganti pass dan pembacaan hak sudah diselaraskan.
- Toko menampilkan harga yang berlaku untuk pemain. Harga dalam tabel adalah harga dasar. [Panduan harga regional Roblox](https://create.roblox.com/docs/production/monetization/regional-pricing)

## 3. Teks produk ID–EN

[Proofread Ronde 7](chatgpt-proofread-20261228.md) tidak memuat koreksi produk. Nama mengikuti [string Ronde 4](chatgpt-strings-lanjutan-20261227.md). Cakupan manfaat pass dipertegas menjadi kebun reguler. Pakai satu deskripsi Paket Ramuan sesuai isi yang diberikan.

| Produk | Nama ID | Nama EN | Deskripsi ID | Deskripsi EN |
|---|---|---|---|---|
| PetakEkstra | Petak Ekstra | Extra Plots | Tambah 2 petak di kebun regulermu. | Add 2 plots to your regular garden. |
| Speed2x | Tumbuh 2× | 2× Growth | Tanaman di kebun regulermu tumbuh dua kali lebih cepat. | Crops in your regular garden grow twice as fast. |
| SprinklerVIP | Sprinkler VIP | VIP Sprinkler | Siram otomatis di area 5 × 5 di kebun regulermu. | Automatically water a 5 × 5 area in your regular garden. |
| Diamond100 | 100 Berlian | 100 Diamonds | Tambah 100 berlian ke saldomu. | Add 100 diamonds to your balance. |
| Diamond500 | 500 Berlian | 500 Diamonds | Tambah 500 berlian ke saldomu. | Add 500 diamonds to your balance. |
| Diamond1000 | 1.000 Berlian | 1,000 Diamonds | Tambah 1.000 berlian ke saldomu. | Add 1,000 diamonds to your balance. |
| Diamond5000 | 5.000 Berlian | 5,000 Diamonds | Tambah 5.000 berlian ke saldomu. | Add 5,000 diamonds to your balance. |
| PotionPack · tetap | Paket Ramuan | Potion Pack | Berisi 1 Potion Luck dan 1 Potion Growth. | Contains 1 Luck Potion and 1 Growth Potion. |
| PotionPack · acak | Paket Ramuan | Potion Pack | Berisi 3 ramuan acak. Lihat daftar ramuan dan peluangnya sebelum beli. | Contains 3 random potions. See the possible potions and their chances before buying. |

Draft receipt saat ini memberi **1 Potion Luck dan 1 Potion Growth** karena menambah satu unit per jenis di `itemIds`, meski `amount` bernilai 3. Versi acak perlu memberi tiga ramuan, mengungkap peluang numerik sebelum pembelian, dan memeriksa kelayakan pemain. Untuk versi tetap, jelaskan dampak numerik Potion Luck pada peluang sebelum pembelian. Terapkan aturan yang relevan juga pada paket Legenda dan isi ulang stok acak yang bisa dibeli dengan berlian berbayar. [Panduan Roblox untuk item acak berbayar](https://create.roblox.com/docs/production/monetization/paid-random-items)
