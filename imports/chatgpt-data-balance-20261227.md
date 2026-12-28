# Seed Hunt — Tabel Data Balance

Draft GPT-BT untuk AG dan Claude Code. Harga, durasi, dan hadiah item adalah usulan. Target berlian mengikuti [acuan balance AG](review/antigravity-balance-20261227.md).

## 1. Kelangkaan bibit

Setiap sel tier berisi **peluang (%) / jual dasar (koin) / tumbuh (detik)**. Peluang memakai tabel AG-D1 di Delegasi dan harga beli mengikuti brief GPT-BT. Harga jual di sini adalah nilai sebelum mutasi dan berat. Naga diterjemahkan sebagai **Dragon Fruit**. Katalog sebelumnya mencantumkan Cabai, jadi cocokkan ID bibit sebelum memasang tabel ini.

| Nama ID | Nama EN | Beli (koin) | Biasa | Langka | Epik | Legenda |
|---|---|---:|---:|---:|---:|---:|
| Wortel | Carrot | 10 | 60% / 11 / 35 | 25% / 13 / 45 | 12% / 17 / 60 | 3% / 23 / 80 |
| Tomat | Tomato | 25 | 55% / 28 / 65 | 28% / 34 / 85 | 13% / 44 / 110 | 4% / 59 / 150 |
| Jagung | Corn | 50 | 50% / 57 / 110 | 30% / 69 / 145 | 15% / 88 / 200 | 5% / 118 / 275 |
| Stroberi | Strawberry | 100 | 45% / 115 / 210 | 30% / 140 / 280 | 18% / 180 / 380 | 7% / 240 / 540 |
| Semangka | Watermelon | 250 | 40% / 290 / 390 | 30% / 355 / 530 | 20% / 455 / 730 | 10% / 610 / 1000 |
| Labu | Pumpkin | 500 | 35% / 585 / 720 | 30% / 715 / 980 | 22% / 920 / 1350 | 13% / 1230 / 1860 |
| Naga | Dragon Fruit | 1500 | 25% / 1770 / 1500 | 30% / 2160 / 2100 | 28% / 2770 / 3000 | 17% / 3690 / 4200 |

## 2. Login beruntun

| Hari | Koin | Berlian | Item tambahan | Jumlah item |
|---:|---:|---:|---|---:|
| 1 | 25 | 2 | — | 0 |
| 2 | 45 | 2 | — | 0 |
| 3 | 60 | 3 | Telur Hias | 1 |
| 4 | 70 | 3 | Potion Growth | 1 |
| 5 | 90 | 4 | Boost Tumbuh 1,25× selama 10 menit | 1 |
| 6 | 110 | 4 | Potion Luck | 1 |
| 7 | 145 | 7 | Peti Panen Mingguan | 1 |

Peti Panen Mingguan berisi 3 Wortel, 2 Tomat, dan 1 Potion Growth dengan isi tetap. Telur Hias adalah kosmetik tanpa hadiah acak, nilai jual, atau pet pendamping. Total 7 hari adalah **545 koin dan 25 berlian** di luar item. Angka berlian mengikuti acuan AG. Draft ini mengusulkan hadiah lebih kecil daripada contoh AG-D6 di Delegasi.

## 3. Misi harian

| ID | Deskripsi | Target | Koin | Berlian | Kesulitan |
|---|---|---:|---:|---:|---|
| plant_8 | Tanam 8 bibit. | 8 | 10 | 4 | Mudah |
| harvest_6 | Panen 6 tanaman. | 6 | 12 | 4 | Mudah |
| sell_5 | Jual 5 hasil panen. | 5 | 12 | 4 | Mudah |
| buy_4 | Beli 4 bibit di Toko Bibit. | 4 | 14 | 4 | Mudah |
| plant_15 | Tanam 15 bibit. | 15 | 20 | 4 | Sedang |
| harvest_14 | Panen 14 tanaman. | 14 | 22 | 4 | Sedang |
| sell_18 | Jual 18 hasil panen. | 18 | 30 | 4 | Susah |
| harvest_22 | Panen 22 tanaman. | 22 | 34 | 4 | Susah |

Pilih 3 misi unik per hari dari pool. Bonus setelah menyelesaikan ketiganya adalah 1 Peti Panen Kecil berisi 2 Wortel dan 1 Tomat. Tiga misi memberi 12 berlian dan maksimal 86 koin per hari.

## 4. Bracket kompetisi

Ambang bracket menggunakan **total penghasilan koin dari permainan**, sesuai rencana proyek. Peringkat peserta memakai skor hasil panen. Template AG-D5 di Delegasi menerapkan ambang yang sama pada skor hasil panen, sehingga definisinya perlu diselaraskan sebelum integrasi. Dengan rumus AG-D5 yang membulatkan ke bawah hasil log10 harga jual kali 1.000, skor 50.000 baru tercapai pada harga jual 10^50.

Setiap nilai hadiah mata uang berbentuk **koin / berlian**. Bonus rank ditambah ke hadiah partisipasi. Asumsi anggaran draft adalah satu paket hadiah per pemain per minggu berdasarkan hasil tertinggi yang berhak dari Lokal, Asia, dan Global. Bonus 50% teratas dalam rencana proyek perlu dianggarkan bersama hadiah ini.

| Bracket | Minimum penghasilan (koin) | Partisipasi | Bonus #1 | Bonus #2 | Bonus #3 | Item khusus #1/#2/#3 |
|---|---:|---:|---:|---:|---:|---|
| Perunggu | 0 | 15 / 5 | 120 / 10 | 80 / 7 | 50 / 5 | Lencana Perunggu sesuai peringkat |
| Perak | 1000 | 20 / 5 | 210 / 13 | 140 / 9 | 95 / 6 | Lencana Perak sesuai peringkat |
| Emas | 5000 | 25 / 5 | 350 / 17 | 240 / 12 | 160 / 8 | Lencana Emas sesuai peringkat |
| Berlian | 15000 | 35 / 5 | 550 / 22 | 380 / 15 | 260 / 10 | Lencana Berlian sesuai peringkat |
| Master | 50000 | 50 / 5 | 850 / 28 | 600 / 20 | 420 / 13 | Lencana Master sesuai peringkat |

## 5. Harga Toko Alat

| Alat | Harga (koin) | Durasi atau pemakaian | Efek |
|---|---:|---|---|
| Kaleng Siram | 0 | Permanen, pakai ulang | Siram satu tanaman secara manual. |
| Sprinkler | 230 | 15 menit aktif | Siram area 3 × 3 secara otomatis. |
| Pupuk Biasa | 55 | 1 pemakaian pada 1 tanaman | Laju tumbuh +20% sampai panen. |
| Pupuk Super | 125 | 1 pemakaian pada 1 tanaman | Laju tumbuh +50% sampai panen. |
| Potion Luck | 220 | 5 menit, 1 dosis | Peluang mutasi ×2 selama aktif. |
| Potion Growth | 200 | 5 menit, 1 dosis | Laju tumbuh kebun ×2 selama aktif. |
| Gunting | 35 | 5 pemakaian | Cabut 1 tanaman per pemakaian, tanpa pengembalian bibit. |
| Cangkul | 90 | Permanen, pakai ulang | Buka aksi upgrade petak. Biaya upgrade mengikuti level. |

Asumsi anggaran adalah bonus tumbuh dari alat dan boost tidak bertumpuk pada tanaman yang sama. Terapkan bonus aktif tertinggi.

## Cek ekonomi awal

- **Koin:** contoh pemain awal dengan 24 Wortel, 12 Tomat, dan 6 Jagung menghasilkan sekitar 1.107,72 koin dari nilai jual ekspektasian tanpa mutasi atau alat. Dengan hadiah login tertinggi dan 3 misi berhadiah koin tertinggi, total masuk sekitar **1.338,72 koin**. Rencana belanja 840 koin bibit, 230 koin sprinkler, dan 300 koin upgrade adalah **1.370 koin**. Alat dan upgrade adalah belanja opsional.
- **Berlian:** login 25 ÷ 7 ditambah 12 dari misi menghasilkan rata-rata **15,57 berlian per hari**. Dengan rata-rata milestone 4–5 dari acuan AG, targetnya **19,57–20,57** sebelum kompetisi dan promo. Jika pemain memilih isi ulang stok 15 berlian setiap hari dan paket 50 berlian setiap 4 hari, contoh belanja rata-rata adalah **27,50 per hari**.
- Hasil di atas berlaku untuk skenario yang dihitung. Uji laju koin dan berlian saat mutasi, hadiah berkala, promo, dan belanja pemain aktif bersamaan.
