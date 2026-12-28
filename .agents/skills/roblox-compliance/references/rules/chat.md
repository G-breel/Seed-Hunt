# Chat, teks & data pribadi

Teks dari pemain, chat, link keluar Roblox, dan data pribadi.

## RBX-CHT-001 Teks dari pemain wajib difilter
- Risk: tinggi · Check: otomatis · Source: https://create.roblox.com/docs/ui/text-filtering
- Teks yang tidak sepenuhnya kamu kontrol (isi TextBox, nama pet atau papan, teks yang disimpan di DataStore, kata acak, teks dari server luar) wajib lewat TextService:FilterStringAsync sebelum ditampilkan, setelah pemain menekan kirim. Game yang tidak memfilter bisa diturunkan sampai filternya dipasang.
- ANOJ note: Pesan donasi dari relay ANOJ termasuk teks dari luar; script ANOJ memfilternya lewat TextService sebelum tampil.

## RBX-CHT-002 Chat memakai TextChatService dan PolicyService
- Risk: tinggi · Check: otomatis · Source: https://about.roblox.com/community-standards
- Fitur seperti text chat wajib dideklarasikan lewat API PolicyService dan TextChatService. TextChatService memfilter chat sesuai akun tiap pemain; sistem chat buatan sendiri yang melewatinya dianggap mengakali sistem keselamatan.

## RBX-CHT-003 Jangan meminta atau menampilkan data pribadi
- Risk: tinggi · Check: otomatis · Source: https://about.roblox.com/community-standards
- Game tidak boleh meminta atau mendorong pemain membagikan email, password atau token, alamat dan lokasi, data keuangan, data medis, nomor telepon, username di platform lain, nomor identitas, foto atau suara diri, dan nama lengkap.

## RBX-CHT-004 Tidak boleh mengarahkan pemain keluar Roblox
- Risk: tinggi · Check: otomatis · Source: https://about.roblox.com/community-standards
- URL dan ajakan ke situs atau layanan di luar Roblox tidak boleh tampil di dalam game. Satu-satunya jalur resmi adalah fitur Social Links di halaman game, grup atau profil, yang hanya terlihat oleh pengguna 16+ yang lolos age check.
- ANOJ note: Jangan tampilkan link Saweria, Sociabuzz, BagiBagi atau Discord di dalam game. Script ANOJ hanya menampilkan nama donatur, nominal dan pesan.

## RBX-CHT-005 Data pemain tidak boleh dijual, dibagi, atau diprofilkan
- Risk: tinggi · Check: otomatis · Source: https://en.help.roblox.com/hc/en-us/articles/115004647846-Roblox-Terms-of-Use
- Data pribadi pemain yang kamu terima wajib dilindungi, dan tidak boleh dijual, dibagikan ke pihak ketiga, dipakai untuk membuat profil atau segmen pemain, atau digabungkan dengan data pribadi lain. Kirim data pemain keluar lewat HttpService hanya bila benar-benar perlu.

## RBX-CHT-006 Hapus data pemain saat ada permintaan RTBF
- Risk: tinggi · Check: ditanya · Source: https://create.roblox.com/docs/production/publishing/RTBF-and-creators
- Bila Roblox memberi tahu ada permintaan right to be forgotten, data pribadi pengguna itu wajib dihapus dari penyimpanan game. Cara yang disediakan: template penghapusan otomatis dengan token {UserId} di Data Stores Manager, atau webhook Right to Erasure untuk data yang tidak cocok dengan template.
