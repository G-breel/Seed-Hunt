# Seed Hunt — Spesifikasi UI untuk ForgeGUI

Semua ukuran memakai ruang layar aman dan titik tengah untuk modal. Ukuran modal desktop adalah acuan pada lebar 1.024 px ke atas. Pada layar di bawah 720 px, modal memakai UDim2.new(1, -24, 0.88, 0) dengan isi yang bisa digulir. Pertahankan hierarki dan gaya pertanian Seed Hunt.

- **Panel:** gradien vertikal dari `Color3.fromRGB(34, 46, 60)` ke `Color3.fromRGB(49, 65, 76)`. UICorner 12 px, padding 16 px, gap 12 px.
- **Tipografi:** judul GothamBold 24 px putih, isi SourceSans 18 px krem #FFF4DC, teks sekunder #D2DFE5, label tombol GothamBold 16 px. Bungkus judul panjang dan beri ruang agar harga serta angka lengkap.
- **Tombol:** primer oranye #FF9A3C dengan teks #24201A, sekunder krem #FFF4DC dengan teks #24201A, tindakan batal merah tua #9D3442 dengan teks putih. Minimum 44 × 44 px, radius 10 px. Gunakan outline fokus 2 px dan label untuk status, konfirmasi, serta kelangkaan. Warna tidak menjadi satu-satunya penanda.
- **Aksen:** hijau daun #4CAF50, biru langit #8FD3FF, emas #FFD23F, epik #A259FF. Efek glow opsional untuk pilihan aktif dan mutasi langka. Versi efek ringan meniadakan kilatan dan gerak berulang.
- **Interaksi:** tombol Tutup 44 × 44 px di kanan atas modal. Isi modal menggulir tanpa menggeser footer tindakan. Fokus awal menuju judul atau aksi utama, lalu kembali ke pemicu saat modal ditutup. Sediakan label untuk ikon HUD dan keterangan ketika aksi terkunci.

### HUD

- Ukuran `UDim2.new(1, 0, 1, 0)`
- Latar Transparan. Chip gelap ke #314856, radius 10.
- Font dan warna GothamBold 20 untuk saldo dan level. Putih.
- Tata letak Kiri atas: level 112 × 44 dan bar XP 112 × 8. Kanan atas: koin dan berlian masing-masing min. 112 × 44. Minimap 144 × 144 di kanan bawah, di atas aksi utama. Nav bawah: tombol 48 × 48. Pada ponsel kecil, minimap jadi tombol 44 × 44 yang membuka peta.

### Toko Bibit

- Ukuran `UDim2.new(0.86, 0, 0.76, 0)`
- Latar Panel standar dengan header gradien hijau tua #234A35 ke #386A42.
- Font dan warna GothamBold 24 putih. Harga SourceSansBold 18 emas.
- Tata letak Header memuat judul dan timer stok. Grid desktop 3 kolom × 2 baris yang terlihat, card min. 148 × 138, gap 12. Ikon 56, nama, kelangkaan, harga jual/beli, dan tombol Beli tinggi 44. Dua kolom pada ponsel sempit. Footer konfirmasi menampilkan biaya lengkap sebelum transaksi.

### Toko Alat

- Ukuran `UDim2.new(0.78, 0, 0.75, 0)`
- Latar Panel standar dengan gradien aksen #52371E ke #724E29.
- Font dan warna GothamBold 24 putih, harga emas.
- Tata letak Daftar vertikal. Baris min. 72 px: ikon 48, nama dan efek di tengah, harga lalu tombol Beli atau Pakai tinggi 44 di kanan. Baris bisa bertambah tinggi untuk deskripsi panjang. Tampilkan status aktif dan stok sebagai label.

### Inventori

- Ukuran `UDim2.new(0.84, 0, 0.76, 0)`
- Latar Panel standar, card #374856 ke #425867.
- Font dan warna GothamBold 24 putih, kuantitas krem.
- Tata letak Tab Bibit, Panen, Alat setinggi 44 di atas. Grid 5 kolom desktop atau 3 kolom ponsel, slot min. 72 × 76, jumlah di kanan bawah. Detail item di panel kanan 220 px pada desktop dan lembar bawah pada ponsel. Ketuk item untuk info.

### Ranking

- Ukuran `UDim2.new(0.80, 0, 0.78, 0)`
- Latar Panel standar, strip emas gelap #5C4A29 ke #786030 untuk tiga teratas.
- Font dan warna GothamBold 24 putih, keterangan peringkat jelas.
- Tata letak Tab wilayah Lokal, Asia, Global di atas. Filter bracket berupa chip 44 px yang dapat digulir. Daftar 10 baris min. 44 berisi peringkat, nama, dan skor. Baris pemain sendiri tampil di footer jika di luar 10 besar.

### Trade

- Ukuran `UDim2.new(0.86, 0, 0.75, 0)`
- Latar Panel standar, slot #293A44 ke #364B56.
- Font dan warna GothamBold 24 putih, nama pemain dapat membungkus.
- Tata letak Panel Tawaranmu dan Tawaran Mereka membagi lebar sama. Grid slot 3 × 2, slot min. 48 × 48. Di ponsel panel ditumpuk. Footer memuat status kedua pemain serta tombol Tolak dan Setuju masing-masing min. 104 × 44. Tampilkan kedua tawaran saat konfirmasi dan reset tanda setuju saat tawaran berubah.

### Kompetisi

- Ukuran `UDim2.new(0.84, 0, 0.78, 0)`
- Latar Panel standar dengan header #493655 ke #674979.
- Font dan warna GothamBold 24 putih, skor 24 emas.
- Tata letak Header berisi status dan timer. Pratinjau petak 16:9 di kiri, skor, bracket, dan hadiah di kanan. Pada ponsel pratinjau di atas. Footer aksi min. 120 × 44, ganti dengan teks status saat terkunci. Tampilkan hadiah hanya setelah hasil final.

### Pengaturan

- Ukuran `UDim2.new(0.62, 0, 0.68, 0)`
- Latar Panel standar tanpa efek dekoratif tambahan.
- Font dan warna GothamBold 24 putih, label dan angka volume krem.
- Tata letak Daftar vertikal dengan baris min. 56: Musik, Efek Suara, Efek Ringan. Slider musik dan SFX punya track visual 8 px dengan area sentuh 44 dan nilai persentase. Toggle berlabel Aktif atau Nonaktif.

### Tutorial

- Ukuran `UDim2.new(0.72, 0, 0, 154)`
- Latar Panel #324D38 ke #496249, radius 12.
- Font dan warna GothamBold 20 putih, dialog SourceSans 18 krem.
- Tata letak Dialog di bawah tengah di atas nav. Header langkah dan indikator progres; dialog maksimal beberapa baris sebelum menggulir. Tombol Lanjut dan Lewati min. 96 × 44, panah 28 × 28 mengarah ke target tanpa menutup hit area. Balik posisi panah di tepi layar.

### Kode Redeem

- Ukuran `UDim2.new(0.60, 0, 0, 260)`
- Latar Panel standar, field gelap #22302F ke #2B3A39.
- Font dan warna GothamBold 24 putih, field SourceSans 20 putih.
- Tata letak Isi panel: instruksi singkat, field selebar panel tinggi 48, tombol Tukar Kode 128 × 44, hasil tepat di bawah. Sisakan area untuk keyboard ponsel. Gunakan label keberhasilan, kedaluwarsa, dan sudah dipakai.

### Login Streak

- Ukuran `UDim2.new(0.82, 0, 0.65, 0)`
- Latar Panel standar, gradien header hijau #2D503A ke #497C51.
- Font dan warna GothamBold 24 putih, hadiah emas.
- Tata letak Tujuh kartu min. 76 × 86 dalam satu baris desktop. Susun 4 + 3 di ponsel. Per kartu tampilkan hari, ikon hadiah 36 dan status. Footer Klaim min. 120 × 44, timer/reset dan status sudah diklaim.

### Misi Harian

- Ukuran `UDim2.new(0.74, 0, 0.72, 0)`
- Latar Panel standar, kartu #30473F ke #3D5B4D.
- Font dan warna GothamBold 24 putih, progres krem.
- Tata letak Tiga kartu vertikal min. 80 px. Judul dan hadiah di atas bar progres 10 px, angka progres di samping, tombol Klaim 96 × 44. Footer menampilkan progres 3 misi dan bonus.

### Pencapaian

- Ukuran `UDim2.new(0.84, 0, 0.78, 0)`
- Latar Panel standar, card kategori #40364E ke #544363.
- Font dan warna GothamBold 24 putih, badge dan syarat krem.
- Tata letak Chip kategori setinggi 44. Grid badge 4 kolom desktop dan 2 di ponsel. Kartu min. 112 × 110 berisi ikon 40, nama, progres, dan status Terkunci atau Terbuka. Detail syarat dan hadiah lewat ketukan.

### Game Pass Shop

- Ukuran `UDim2.new(0.84, 0, 0.74, 0)`
- Latar Panel standar, gradien card #4A3A63 ke #64507D.
- Font dan warna GothamBold 24 putih, harga dan satuan Robux krem.
- Tata letak Grid 3 kartu pada desktop, satu kolom pada ponsel. Kartu min. 156 × 170 berisi ikon 54, nama, manfaat, harga, dan tombol Beli tinggi 44. Untuk pass yang dimiliki, ganti aksi dengan label Dimiliki.

### Gifting

- Ukuran `UDim2.new(0.76, 0, 0.72, 0)`
- Latar Panel standar dengan header #543A52 ke #754C70.
- Font dan warna GothamBold 24 putih, penerima dan item jelas.
- Tata letak Pilih penerima di atas dengan baris min. 48. Pilih item di bawah dalam grid slot 64 × 64. Ringkasan penerima, item, dan biaya sebelum tombol Kirim 128 × 44. Muat daftar pemain secara independen dari daftar item.

### Banner Cuaca

- Ukuran `UDim2.new(0.62, 0, 0, 58)`
- Latar Gradien #203745 ke #34546B, radius 10.
- Font dan warna GothamBold 16 putih, isi SourceSans 16 krem.
- Tata letak Atas tengah di bawah HUD. Ikon 28 × 28 di kiri, nama cuaca, efek aktif, dan timer dalam teks. Lebar ponsel UDim2.new(1, -24, 0, 58), tambah tinggi bila perlu. Jangan menutup menu atau mengambil fokus.

### Popup Mutasi

- Ukuran `UDim2.new(0.48, 0, 0, 128)`
- Latar Gradien #362A4E ke #5D437A, radius 12.
- Font dan warna GothamBold 22 putih dan jenis mutasi krem.
- Tata letak Tengah layar sedikit di atas titik bidik. Ikon mutasi 56 × 56, nama dan detail di bawah. Durasi tampilan contoh 2 detik, tanpa mengunci kontrol. Versi efek ringan memakai panel dan simbol statis.
