# TASKS KosFinder

Status: `Todo` · `Doing` · `Done`. Satu task = satu commit (pesan memuat ID). Setiap slice menghasilkan aplikasi yang bisa dijalankan.
Semua task juga tunduk pada `AGENTS.md`. Path `lib/` disingkat.

## Slice 1 — Daftar dan detail kos (wajib)
| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T01 | Model `Kos` (`tipe`, `harga`, `hargaTahunan`, `deletedAt`) + format harga Rupiah | US01-AC1 | `lib/models/kos.dart`, `lib/utils/format.dart`, `test/kos_test.dart` | Unit test: `fromMap`, harga `int`, format `Rp900.000` | Done |
| T02 | Koneksi Supabase via `--dart-define` + README "Cara menjalankan" (nilai palsu) | NFR2 | `lib/main.dart`, `README.md`, `pubspec.yaml` | Jalankan dengan key asli (di terminal SE); tanpa key muncul pesan jelas | Done |
| T03 | `KosRepository.fetchAll` (hanya aktif `deleted_at is null`, urut terbaru) + `KosProvider` (memuat/kosong/error) | US01-AC1, US01-AC2, US01-AC3 | `lib/repositories/kos_repository.dart`, `lib/providers/kos_provider.dart`, `test/kos_provider_test.dart` | Unit test 3 state dengan repository palsu | Done |
| T04 | Layar Beranda: daftar kos + pesan kosong + error dengan "Coba lagi" | US01-AC1, US01-AC2, US01-AC3 | `lib/screens/home_screen.dart`, `lib/main.dart` | Jalankan di device/emulator; matikan internet → pesan, tidak crash | Done |
| T05 | Layar Detail Kos (info lengkap + nomor & tombol salin kontak pemilik) + "Kos tidak ditemukan" | US02-AC1, US02-AC2 | `lib/screens/detail_screen.dart`, `lib/repositories/kos_repository.dart` | Ketuk kos → detail tampil + salin kontak; buka id tidak ada → pesan | Done |
| T06 | Halaman About (`2415051054 - I Kadek Agus Mertha Kusuma`) + tombol kembali | US10-AC1, US10-AC2 | `lib/screens/about_screen.dart`, `lib/main.dart` | Buka About → teks sesuai; kembali → daftar kos tetap ada | Done |

## Slice 2 — Pencarian dan filter (wajib)
| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T07 | Pencarian area (`ilike`, tidak peduli huruf besar-kecil) di repository + provider | US03-AC1, US03-AC3 | `lib/repositories/kos_repository.dart`, `lib/providers/kos_provider.dart`, `test/search_test.dart` | Unit test; cari "singaraja" dan "Singaraja" hasil sama; kosongkan → semua tampil | Done |
| T08 | Filter rentang harga (min–maks, bulanan/tahunan), fasilitas tetap, dan urutkan (terbaru/termurah/termahal) + validasi input | US04-AC1, US04-AC2, US04-AC4, US04-AC5 | `lib/repositories/kos_repository.dart`, `lib/providers/kos_provider.dart`, `test/filter_test.dart` | Unit test; batas inklusif; input negatif/huruf ditolak; sort berfungsi | Done |
| T09 | UI kolom cari + panel filter (min–maks, periode bulanan/tahunan, fasilitas) + urutkan + pesan kosong + "Reset filter" | US03-AC2, US04-AC3, US04-AC5 | `lib/screens/home_screen.dart`, `lib/widgets/filter_sheet.dart` | Cari "zzz" → pesan; reset → daftar penuh; sort mengubah urutan | Done |

## Slice 3 — Login pemilik (wajib)
| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T10 | `AuthRepository` (register dengan nama & no. HP + konfirmasi email, login, logout, sesi) | US05-AC1, US05-AC2 | `lib/repositories/auth_repository.dart`, `test/auth_repository_test.dart` | Unit test dengan klien palsu | Done |
| T11 | `AuthProvider` + validasi email/password/nama/no. HP | US05-AC4 | `lib/providers/auth_provider.dart`, `test/auth_provider_test.dart` | Unit test validasi (password < 6, email salah, nama/no. HP kosong) | Done |
| T12 | Layar Login/Register + pesan konfirmasi email + tombol logout + akses menu pemilik | US05-AC1, US05-AC2, US05-AC3, US05-AC5 | `lib/screens/login_screen.dart`, `lib/screens/home_screen.dart`, `lib/main.dart` | Register, login, logout; tanpa login daftar tetap tampil | Done |

## Slice 4 — Tambah, ubah, hapus sementara kos milik sendiri (wajib)
| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T13 | Repository: `create`, `update`, `softDelete`, `restore`, `fetchMine` + validasi data kos | US06-AC2, US07-AC3, US08-AC1, US08-AC4 | `lib/repositories/kos_repository.dart`, `test/kos_validation_test.dart` | Unit test validasi (nama kosong, harga ≤ 0) | Done |
| T14 | Layar "Kos Saya" (tab aktif & hapus sementara 7 hari) | US06-AC1, US08-AC4 | `lib/screens/my_kos_screen.dart`, `lib/providers/kos_provider.dart` | Login → hanya kos sendiri tampil | Done |
| T15 | Form tambah kos (nama, tipe, area, alamat, harga bulanan/tahunan, fasilitas, kontak) + pesan gagal tanpa menghapus isian | US06-AC1, US06-AC2, US06-AC4 | `lib/screens/kos_form_screen.dart` | Tambah kos valid; kosongkan nama → validasi; matikan internet → isian tetap | Done |
| T16 | Form ubah kos | US07-AC1 | `lib/screens/kos_form_screen.dart` | Ubah harga → tampil di daftar dan detail | Done |
| T17 | Hapus sementara (*soft delete*) dengan dialog konfirmasi + pulihkan (*restore*) dalam 7 hari | US08-AC1, US08-AC2, US08-AC4 | `lib/screens/my_kos_screen.dart` | Hapus → masuk hapus sementara; Batal → tetap; Pulihkan → tampil lagi | Done |
| T18 | **Uji RLS dengan dua akun** (manual) + catat hasil di test plan | US06-AC3, US07-AC2, US08-AC3, NFR1 | `docs/test-plan.md` | Login pemilik B: ubah/hapus kos A ditolak; data tidak berubah | Todo |

## Slice 5 — Ketersediaan kamar (bonus)
| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T19 | Field jumlah kamar tersedia di form + validasi ≥ 0 | US09-AC1, US09-AC3 | `lib/screens/kos_form_screen.dart`, `lib/models/kos.dart`, `test/kos_test.dart` | Ubah jumlah → detail pencari ikut berubah; negatif ditolak | Done |
| T20 | Label "Penuh" bila kamar = 0 di daftar dan detail | US09-AC2 | `lib/screens/home_screen.dart`, `lib/screens/detail_screen.dart` | Set 0 → label "Penuh" | Done |

## Penutup
| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T21 | Uji terima: isi `docs/test-plan.md` dari uji nyata + audit kode | semua AC | `docs/test-plan.md` | Semua skenario penting lulus | Doing |
| T22 | Rilis v0.1.0: analyze, test, build APK, lengkapi README, tag | NFR2 | `README.md`, tag git | Unduh APK dari GitHub Release, pasang, jalankan alur utama | Todo |
