# Seed Hunt — Checklist Pengujian

Gunakan build staging, akun uji, dan jam uji untuk batas waktu. Catat hasil aktual tiap kasus. Batas, jadwal, dan efek mengikuti konfigurasi aktif.

### 1. Toko Bibit

- [ ] Happy path: Beli dengan saldo tepat dan periksa jumlah bibit, saldo, serta stok.
- [ ] Edge: Bandingkan stok sebelum, tepat saat, dan sesudah restock.
- [ ] Error: Jika stok habis, saldo dan tas tetap sama.
- [ ] Concurrency: Dua pembelian unit terakhir menghasilkan satu transaksi berhasil.

### 2. Toko Alat

- [ ] Happy path: Beli alat permanen dan consumable, lalu periksa kepemilikan dan jumlah.
- [ ] Edge: Coba beli ulang alat permanen dari panel lama dan cek label Dimiliki.
- [ ] Error: Alat tidak tersedia atau tas penuh mempertahankan saldo.
- [ ] Concurrency: Dua pembelian alat permanen tidak menagih dua kali.

### 3. Anti-macet

- [ ] Happy path: Penuhi syarat bantuan dan periksa satu bibit masuk.
- [ ] Edge: Uji batas cooldown dan jumlah klaim yang ditetapkan di konfigurasi.
- [ ] Error: Tolak bantuan jika masih punya bibit atau dana cukup.
- [ ] Concurrency: Dua pemeriksaan paralel memberi maksimal satu bantuan.

### 4. Mutasi

- [ ] Happy path: Panen tanaman dengan dua mutasi dan bandingkan nilai keluaran dengan formula aktif.
- [ ] Edge: Uji tiga mutasi, batas stack, eksklusi jenis, dan pembulatan berat.
- [ ] Error: Mutasi tak dikenal tidak menghapus isi inventori.
- [ ] Concurrency: Perubahan mutasi dan panen pada tick sama menghasilkan satu hasil konsisten.

### 5. Cuaca

- [ ] Happy path: Periksa banner dan buff saat jenis cuaca berubah.
- [ ] Edge: Uji tepat pada batas transisi dan akhir buff.
- [ ] Error: Setelah restart, cuaca dan waktu berakhir cocok dengan slot server.
- [ ] Concurrency: Pembaruan cuaca berulang hanya mengaktifkan satu set efek.

### 6. Trade

- [ ] Happy path: Kedua pemain menyetujui versi tawaran yang sama dan item berpindah.
- [ ] Edge: Perubahan tawaran menghapus persetujuan lama.
- [ ] Error: Putus koneksi atau tas penuh membatalkan trade tanpa item hilang.
- [ ] Concurrency: Satu item pada dua transaksi bersamaan hanya bisa berpindah sekali.

### 7. Kompetisi

- [ ] Happy path: Kirim tanaman yang valid, finalisasi, lalu periksa klaim satu kali.
- [ ] Edge: Uji tie-break dan nilai tepat pada ambang setiap bracket.
- [ ] Error: Simulasikan maintenance saat penjurian dan cek proses pemulihan.
- [ ] Concurrency: Dua server yang finalisasi menghasilkan satu hasil per pemain per minggu.

### 8. Ekonomi Berlian

- [ ] Happy path: Klaim sumber berlian dan belanjakan pada toko uji.
- [ ] Edge: Hitung pemasukan dan penyerapan untuk periode yang sama.
- [ ] Error: Saldo kurang menolak pembelian dan saldo tidak menjadi negatif.
- [ ] Concurrency: Dua pembelian yang melebihi saldo gabungan tidak keduanya berhasil.

### 9. Game Pass

- [ ] Happy path: Beli di staging dan verifikasi manfaat dari kepemilikan yang sah.
- [ ] Edge: Perbarui kondisi cache setelah perubahan kepemilikan.
- [ ] Error: Pembelian batal atau gagal tidak memberi manfaat.
- [ ] Concurrency: Notifikasi yang sama berulang tidak menggandakan manfaat.

### 10. Gifting

- [ ] Happy path: Kirim hadiah ke penerima yang dipilih dan cek barang masuk sekali.
- [ ] Edge: Penerima offline mendapat hadiah tertunda saat kembali.
- [ ] Error: Tolak self-gift atau item yang sudah dipindahkan.
- [ ] Concurrency: Gifting dan trade yang menyasar item sama hanya sukses sekali.

### 11. Chat

- [ ] Happy path: Pesan normal melewati jalur terfilter dan tampil ke penerima.
- [ ] Edge: Perintah yang sah memberi respons tanpa menyiarkan teks perintah.
- [ ] Error: Fixture standar tim untuk teks terlarang dan layanan gagal tidak meneruskan teks mentah.
- [ ] Concurrency: Perubahan blok dan kedatangan pesan memakai keadaan penerima yang berlaku.

### 12. Report dan Block

- [ ] Happy path: Lapor dan blok akun valid, lalu cek visibilitas pesan.
- [ ] Edge: Uji laporan pemain offline jika diperbolehkan.
- [ ] Error: Self-report ditolak tanpa membuat laporan.
- [ ] Concurrency: Pesan baru setelah blok terpasang tidak tampil.

### 13. Login Streak

- [ ] Happy path: Klaim hari berjalan dan cek progres beserta reward.
- [ ] Edge: Uji hari terlewat dan tepat sebelum atau sesudah batas UTC.
- [ ] Error: Setelah restart, klaim lama tetap ditolak.
- [ ] Concurrency: Dua sesi hari yang sama hanya memberi satu hadiah.

### 14. Misi Harian

- [ ] Happy path: Selesaikan 3 misi unik dan klaim bonus.
- [ ] Edge: Progres sebagian bertahan pada periode yang sama dan reset sesuai jadwal.
- [ ] Error: Klaim lintas periode mengikuti batas yang didefinisikan.
- [ ] Concurrency: Event di sekitar pergantian hari tercatat ke satu periode.

### 15. Kode Redeem

- [ ] Happy path: Tukar kode valid dan cocokkan hadiah.
- [ ] Edge: Uji kebijakan huruf besar atau kecil dan batas kuota.
- [ ] Error: Tolak kode kedaluwarsa atau telah diklaim.
- [ ] Concurrency: Klaim terakhir lintas server hanya berhasil sekali.

### 16. Matchmaking Hutan

- [ ] Happy path: Antre hingga masuk sesi grup yang benar.
- [ ] Edge: Saat timeout, keluar antrean dan coba lagi.
- [ ] Error: Putus koneksi saat teleport tidak menahan pemain lain.
- [ ] Concurrency: Dua pekerja antrean tidak mengalokasikan pemain yang sama.

### 17. Combat Hutan

- [ ] Happy path: Uji hit, perubahan fase bos, dan pembagian loot sesuai kontribusi.
- [ ] Edge: Hit pada ambang fase memicu transisi tepat sekali.
- [ ] Error: Fixture hit invalid tidak mengubah HP atau loot.
- [ ] Concurrency: Kejadian bos kalah bersamaan memfinalisasi satu pembagian loot.

### 18. PvP Hutan

- [ ] Happy path: Pertandingan sah berakhir dan pemain muncul kembali di zona aman.
- [ ] Edge: Uji kedua sisi batas zona dan nilai bracket persis di tepi.
- [ ] Error: Tolak aksi PvP ketika salah satu pemain di zona aman.
- [ ] Concurrency: Perubahan zona bertepatan dengan hit memakai status zona server yang konsisten.

### 19. Event

- [ ] Happy path: Mulai event dan cocokkan jadwal, diskon, dan hadiah.
- [ ] Edge: Uji awal akhir, overlap, serta tanggal musiman.
- [ ] Error: Event berakhir mengembalikan konfigurasi standar.
- [ ] Concurrency: Server yang beralih periode menampilkan satu aturan event efektif.
