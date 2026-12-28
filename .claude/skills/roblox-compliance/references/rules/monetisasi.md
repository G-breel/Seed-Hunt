# Monetisasi & ekonomi

Item acak berbayar, trade, promo, dan transaksi di luar Roblox.

## RBX-MON-001 Peluang item acak berbayar wajib ditampilkan
- Risk: tinggi · Check: otomatis · Source: https://create.roblox.com/docs/production/monetization/paid-random-items
- Gacha, telur, peti, roda putar, potion acak, upgrade berpeluang gagal, dan item gabungan yang dibeli dengan Robux, atau dengan mata uang, kunci atau tiket yang dibeli dengan Robux, wajib menampilkan semua hasil beserta persentasenya sebelum dibeli. Totalnya harus tepat 100% (pembulatan boleh dengan catatan); kalau hasilnya banyak, pakai pop-up berlabel jelas seperti "Info", bukan ikon (i) saja. Paket yang berisi satu item acak dihitung sebagai item acak berbayar.

## RBX-MON-002 Penambah peluang dijelaskan dengan angka
- Risk: sedang · Check: otomatis · Source: https://create.roblox.com/docs/production/monetization/paid-random-items
- Luck boost, sistem pity, dan rate-up wajib dijelaskan efeknya dalam angka sebelum dibeli, dan peluang yang tampil ikut berubah selama efeknya aktif. Hasil yang hanya bisa didapat sekali memperbarui sisa peluang untuk pemain itu.

## RBX-MON-003 Setiap hasil acak harus bermanfaat
- Risk: sedang · Check: ditandai · Source: https://about.roblox.com/community-standards
- Item acak berbayar tidak boleh punya hasil yang membuat pembeli kehilangan bayarannya tanpa mendapat apa pun.

## RBX-MON-004 Pemain yang dibatasi: ArePaidRandomItemsRestricted
- Risk: tinggi · Check: otomatis · Source: https://create.roblox.com/docs/production/monetization/paid-random-items
- Cek PolicyService:GetPolicyInfoForPlayerAsync untuk setiap pemain. Bila ArePaidRandomItemsRestricted bernilai true, terapkan minimal satu: jalur gratis yang bisa diraih, urutan hasil tetap yang diumumkan, jual hasilnya langsung dengan harga nilai harapannya, sembunyikan itemnya, blokir pembelian dengan pesan, atau pindahkan pemain dari area itu.

## RBX-MON-005 Trade item berbayar: IsPaidItemTradingAllowed
- Risk: tinggi · Check: otomatis · Source: https://create.roblox.com/docs/production/monetization/paid-random-items
- Kalau pemain bisa men-trade item yang dibeli dengan Robux atau mata uang berbayar, cek IsPaidItemTradingAllowed; pemain yang tidak berhak tidak boleh men-trade item berbayar maupun hasil item acak berbayar.

## RBX-MON-006 Hadiah acak gratis tidak wajib menampilkan peluang
- Risk: rendah · Check: otomatis · Source: https://create.roblox.com/docs/production/monetization/virtual-items
- Hadiah acak yang didapat dari aksi tanpa Robux atau mata uang berbayar, misalnya kunci yang ditemukan di map, tidak wajib menampilkan peluangnya.

## RBX-MON-007 Menjual item atau fitur game di luar Roblox
- Risk: tinggi · Check: ditanya · Source: https://about.roblox.com/community-standards
- Developer tidak boleh sendiri memakai layanan di luar Roblox untuk menjual item, fitur eksklusif atau peningkatan dalam game demi uang atau Robux, langsung maupun dibundel dengan transaksi lain. Promosi di luar platform yang dibundel dengan hadiah dalam game harus lewat perjanjian dengan Roblox.
- ANOJ note: Ini menyentuh relay donasi ANOJ: bila donasi dari Saweria, Sociabuzz atau BagiBagi memberi pemain item, fitur atau keuntungan di game, itu berisiko dianggap menjual di luar Roblox. ANOJ menyediakan alatnya; keputusan dan risikonya ada pada pemilik game.

## RBX-MON-008 Mengakali sistem pembayaran Roblox
- Risk: tinggi · Check: ditanya · Source: https://about.roblox.com/community-standards
- Dilarang menghindari sistem atau biaya pembayaran Roblox, termasuk memberi keuntungan tidak langsung untuk pembelian di sistem lain, jual beli Robux lewat pihak ketiga (kecuali gift card resmi), dan transaksi akun atau item game di pasar luar Roblox.
- ANOJ note: Relevan untuk relay donasi; lihat RBX-MON-007.

## RBX-MON-009 Donasi amal dilarang, tip jar Robux boleh
- Risk: sedang · Check: ditandai · Source: https://about.roblox.com/community-standards
- Game tidak boleh menggalang donasi amal, misalnya meminta Robux untuk crowdfunding atau mengklaim sebagian penjualan untuk sebuah tujuan. Fitur tip jar dengan Robux boleh, asalkan jelas bahwa pemain tidak mendapat apa pun sebagai balasannya.
- ANOJ note: Aturan tip jar ini tentang Robux. Donasi lewat platform di luar Roblox tidak disebut di sini; lihat RBX-MON-007.

## RBX-MON-010 Kode promo dan hadiah gratis
- Risk: sedang · Check: ditanya · Source: https://en.help.roblox.com/hc/en-us/articles/10549651908244
- Kode promo boleh memberi hadiah virtual bila hadiahnya hanya berlaku di game itu, tidak bernilai Robux atau uang, cara klaimnya diumumkan secara publik, tidak butuh transaksi, dan semua syarat itu disebutkan di setiap materi promosi. Kode unik per pemain, item Marketplace, atau kode di kemasan produk butuh perjanjian dengan Roblox.

## RBX-MON-011 Kontes dan undian berhadiah bernilai uang
- Risk: tinggi · Check: ditanya · Source: https://about.roblox.com/community-standards
- Kontes, undian, permainan untung-untungan atau kompetisi pemain dengan hadiah Robux atau apa pun yang bernilai uang tidak boleh dipromosikan tanpa keterlibatan langsung Roblox.

## RBX-MON-012 Jangan mencabut fitur yang sudah dibeli
- Risk: sedang · Check: ditanya · Source: https://about.roblox.com/community-standards
- Menjual konten atau fitur dengan Robux lalu menghapusnya dari pembeli tanpa pemberitahuan yang layak termasuk penipuan ekonomi.

## RBX-MON-013 Produk fisik lewat program Commerce
- Risk: sedang · Check: ditanya · Source: https://en.help.roblox.com/hc/en-us/articles/36495190721172
- Produk fisik hanya boleh dijual di game lewat program Commerce Roblox, dengan toko Shopify yang diizinkan, dan wajib mengikuti Commerce Standards.
