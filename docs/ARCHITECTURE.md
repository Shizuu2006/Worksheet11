# ARCHITECTURE KosFinder v1

Prinsip: solusi paling sederhana yang memenuhi `docs/PRD.md`. Tanpa server tambahan; seluruh backend ada di Supabase.

## 1. Komponen (Screen → Provider → Repository → Supabase)
| Komponen | Tugas | Story |
| --- | --- | --- |
| `main.dart` | Inisialisasi Supabase (dari `--dart-define`), daftarkan Provider, routing | US01–US10 |
| `models/kos.dart` | Model `Kos` (`fromMap`/`toMap`, `harga` & `hargaTahunan` bertipe `int`) | US01, US02, US04, US06–US09 |
| `repositories/kos_repository.dart` | Query tabel `kos`: list, detail, cari/filter/sort, tambah, ubah, hapus sementara, pulihkan | US01–US04, US06–US09 |
| `repositories/auth_repository.dart` | Register (nama, no. HP, email, password), login, logout, sesi | US05 |
| `providers/kos_provider.dart` | State daftar kos (memuat / kosong / error), cari, filter, sort, kelola kos saya | US01, US03, US04, US06–US08 |
| `providers/auth_provider.dart` | State login pemilik & validasi input auth | US05 |
| `screens/*` | Tampilan UI per layar (lihat bagian 2) | US01–US10 |
| `utils/format.dart` | Format harga Rupiah (`Rp900.000`) | US01, US02, US04 |

## 2. Layar dan Alur Navigasi
| Layar | Akses | Story |
| --- | --- | --- |
| Beranda (daftar + cari + filter + sort) | Semua | US01, US03, US04 |
| Detail Kos (info + tombol salin/kontak pemilik) | Semua | US02, US09 |
| Login / Register | Semua | US05 |
| Kos Saya (daftar aktif & hapus sementara 7 hari) | Pemilik login | US06–US08 |
| Form Kos (tambah / ubah) | Pemilik login | US06, US07, US09 |
| About (`2415051054 - I Kadek Agus Mertha Kusuma`) | Semua | US10 |

```
Beranda ─► Detail
   ├─► Login/Register ─► Kos Saya ─► Form Kos (tambah/ubah)
   └─► About
```

## 3. Rencana Database (Supabase / PostgreSQL)

### Tabel `kos`
| Kolom | Tipe | Keterangan |
| --- | --- | --- |
| `id` | uuid, PK | `gen_random_uuid()` |
| `owner_id` | uuid, not null | FK → `auth.users(id)`, default `auth.uid()` |
| `nama` | text, not null | |
| `tipe` | text, not null | `'putra' \| 'putri' \| 'campur'` |
| `area` | text, not null | dipakai pencarian (`ilike`) |
| `alamat` | text, not null | |
| `harga` | integer, not null | rupiah per bulan, `check (harga > 0)` |
| `harga_tahunan` | integer | opsional, rupiah per tahun, `check (harga_tahunan > 0)` |
| `fasilitas` | text[] | pilihan tetap: `{WiFi,AC,"Kamar mandi dalam",Parkir}` |
| `deskripsi` | text | |
| `kontak` | text | nomor WhatsApp/telepon pemilik |
| `kamar_tersedia` | integer, default 1 | `check (>= 0)`; bonus US09 |
| `deleted_at` | timestamptz | null = aktif; terisi = hapus sementara (batas pulih 7 hari) |
| `created_at` | timestamptz | default `now()` |

Relasi: satu pemilik (`auth.users`) memiliki banyak `kos`. Autentikasi memakai Supabase Auth (email + password, konfirmasi email aktif; `nama` dan `no_hp` disimpan di `user_metadata`); tidak ada tabel pengguna tambahan.

### Aturan Akses (RLS aktif)
| Aksi | Siapa | Policy |
| --- | --- | --- |
| SELECT | Publik & pemilik | Publik melihat kos aktif (`deleted_at is null`); pemilik dapat melihat kos miliknya yang di hapus sementara `< 7 hari` |
| INSERT | Pengguna login | `with check (auth.uid() = owner_id)` |
| UPDATE | Pemilik kos | `using/with check (auth.uid() = owner_id)` (termasuk *soft delete* & *restore*) |
| DELETE | Pemilik kos | `using (auth.uid() = owner_id)` |

SQL lengkap: `supabase/migrations/001_init.sql` (dijalankan SE sendiri di SQL Editor Supabase).

## 4. Konfigurasi
`SUPABASE_URL` dan `SUPABASE_ANON_KEY` dibaca lewat `String.fromEnvironment` dari `--dart-define`; tidak ditulis di kode.
```
flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```
Hanya anon/publishable key yang boleh dipakai di aplikasi (`service_role` tidak pernah dipakai).

## 5. Rilis
1. `flutter analyze` dan `flutter test` lulus.
2. `flutter build apk --release --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...` (jika signing gagal, pakai debug dan jelaskan).
3. Tag `v0.1.0`, push tag ke GitHub.
4. SE membuat GitHub Release dan mengunggah APK dari `build/app/outputs/flutter-apk/` (APK tidak masuk repository).

## 6. Package
| Package | Alasan | Story |
| --- | --- | --- |
| `supabase_flutter` | Klien resmi Supabase untuk database PostgreSQL & Auth | US01–US09 |
| `provider` | Satu-satunya state management | US01, US03–US05, US06–US08 |

Tidak ada package tambahan lain (format Rupiah ditulis manual tanpa `intl`; kontak pemilik ditampilkan dan disalin ke clipboard lewat API bawaan Flutter).
