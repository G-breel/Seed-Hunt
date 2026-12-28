# Aplikasi pihak ketiga & API

Layanan di luar Roblox yang memakai data atau API Roblox, termasuk alat seperti api.anoj.ing.

## RBX-APP-001 Jangan meminta API key milik pengguna lain
- Risk: tinggi · Check: ditanya · Source: https://en.help.roblox.com/hc/en-us/articles/37924211313044
- Aplikasi pihak ketiga tidak boleh meminta API key Roblox dari pengguna lain. Jalur resminya adalah aplikasi OAuth 2.0 dengan scope seminimal mungkin.
- ANOJ note: api.anoj.ing saat ini meminta API key Open Cloud dengan izin messaging-service:publish. Opsi sambung lewat OAuth sedang direncanakan; pemakai API key menanggung risikonya.

## RBX-APP-002 Minta scope seminimal mungkin
- Risk: sedang · Check: ditanya · Source: https://en.help.roblox.com/hc/en-us/articles/37924211313044
- Aplikasi hanya boleh meminta scope yang dibutuhkan fungsi utamanya. Roblox meninjau akses aplikasi dan bisa membatasi data atau memasang rate limit.

## RBX-APP-003 Tindakan otomatis yang dilarang
- Risk: tinggi · Check: ditanya · Source: https://en.help.roblox.com/hc/en-us/articles/37924211313044
- Aplikasi tidak boleh menambah atau menghapus teman, mengirim pesan atau memulai voice chat atas nama pengguna, masuk game otomatis tanpa izin, menggerakkan karakter otomatis (kecuali game AFK), voting atas nama pengguna, mengklaim hadiah, kupon atau mata uang, trade otomatis tanpa izin, login, captcha atau pembuatan akun massal, dan klik, like atau share palsu.

## RBX-APP-004 Dilarang melacak pemain lintas game
- Risk: tinggi · Check: ditanya · Source: https://en.help.roblox.com/hc/en-us/articles/37924211313044
- Pengguna Roblox tidak boleh dilacak lintas game kecuali untuk memoderasi dan memperbaiki game sendiri. Membagikan identitas pemain ke kreator lain atau pihak ketiga, memakai layanan pelacak, dan fingerprinting dilarang; pengguna hanya boleh diidentifikasi lewat user id.
- ANOJ note: Karena aturan ini, ANOJ tidak membuat daftar ban atau exploiter bersama antar game.

## RBX-APP-005 Data dari API Roblox
- Risk: tinggi · Check: ditanya · Source: https://en.help.roblox.com/hc/en-us/articles/37924211313044
- Data dari API Roblox tidak boleh dijual atau dipakai melatih AI, wajib dihapus bila akses API hilang, dan geolokasi tidak boleh dipakai untuk pelacakan terus-menerus. Penjualan atau pindah tangan aplikasi wajib dilaporkan ke Roblox.

## RBX-APP-006 Pakai API sesuai dokumentasi dan batasnya
- Risk: sedang · Check: otomatis · Source: https://en.help.roblox.com/hc/en-us/articles/115004647846-Roblox-Terms-of-Use
- API hanya boleh diakses dengan cara yang terdokumentasi, tanpa menyamarkan identitas klien, tanpa melewati rate limit, dan tanpa menjual atau menyewakan aksesnya. Roblox boleh memantau dan menangguhkan akses. Game yang melewati batas platform tanpa Extended Services dipotong Robux-nya, dan bisa dijadikan private bila saldonya kurang.
