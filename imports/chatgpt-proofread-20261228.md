# Seed Hunt — Proofread LocalizationEntries

Audit draf [LocalizationEntries.luau](draft/LocalizationEntries.luau) terhadap [CSV lokalisasi](chatgpt-localization-table.csv). Teks diperiksa untuk pemain usia 10–15 tahun. Hasil di bawah adalah saran penerapan untuk Claude Code.

## Temuan sebelum integrasi

| Temuan | Dampak | Tindak lanjut |
|---|---|---|
| 104 key belum masuk draft | 82 key UI lanjutan dan 22 deskripsi pendek atau tooltip alat belum tersedia di modul. | Ambil 104 key yang belum ada dari CSV. Pasang sesuai kesiapan fitur dan pertahankan key yang sudah dipakai pemanggil. |
| 71 entri memakai ID sebagai sumber EN | 60 entri nama dan syarat pencapaian serta 11 dialog onboarding tampil dalam Indonesia ketika sumber Inggris digunakan. | Ambil kolom en dari CSV untuk 71 key tersebut. Simpan terjemahan Indonesia di Values.id dan gunakan teks Inggris sebagai Source jika bahasa sumber tabelnya Inggris. |
| Angka harga dan batas menjadi teks tetap | Harga isi ulang pada skip_restock dan kapasitas 500 pada cap_warn bisa tertinggal saat konfigurasi berubah. | Sinkronkan dengan konfigurasi aktif. Jika beralih ke placeholder baru, ubah data yang dikirim pemanggil dan teks ID–EN dalam perubahan yang sama. |
| Istilah ukuran kebun dan nama hasil tidak seragam | Inventori atau Tas Panen, plot atau petak, dan Market Stall atau Sell Stall dapat tampak seperti fitur berbeda. | Gunakan petak/plot, Lapak Jual/Market Stall, Tas Panen/Harvest Bag, dan berlian/diamonds untuk label pemain. Untuk label Lapak di CSV onboarding, sesuaikan bersama judul layar. |

Sembilan entri yang teks ID dan EN-nya sama merupakan label yang sah, seperti Sprinkler, Asia, atau teks yang seluruh isinya placeholder. Kemiripan ini sendiri tidak menunjukkan terjemahan hilang.

## Koreksi teks yang disarankan

| Key | ID usulan | EN usulan | Catatan |
|---|---|---|---|
| `desc_Tomat` | Tanam bibit ini untuk memanen tomat merah yang berair. | Plant this seed to harvest juicy red tomatoes. | Kalimat lebih langsung dan sejalan dengan tooltip bibit lain. |
| `tool_fertilizer_desc` | Pakai pupuk untuk memberi efek pada tanaman. | Use fertilizer to give a crop a boost. | Teks generik aman untuk katalog beberapa varian. Pakai tooltip varian untuk efek tumbuh atau peluang mutasi yang benar-benar tersedia. |
| `tool_potion_desc` | Beri tanamanmu efek sementara. | Give your crops a temporary boost. | Bahasa tombol lebih akrab dan kosakata ramuan konsisten. |
| `odds_random_seed` | Peluang tiap bibit | Odds for each seed | Jadikan judul panel peluang singkat dan pakai istilah yang biasa di UI. |
| `restock_timer` | Stok alat baru dalam {time} | Tool shop restocks in {time} | Inggris lebih natural. Pertahankan placeholder {time}. |
| `comp_lock` | Petak spesial akan terkunci dalam {time} | The special plot locks in {time} | Bedakan hitung mundur dari status setelah terkunci. |
| `err_money` | Koinmu belum cukup! | Not enough coins! | Nada ramah dengan arti jelas. |
| `hud_capmax` | Batas petak tercapai! | Max plots reached! | Hapus singkatan yang kurang jelas bagi pemain baru. |
| `bag_empty` | Belum ada hasil panen. | No crops yet. | Sebut hasil panen dan samakan tanda baca. |
| `sell_title` | Lapak Jual | Market Stall | Hindari frasa Inggris yang kaku. Pakai istilah yang sama pada tutorial. |
| `sell_total` | Terjual seharga {n} koin | Sold for {n} coins | Perjelas bahwa ini ringkasan transaksi selesai. |
| `mut_desc_listrik` | Berkilau dengan percikan listrik dan laku lebih mahal! | Crackles with electricity and sells for more! | Bedakan Listrik dari efek kilau Emas. |
| `mut_desc_raksasa` | Ukurannya jumbo dan lebih berat! | Jumbo-sized and extra heavy! | Kalimat lebih natural. |
| `ach_plant_first_name` | Bibit Pertama | First Seed | Judul pendek dan terjemahan langsung. |
| `on_welcome` | Selamat datang! Pak Tani di sini. Yuk, mulai kebunmu dari satu bibit! | Welcome! Farmer Tani here. Let’s start your garden with one seed! | Gunakan sumber Inggris untuk dialog yang sebelumnya hanya punya Indonesia. |
| `on_sell` | Bawa hasil panen ke Lapak Jual. Pilih Jual Semua untuk menukarnya dengan koin. | Take your crops to the Market Stall. Choose Sell All to trade them for coins. | Samakan nama lapak dengan label layar dan pendekkan dialog. |

## Kontrak placeholder

- Pertahankan `{waktu}` pada `shop_restock`, `{time}` pada `restock_timer`, dan `{cuaca}` serta `{sisa}` pada banner yang sudah ada. Nama boleh diseragamkan saat pemanggil diperbarui bersamaan.
- `{cost}` pada konfirmasi beli mencakup mata uang. Untuk upgrade, label sudah memiliki satuan koin, jadi isikan angka saja.
- Tampilkan nama bibit, mutasi, dan cuaca dalam bahasa pemain sebelum memasukkannya ke template. Tinjau panjang teks dan isi fallback di UI pada staging.

## Hasil pemeriksaan

Draf memuat 208 key unik. Semua Values.id cocok dengan kolom id. Placeholder di 28 entri cocok antara ID dan EN. Keenam belas usulan koreksi mempertahankan placeholder yang sudah dipakai.
