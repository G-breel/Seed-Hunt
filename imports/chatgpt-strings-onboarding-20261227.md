# Seed Hunt — Tutorial Pak Tani

| id | teks_dialog | highlight_elemen | posisi_arrow | bisa_skip |
|---|---|---|---|---|
| `on_welcome` | Selamat datang! Pak Tani di sini. Kita mulai dari bibit, nanti kebunmu ramai sendiri! | Dialog Pak Tani | Tanpa panah | Ya |
| `on_plot` | Ini kebunmu! Lihat tanah kosong itu? Di situlah kita mulai. | Lahan milik pemain | Di atas lahan, mengarah ke bawah | Ya |
| `on_buy_first` | Yuk, ke Toko Bibit. Pilih bibit pertamamu, Pak Tani tunggu di sini. | Toko Bibit dan tombol Beli | Di atas kios, lalu di atas tombol | Ya |
| `on_plant` | Pilih bibit dari Tas, lalu tanam di tempat kosong di kebunmu. | Bibit di Tas, lalu titik tanam yang valid | Di atas bibit, lalu di atas titik tanam | Ya |
| `on_water` | Haus juga tanamanmu! Pilih Kaleng Siram, lalu pakai di tanamanmu. | Kaleng Siram, lalu tanaman pemain | Di atas alat, lalu di atas tanaman | Ya |
| `on_grow` | Lihat hitung mundurnya. Kalau sudah habis, tanamanmu siap dipanen! | Timer tanaman | Di samping timer, mengarah ke timer | Ya |
| `on_harvest` | Sudah matang! Pilih tanamanmu, lalu tekan Panen. | Tanaman matang dan aksi Panen | Di atas tanaman, lalu di atas aksi Panen | Ya |
| `on_sell` | Bawa hasil panen ke Lapak Jual. Tekan Jual Semua kalau kamu mau menukar isi Tas Panen dengan koin. | Lapak Jual dan tombol Jual Semua | Di atas lapak, lalu di atas tombol | Ya |
| `on_buy_again` | Tanam, panen, jual. Nah, sekarang pakai koinmu buat beli bibit lagi! | Toko Bibit | Di atas kios, mengarah ke pintu masuk | Ya |
| `on_daily` | Buka Misi, lalu pilih Harian. Ada tantangan baru buat kebunmu! | Tab Harian di panel Misi | Di atas tab, mengarah ke bawah | Ya |
| `on_code` | Nih, kode dari Pak Tani: SEEDHUNT1. Masukkan di menu Kode! | Kolom kode di menu Kode | Di atas kolom, mengarah ke bawah | Ya |

Tampilkan langkah siram, misi, dan kode saat fiturnya dapat diakses. Pastikan `SEEDHUNT1` aktif sebelum menampilkan dialog kode. Lewati pembelian pertama jika pemain sudah punya bibit. Posisi panah relatif terhadap target dan bisa dibalik saat target dekat tepi layar.

## Ronde 10 — Alur inti dua tahap

| Tahap | Momen | Key | Status | Target dan kondisi tampil |
|---:|---|---|---|---|
| 1 | Masuk | `on_welcome` | Ada | Saat masuk dan HUD siap. |
| 1 | Dapat lahan | `on_plot` | Ada | Sorot lahan pemain setelah server mengonfirmasi kepemilikan. |
| 1 | Kamera menyorot kebun | `on_plot_camera` | BARU | Tampilkan saat kamera menyorot kebun. Langkah tetap bisa dilanjutkan saat efek gerak dikurangi. |
| 1 | Panah ke bibit gratis | `on_free_seed_arrow` | BARU | Arahkan panah ke slot Wortel di Tas atau hotbar setelah bibit sudah ada. |
| 2 | Tanam | `on_plant` | Ada | Sorot bibit terpilih, lalu titik tanah yang valid. |
| 2 | Hitung mundur | `on_grow_timer` | BARU | Isi {time} dari timer Wortel awal, misalnya 30 detik. Lewati jika tanaman sudah matang. |
| 2 | Panen | `on_harvest` | Ada | Sorot tanaman setelah statusnya siap panen. |
| 2 | Panah ke Lapak Jual | `on_sell_arrow` | BARU | Nyalakan panah setelah panen masuk Tas; arahkan ke Lapak Jual. |
| 2 | Panah ke Toko Bibit | `on_shop_arrow` | BARU | Nyalakan panah setelah penjualan berhasil; arahkan ke kios. |

| Key BARU | Dialog ID | Dialog EN |
|---|---|---|
| `on_plot_camera` | Lihat! Kamera akan menunjukkan letak kebunmu. | Look! The camera will show you where your garden is. |
| `on_free_seed_arrow` | Ikuti panah ke bibit gratismu. Pilih Wortel untuk mulai! | Follow the arrow to your free seeds. Pick Carrot to start! |
| `on_grow_timer` | Wortelmu siap dipanen dalam {time}. Lihat timernya, ya! | Your carrot will be ready in {time}. Watch the timer! |
| `on_sell_arrow` | Ikuti panah ke Lapak Jual, lalu pilih Jual Semua saat siap. | Follow the arrow to the Sell Stall, then choose Sell All when you're ready. |
| `on_shop_arrow` | Ikuti panah ke Toko Bibit. Pakai koinmu untuk membeli bibit lagi! | Follow the arrow to the Seed Shop. Use your coins to buy more seeds! |

Alur ini memakai bibit awal yang sudah diberikan. Pakai langkah beli pertama sebagai fallback untuk pemain tanpa bibit, dan tampilkan siram, misi, serta kode saat fiturnya aktif. Gunakan nilai timer dari game, dengan 30 detik sebagai acuan Wortel awal; lanjutkan bila status tanam, panen, atau jual berhasil. Panah mengarah ke objek atau kontrol pada langkah aktif.
