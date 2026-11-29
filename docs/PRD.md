# PRD KosFinder v1

## 1. Masalah dan Tujuan
**Masalah:** informasi kos tersebar (media sosial, WhatsApp, mulut ke mulut); pencari sulit membandingkan harga dan fasilitas; pemilik sulit memperbarui data.

**Tujuan terukur (versi 1):**
- Pencari menemukan kos sesuai area dan batas harga dalam maksimal 3 langkah dari beranda.
- Pemilik dapat menambah satu kos baru dalam kurang dari 2 menit.
- 0 kasus pemilik mengubah/menghapus kos milik pemilik lain (diuji dengan dua akun).

## 2. Pengguna
| Pengguna | Perlu login? | Kebutuhan |
| --- | --- | --- |
| Pencari kos (mahasiswa/masyarakat) | Tidak | Melihat, mencari, menyaring, membuka detail |
| Pemilik kos | Ya | Menambah, mengubah, menghapus kos miliknya |

## 3. Scope Versi 1
**Masuk:** daftar & detail kos (dengan data dummy/seed awal), tipe kos (putra/putri/campur), harga bulanan & tahunan, pencarian area, filter rentang harga (min–maks) dan fasilitas tetap, pengurutan (terbaru/termurah/termahal), kontak WhatsApp/telepon pemilik di detail, register/login/logout pemilik (email, password, nama, no. HP), CRUD kos milik sendiri dengan hapus sementara (*soft delete* + *restore*), jumlah kamar tersedia & label Penuh, halaman About (NIM - Nama).

**TIDAK masuk:** pembayaran online, chat dalam aplikasi, ulasan dan rating, rekomendasi AI, verifikasi identitas pemilik, upload foto, peta, notifikasi, aplikasi iOS/web.

## 4. NFR (Non-Functional Requirements)
| ID | Kategori | Persyaratan (dapat diuji) |
| --- | --- | --- |
| NFR1 | Keamanan | Hak akses ditegakkan di backend (RLS Supabase), bukan hanya menyembunyikan tombol. Pemilik B tidak bisa mengubah/menghapus kos pemilik A. |
| NFR2 | Keamanan | Tidak ada key/password/.env di kode atau riwayat commit; `service_role` key tidak dipakai di aplikasi. |
| NFR3 | Keandalan | Saat tanpa internet atau server error, aplikasi menampilkan pesan dan tidak crash. |
| NFR4 | Kemudahan pakai | Setiap layar punya status jelas: memuat, kosong, error. Pesan memakai bahasa Indonesia sederhana. |
| NFR5 | Performa | Daftar kos tampil dalam ≤ 3 detik pada koneksi normal untuk ≤ 100 data. |
| NFR6 | Privasi | Data pribadi yang disimpan hanya email akun pemilik dan kontak kos yang diisi pemilik sendiri. |

## 5. User Story dan Acceptance Criteria

### US01 — Melihat daftar kos
Sebagai pencari, saya ingin melihat daftar kos, agar saya tahu pilihan yang tersedia.
- **US01-AC1:** Given ada data kos, When saya membuka beranda tanpa login, Then daftar kos tampil terurut terbaru dengan nama, tipe (putra/putri/campur), area, dan harga per bulan/tahun (format Rp).
- **US01-AC2:** Given belum ada data kos, When saya membuka beranda, Then tampil pesan "Belum ada kos".
- **US01-AC3:** Given koneksi internet mati, When saya membuka beranda, Then tampil pesan gagal memuat beserta tombol "Coba lagi" dan aplikasi tidak crash.

### US02 — Melihat detail kos
Sebagai pencari, saya ingin membuka detail kos, agar saya bisa menilai dan menghubungi pemilik.
- **US02-AC1:** Given daftar kos tampil, When saya mengetuk satu kos, Then detail tampil: nama, tipe, alamat, area, harga bulanan/tahunan, fasilitas, deskripsi, jumlah kamar tersedia, dan nomor WhatsApp/telepon pemilik beserta tombol hubungi.
- **US02-AC2:** Given kos sudah dihapus pemiliknya, When saya membuka detailnya (atau memuat ulang), Then tampil pesan "Kos tidak ditemukan" dan saya bisa kembali ke daftar.

### US03 — Mencari berdasarkan area
Sebagai pencari, saya ingin mencari kos berdasarkan area, agar dekat dengan tujuan saya.
- **US03-AC1:** Given ada kos di area "Singaraja", When saya mencari "singaraja" atau "Singaraja", Then hasilnya sama dan hanya kos yang areanya cocok yang tampil.
- **US03-AC2:** Given tidak ada kos yang cocok, When saya mencari "zzz", Then tampil pesan "Tidak ada kos yang cocok".
- **US03-AC3:** Given saya sudah mencari, When saya mengosongkan kolom pencarian, Then semua kos tampil kembali.

### US04 — Menyaring dan mengurutkan kos
Sebagai pencari, saya ingin menyaring dan mengurutkan kos, agar sesuai anggaran dan kebutuhan.
- **US04-AC1:** Given ada kos Rp900.000 dan Rp2.500.000, When saya memfilter rentang harga (min–maks, mis. maks Rp2.000.000), Then kos Rp900.000 tampil dan Rp2.500.000 tidak (batas bersifat inklusif).
- **US04-AC2:** Given ada kos dengan dan tanpa fasilitas "WiFi", When saya memilih fasilitas WiFi dari daftar tetap, Then hanya kos ber-WiFi yang tampil.
- **US04-AC3:** Given filter tidak cocok dengan data apa pun, When filter diterapkan, Then tampil pesan "Tidak ada kos yang cocok" dan tombol "Reset filter".
- **US04-AC4:** Given kolom harga min/maks, When saya mengisi huruf atau angka negatif, Then input ditolak dengan pesan validasi dan filter tidak berubah.
- **US04-AC5:** Given daftar kos tampil, When saya memilih urutkan (terbaru / termurah / termahal), Then urutan daftar berubah sesuai pilihan.

### US05 — Akun pemilik
Sebagai pemilik, saya ingin mendaftar, masuk, dan keluar, agar bisa mengelola kos saya.
- **US05-AC1:** Given email belum terdaftar, When saya register dengan email valid, password ≥ 6 karakter, nama, dan nomor HP, Then akun dibuat (sesuai alur konfirmasi auth) dan saya bisa masuk sebagai pemilik.
- **US05-AC2:** Given akun ada, When saya login dengan password salah, Then tampil pesan "Email atau password salah" dan saya tetap di layar login.
- **US05-AC3:** Given saya sudah login, When saya logout, Then saya kembali ke mode pencari dan menu pemilik tidak tampil.
- **US05-AC4:** Given layar register, When password < 6 karakter, email tidak valid, atau nama/nomor HP kosong, Then ditolak dengan pesan validasi.
- **US05-AC5:** Given saya belum login, When saya membuka aplikasi, Then daftar dan detail kos tetap bisa dilihat.

### US06 — Menambah kos
Sebagai pemilik, saya ingin menambah kos, agar kos saya bisa ditemukan pencari.
- **US06-AC1:** Given saya login, When saya mengisi form dengan data valid dan menyimpan, Then kos tersimpan dengan pemilik = akun saya dan muncul di daftar.
- **US06-AC2:** Given form tambah kos, When nama/area/alamat kosong atau harga ≤ 0, Then tampil validasi dan data tidak tersimpan.
- **US06-AC3:** Given saya tidak login, When ada upaya menambah kos langsung ke backend, Then ditolak oleh backend (RLS).
- **US06-AC4:** Given koneksi gagal saat menyimpan, When saya menekan simpan, Then tampil pesan gagal dan isi form tidak hilang.

### US07 — Mengubah kos milik sendiri
Sebagai pemilik, saya ingin mengubah data kos saya, agar informasinya selalu terbaru.
- **US07-AC1:** Given saya login sebagai pemilik kos, When saya mengubah dan menyimpan, Then perubahan tampil di daftar dan detail.
- **US07-AC2:** Given kos milik pemilik A, When pemilik B mencoba mengubahnya (lewat aplikasi atau langsung ke backend), Then ditolak oleh backend dan data tidak berubah.
- **US07-AC3:** Given form ubah, When data tidak valid (aturan sama seperti US06-AC2), Then tampil validasi dan data tidak tersimpan.

### US08 — Menghapus sementara & memulihkan kos milik sendiri
Sebagai pemilik, saya ingin menghapus sementara kos saya, agar data tidak tampil ke pencari namun masih bisa dipulihkan jika salah hapus.
- **US08-AC1:** Given saya pemilik kos, When saya menghapus dan mengonfirmasi, Then kos masuk ke hapus sementara dan hilang dari daftar publik.
- **US08-AC2:** Given dialog konfirmasi hapus, When saya memilih "Batal", Then kos tidak terhapus.
- **US08-AC3:** Given kos milik pemilik A, When pemilik B mencoba menghapusnya, Then ditolak oleh backend dan kos tetap ada.
- **US08-AC4:** Given kos ada di daftar hapus sementara milik saya, When saya memilih "Pulihkan", Then kos kembali tampil di daftar publik dan Kos Saya.

### US09 — (Bonus) Ketersediaan kamar
Sebagai pemilik, saya ingin mengubah jumlah kamar tersedia, agar pencari tahu kos masih bisa dihuni.
- **US09-AC1:** Given saya pemilik, When saya mengubah jumlah kamar tersedia, Then detail di sisi pencari menampilkan angka terbaru.
- **US09-AC2:** Given jumlah kamar = 0, When pencari membuka daftar atau detail, Then tampil label "Penuh".
- **US09-AC3:** Given form jumlah kamar, When saya mengisi angka negatif, Then ditolak dengan pesan validasi.

### US10 — Halaman About
Sebagai dosen/penilai, saya ingin melihat identitas pembuat, agar tugas dapat diverifikasi.
- **US10-AC1:** Given aplikasi berjalan, When saya membuka halaman About, Then tampil teks `2415051054 - I Kadek Agus Mertha Kusuma`.
- **US10-AC2:** Given saya berada di halaman About, When saya menekan tombol kembali, Then saya kembali ke halaman sebelumnya tanpa menghilangkan data daftar kos.

## 7. Keputusan Final (Jawaban Pertanyaan Ambigu)
1. **Fasilitas & area:** Menggunakan daftar tetap fasilitas versi 1 (`WiFi`, `AC`, `Kamar mandi dalam`, `Parkir`) dan pencarian area berbasis teks.
2. **Acuan harga filter & urutkan:** Mengikuti periode yang dipilih pengguna pada filter/sort (**bulanan** memakai `harga`, **tahunan** memakai `harga_tahunan`; default bulanan).
3. **Batas waktu hapus sementara:** Data kos di hapus sementara (*soft delete*) disimpan selama **7 hari**; dalam 7 hari pemilik dapat memulihkan (*restore*), setelah 7 hari dianggap kedaluwarsa/dihapus permanen.
4. **Konfirmasi email:** Diaktifkan pada Supabase Auth saat registrasi pemilik (pemilik memverifikasi email sebelum login).
5. **Identitas About:** `2415051054 - I Kadek Agus Mertha Kusuma`.
