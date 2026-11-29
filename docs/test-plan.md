# Test Plan KosFinder

Daftar skenario ini mencakup seluruh acceptance criteria (AC) di `docs/PRD.md` dan persyaratan NFR yang dapat diuji. Kolom **Hasil nyata** dan **Lulus** sengaja dikosongkan untuk diisi setelah pengujian benar-benar dilakukan di aplikasi, Supabase, atau pemeriksaan repository.

## Persiapan

- Siapkan aplikasi dengan konfigurasi Supabase uji dan koneksi internet.
- Siapkan dua akun pemilik terverifikasi (A dan B) serta data kos uji: kos Rp900.000 dan Rp2.500.000 di Singaraja, kos di area lain, variasi fasilitas, dan satu kos milik A untuk pengujian kepemilikan.
- Untuk skenario kosong, gunakan proyek/database uji tanpa data kos yang aktif. Jangan menghapus data produksi.
- Untuk skenario jaringan, matikan/nyalakan internet pada perangkat uji.
- Untuk menguji batas RLS langsung ke backend, gunakan kredensial anon dan sesi akun yang sesuai; jangan menaruh key atau password di hasil pengujian.
- Isi **Lulus** dengan `Lulus` atau `Gagal` hanya setelah skenario dicoba; jika belum dicoba, biarkan kosong.

| ID | AC terkait | Langkah | Hasil yang diharapkan | Hasil nyata | Lulus |
|---|---|---|---|---|---|
| TP01 | US01-AC1 | Buka beranda tanpa login saat data kos tersedia. | Daftar tampil terurut dari yang terbaru dan tiap item menampilkan nama, tipe, area, serta harga bulanan/tahunan dalam format Rupiah. | | |
| TP02 | US01-AC2 | Pada database uji tanpa kos aktif, buka beranda. | Pesan "Belum ada kos" tampil. | | |
| TP03 | US01-AC3, NFR3 | Matikan internet lalu buka atau muat ulang beranda. | Pesan gagal memuat dan tombol "Coba lagi" tampil; aplikasi tidak crash. | | |
| TP04 | US01-AC3, NFR3 | Setelah TP03, nyalakan internet lalu tekan "Coba lagi". | Aplikasi memuat ulang daftar dan menampilkan data jika tersedia, tanpa perlu memulai ulang aplikasi. | | |
| TP05 | US02-AC1 | Dari daftar, buka salah satu kos yang memiliki semua informasi uji. | Detail menampilkan nama, tipe, alamat, area, harga bulanan/tahunan, fasilitas, deskripsi, jumlah kamar, nomor kontak, dan tombol hubungi. | | |
| TP06 | US02-AC2 | Buka detail kos aktif, hapus sementara kos itu melalui akun pemilik, lalu muat ulang detail. | Pesan "Kos tidak ditemukan" tampil dan pengguna dapat kembali ke daftar. | | |
| TP07 | US03-AC1 | Dengan kos di Singaraja tersedia, cari "singaraja", lalu cari "Singaraja". | Kedua pencarian menghasilkan daftar yang sama dan hanya menampilkan kos dengan area yang cocok. | | |
| TP08 | US03-AC2 | Cari "zzz" saat tidak ada area yang cocok. | Pesan "Tidak ada kos yang cocok" tampil. | | |
| TP09 | US03-AC3 | Setelah pencarian menghasilkan subset, kosongkan kolom pencarian. | Semua kos yang memenuhi filter lain tampil kembali. | | |
| TP10 | US04-AC1 | Siapkan kos Rp900.000 dan Rp2.500.000, lalu atur harga maksimum Rp2.000.000. | Kos Rp900.000 tampil dan kos Rp2.500.000 tidak tampil. | | |
| TP11 | US04-AC1 | Atur batas minimum dan maksimum tepat pada harga salah satu kos uji. | Kos yang harganya sama dengan batas tetap tampil (batas inklusif). | | |
| TP12 | US04-AC2 | Pilih fasilitas WiFi pada filter. | Hanya kos yang memiliki fasilitas WiFi tampil. | | |
| TP13 | US04-AC3 | Terapkan filter harga/fasilitas yang tidak cocok dengan kos mana pun. | Pesan "Tidak ada kos yang cocok" dan tombol "Reset filter" tampil. | | |
| TP14 | US04-AC4 | Masukkan huruf (mis. "abc") pada kolom harga, lalu coba masukkan angka negatif. | Kedua input ditolak dengan pesan validasi; filter yang sedang berlaku tidak berubah. | | |
| TP15 | US04-AC5 | Ubah pengurutan ke terbaru, termurah, lalu termahal. | Urutan daftar berubah sesuai pilihan; termurah/termahal memakai periode harga yang dipilih (bulanan atau tahunan). | | |
| TP16 | US05-AC1 | Register menggunakan email baru yang valid, password minimal 6 karakter, nama, dan nomor HP. Verifikasi email sesuai alur Supabase, lalu login. | Akun dibuat setelah pendaftaran, pesan konfirmasi email ditampilkan sesuai alur, dan pemilik dapat login setelah verifikasi. | | |
| TP17 | US05-AC2 | Pada layar login, masukkan email akun yang ada dengan password salah. | Pesan "Email atau password salah" tampil dan pengguna tetap di layar login. | | |
| TP18 | US05-AC3 | Login sebagai pemilik, lalu logout. | Sesi berakhir, aplikasi kembali ke mode pencari, dan menu pemilik tidak tampil. | | |
| TP19 | US05-AC4 | Uji register satu per satu dengan email tidak valid, password kurang dari 6 karakter, nama kosong, dan nomor HP kosong. | Setiap input tidak valid ditolak dengan pesan validasi yang sesuai; akun tidak dibuat. | | |
| TP20 | US05-AC5 | Logout atau buka aplikasi tanpa login; buka daftar dan salah satu detail kos. | Pencari tanpa login tetap dapat melihat daftar dan detail kos. | | |
| TP21 | US06-AC1 | Login sebagai pemilik A, isi form tambah kos dengan data valid, lalu simpan. | Kos tersimpan dengan pemilik A sebagai owner dan muncul di daftar publik serta Kos Saya milik A. | | |
| TP22 | US06-AC2 | Coba tambah kos dengan nama kosong, area kosong, alamat kosong, dan harga nol/negatif (uji terpisah). | Setiap data tidak valid ditolak dengan pesan validasi dan tidak ada kos baru tersimpan. | | |
| TP23 | US06-AC3, NFR1 | Tanpa sesi login, coba mengirim INSERT kos langsung ke backend menggunakan anon key pada proyek uji. | Backend/RLS menolak INSERT; tidak ada baris kos baru dibuat. | | |
| TP24 | US06-AC4, NFR3 | Isi form kos valid, matikan internet, lalu tekan simpan. | Pesan gagal tampil, aplikasi tidak crash, dan semua isian form tetap ada untuk dicoba kembali. | | |
| TP25 | US07-AC1 | Login sebagai pemilik A, ubah data kos milik A (mis. harga), lalu simpan dan muat ulang daftar/detail. | Perubahan tersimpan dan nilai baru tampil di daftar serta detail. | | |
| TP26 | US07-AC2, NFR1 | Login sebagai pemilik B, coba mengubah kos milik A dari aplikasi. Verifikasi lagi dengan permintaan UPDATE langsung memakai sesi B. | Perubahan ditolak oleh backend/RLS dan data kos A tidak berubah. | | |
| TP27 | US07-AC3 | Pada form ubah kos, uji nama/area/alamat kosong dan harga nol/negatif. | Validasi tampil dan perubahan tidak tersimpan; data sebelumnya tetap utuh. | | |
| TP28 | US08-AC1 | Login sebagai pemilik A, hapus kos milik A dan konfirmasi. | Kos masuk daftar hapus sementara milik A dan hilang dari daftar publik. | | |
| TP29 | US08-AC2 | Mulai menghapus kos, lalu pilih "Batal" pada dialog konfirmasi. | Kos tidak terhapus dan tetap tampil di daftar aktif. | | |
| TP30 | US08-AC3, NFR1 | Login sebagai pemilik B, coba menghapus kos milik A melalui aplikasi dan permintaan langsung ke backend. | Backend/RLS menolak penghapusan; kos A tetap ada dan tidak berubah statusnya. | | |
| TP31 | US08-AC4 | Login sebagai pemilik A, pulihkan kos milik A dari daftar hapus sementara dalam masa pemulihan. | Kos kembali tampil di daftar publik dan daftar aktif Kos Saya. | | |
| TP32 | US09-AC1 (bonus) | Login sebagai pemilik, ubah jumlah kamar tersedia dan simpan; buka detail sebagai pencari. | Detail pencari menampilkan jumlah kamar terbaru yang disimpan pemilik. | | |
| TP33 | US09-AC2 (bonus) | Atur jumlah kamar tersedia menjadi 0, lalu buka daftar dan detail sebagai pencari. | Label "Penuh" tampil pada daftar dan detail. | | |
| TP34 | US09-AC3 (bonus) | Isi jumlah kamar dengan angka negatif pada form. | Input ditolak dengan pesan validasi dan perubahan tidak tersimpan. | | |
| TP35 | US10-AC1 | Buka halaman About. | Teks `2415051054 - I Kadek Agus Mertha Kusuma` tampil. | | |
| TP36 | US10-AC2 | Dari halaman About, tekan tombol kembali setelah daftar kos dimuat. | Kembali ke halaman sebelumnya dan data/state daftar kos tetap tersedia. | | |
| TP37 | NFR2 | Periksa source code, konfigurasi, dan riwayat commit untuk secret/key/password serta file `.env`; pastikan aplikasi hanya memakai anon/publishable key dan tidak menggunakan `service_role`. | Tidak ada key/password/`.env` yang tersimpan di source atau riwayat commit; `service_role` tidak digunakan aplikasi. Catat hasil tanpa menyalin secret. | | |
| TP38 | NFR3 | Saat internet mati atau backend uji tidak tersedia, buka beranda dan coba tindakan yang memerlukan backend. | Pesan error yang jelas tampil dan aplikasi tidak crash. | | |
| TP39 | NFR4 | Periksa layar utama, daftar Kos Saya, serta alur loading/error/kos kosong. | Setiap layar terkait menunjukkan status memuat, kosong, atau error secara jelas dengan pesan berbahasa Indonesia sederhana. | | |
| TP40 | NFR5 | Dengan maksimal 100 data kos dan koneksi normal, ukur waktu dari membuka beranda hingga daftar tampil. | Daftar kos tampil dalam waktu maksimal 3 detik. | | |
| TP41 | NFR6 | Periksa data akun dan kos yang tersimpan pada proyek uji setelah register dan membuat kos. | Data pribadi yang tersimpan terbatas pada email akun pemilik dan kontak kos yang diisi pemilik; tidak ada data pribadi tambahan di luar persyaratan. | | |

## Ringkasan Hasil

- Total skenario: 41 (termasuk bonus US09 dan NFR).
- Lulus: ___ · Gagal: ___ · Belum diuji: ___
- Skenario keamanan penting: TP23, TP26, dan TP30 harus lulus sebelum rilis.
