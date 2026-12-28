# Seed Hunt — Risiko dan Edge Case

Daftar ini memuat hipotesis untuk review, bukan temuan dari build. Gunakan bersama [Checklist Pengujian](chatgpt-test-cases-20261227.md).

### 1. Toko Bibit

- **Stok negatif.** Penyebab: Pengecekan stok dan saldo memakai snapshot berbeda. Pencegahan: Validasi serta komit saldo, stok, dan tas sebagai satu operasi.
- **Stok lama di UI.** Penyebab: Panel masih memakai versi sebelum restock. Pencegahan: Kirim versi stok dan perbarui panel saat transaksi ditolak.
- **Saldo terpotong tanpa bibit.** Penyebab: Penyimpanan berhenti di tengah. Pencegahan: Simpan saldo dan inventori dalam satu perubahan yang konsisten.

### 2. Toko Alat

- **Tagihan kedua.** Penyebab: Kepemilikan dibaca terlalu dini. Pencegahan: Periksa hak pada saat komit pembelian.
- **Consumable hilang.** Penyebab: Jumlah dikurangi sebelum efek dipasang. Pencegahan: Validasi target dan commit pemakaian bersama efek.
- **Durasi meleset.** Penyebab: Efek mengikuti penghitung lokal yang hilang saat keluar. Pencegahan: Simpan waktu berakhir menurut jam server.

### 3. Anti-macet

- **Klaim ganda.** Penyebab: Penanda klaim terlambat disimpan. Pencegahan: Tambahkan bibit dan penanda klaim bersamaan.
- **Pemain terjebak.** Penyebab: Saldo dan bibit dihitung dari snapshot berbeda. Pencegahan: Nilai syarat dari satu versi profil.
- **Cooldown lenyap saat pindah server.** Penyebab: Waktu bantuan hanya tersimpan lokal. Pencegahan: Simpan waktu klaim di profil.

### 4. Mutasi

- **Pengali terhitung ganda.** Penyebab: Penilai mengalikan ulang nilai panen. Pencegahan: Hitung dari komponen dasar sekali.
- **Stack tidak valid.** Penyebab: Mutasi paralel memakai daftar lama. Pencegahan: Serialkan perubahan dan validasi batas pada komit.
- **Bobot berbeda.** Penyebab: Harga dan tampilan memakai pembulatan terpisah. Pencegahan: Tetapkan unit penyimpanan yang sama dan bulatkan untuk tampilan.

### 5. Cuaca

- **Dua buff aktif.** Penyebab: Efek lama berhenti setelah efek baru mulai. Pencegahan: Ganti versi cuaca beserta efek pada transisi yang sama.
- **Slot berubah saat restart.** Penyebab: Siklus dimulai dari umur server. Pencegahan: Turunkan ID slot dan waktu akhir dari jadwal yang tetap.
- **Timer terlalu lama.** Penyebab: Klien mulai hitung ketika pesan tiba. Pencegahan: Kirim waktu berakhir dan hitung terhadap jam tersinkron.

### 6. Trade

- **Persetujuan salah versi.** Penyebab: Tawaran dapat berubah setelah satu pihak setuju. Pencegahan: Ikat persetujuan ke versi tawaran.
- **Tas penuh saat komit.** Penyebab: Inventori berubah setelah ringkasan dibuat. Pencegahan: Periksa ruang dan kepemilikan pada komit.
- **Trade separuh.** Penyebab: Penyimpanan salah satu profil gagal. Pencegahan: Lacak tahap transaksi untuk pemulihan tanpa transfer ulang.

### 7. Kompetisi

- **Bracket salah.** Penyebab: Skor panen disamakan dengan total penghasilan. Pencegahan: Pisahkan metrik dan validasi data kanonik.
- **Hadiah ganda.** Penyebab: Pemain terdaftar pada beberapa papan. Pencegahan: Gunakan ID minggu dan pemain untuk memilih satu paket yang berhak.
- **Entri lewat deadline.** Penyebab: UI masih menampilkan aksi ikut. Pencegahan: Validasi deadline di server.

### 8. Ekonomi Berlian

- **Saldo negatif.** Penyebab: Dua transaksi membaca saldo lama. Pencegahan: Serialkan perubahan saldo profil.
- **Klaim tanpa hadiah.** Penyebab: Penanda klaim tersimpan sebelum saldo. Pencegahan: Simpan penanda dan hadiah bersama.
- **Pemasukan melonjak.** Penyebab: Bonus event dan reward dinyalakan bersamaan. Pencegahan: Ukur penerbitan dan penyerapan per sumber.

### 9. Game Pass

- **Hak prematur.** Penyebab: Menutup prompt dianggap berhasil. Pencegahan: Aktifkan dari verifikasi kepemilikan.
- **Cache mengalahkan hasil terbaru.** Penyebab: Nilai lama dipakai setelah pembelian. Pencegahan: Refresh cache saat hasil terkonfirmasi.
- **Manfaat berlipat.** Penyebab: Pass permanen dieksekusi seperti hadiah berkali-kali. Pencegahan: Turunkan bonus dari kumpulan hak yang dimiliki.

### 10. Gifting

- **Penerima keliru.** Penyebab: Nama tampilan dapat sama. Pencegahan: Konfirmasi dengan ID akun yang dipilih.
- **Hadiah offline hilang.** Penyebab: Notifikasi langsung dipakai sebagai penyimpanan. Pencegahan: Simpan hadiah tertunda sebelum kirim notifikasi.
- **Barang terkirim ganda.** Penyebab: Trade dan gift memakai cek terpisah. Pencegahan: Serialkan transfer item dan catat ID pengiriman.

### 11. Chat

- **Teks mentah tampil.** Penyebab: UI fallback memakai draft saat hasil filter terlambat. Pencegahan: Tampilkan hanya hasil filter yang siap.
- **Respons perintah tersebar.** Penyebab: Jalur perintah dan publikasi tidak dipisah. Pencegahan: Kirim respons hanya ke pihak yang berhak.
- **Urutan salah.** Penyebab: Layanan filter selesai tidak berurutan. Pencegahan: Kelola urutan dengan ID pesan server.

### 12. Report dan Block

- **Salah target.** Penyebab: Pemilih akun bergantung pada nama tampilan. Pencegahan: Gunakan ID akun stabil.
- **Blok putus setelah rejoin.** Penyebab: Keadaan hanya tersimpan di UI. Pencegahan: Pulihkan blok dari sumber yang benar saat masuk.
- **Laporan rangkap.** Penyebab: Tombol dapat ditekan saat permintaan berjalan. Pencegahan: Catat ID pengajuan dan status pending.

### 13. Login Streak

- **Hari salah.** Penyebab: Tanggal perangkat dipakai untuk reset. Pencegahan: Gunakan zona reset dan waktu server.
- **Hadiah ganda.** Penyebab: Riwayat klaim dan hadiah tidak atomik. Pencegahan: Komit keduanya bersama.
- **Streak terhapus.** Penyebab: Migrasi profil memberi default yang menimpa nilai sebelumnya. Pencegahan: Pakai skema berversi dengan migrasi eksplisit.

### 14. Misi Harian

- **Progress salah periode.** Penyebab: Misi hanya memakai ID tanpa tanggal. Pencegahan: Simpan ID periode pada progres dan klaim.
- **Progres ganda.** Penyebab: Satu aksi dilaporkan melalui dua jalur. Pencegahan: Hitung event kanonik satu kali.
- **Bonus dobel.** Penyebab: Panel berbeda memicu klaim di saat sama. Pencegahan: Simpan satu klaim bonus per periode.

### 15. Kode Redeem

- **Kuota terlampaui.** Penyebab: Batas dihitung dari cache lokal. Pencegahan: Gunakan reservasi atomik di sumber global.
- **Kuota habis tanpa hadiah.** Penyebab: Profil gagal menyimpan setelah reservasi. Pencegahan: Simpan status pending dan ID penukaran untuk pemulihan.
- **Kode tutorial mati.** Penyebab: Kode dan langkah tutorial diaktifkan terpisah. Pencegahan: Tampilkan dialog hanya ketika kode aktif.

### 16. Matchmaking Hutan

- **Antrean macet.** Penyebab: Status teleport gagal tidak melepas reservasi. Pencegahan: Beri kedaluwarsa dan status gagal yang jelas.
- **Grup terpecah.** Penyebab: Tidak semua anggota menerima hasil teleport. Pencegahan: Pantau hasil per anggota dan beri opsi pemulihan.
- **Slot hantu.** Penyebab: Pemain keluar tanpa membersihkan antrean. Pencegahan: Pakai lease slot yang berakhir atau dapat dibatalkan.

### 17. Combat Hutan

- **Hit terhitung ulang.** Penyebab: Callback aksi tiba lebih dari sekali. Pencegahan: Gunakan identitas aksi yang unik.
- **Fase lompat.** Penyebab: HP berubah serentak saat transisi. Pencegahan: Serialkan perubahan fase bos.
- **Loot berpindah penerima.** Penyebab: Kontribusi bergeser saat finalisasi. Pencegahan: Bekukan snapshot kontribusi saat bos kalah.

### 18. PvP Hutan

- **Zona aman terlambat.** Penyebab: Resolusi hit membaca status sebelumnya. Pencegahan: Evaluasi zona saat resolusi.
- **Bracket tepi salah.** Penyebab: Dua komponen memakai perbandingan berbeda. Pencegahan: Bagikan definisi ambang kanonik.
- **Penalti dobel.** Penyebab: Pingsan dan respawn mencatat biaya terpisah. Pencegahan: Hubungkan penalti ke satu ID kekalahan.

### 19. Event

- **Harga checkout berubah.** Penyebab: Banner dari versi event lama. Pencegahan: Validasi versi dan minta konfirmasi ulang jika harga berganti.
- **Bonus tumpang tindih.** Penyebab: Dua event mengatur efek yang sama. Pencegahan: Tentukan prioritas atau aturan stacking eksplisit.
- **Tanggal musiman meleset.** Penyebab: Jadwal bergantung pada zona perangkat. Pencegahan: Gunakan timestamp awal dan akhir konfigurasi resmi.
