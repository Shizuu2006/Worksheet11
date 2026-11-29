# KosFinder

Aplikasi Android (Flutter) untuk mencari dan mengelola informasi kos. Backend: Supabase (database, autentikasi, Row Level Security).

> Worksheet 11b — Pemrograman Mobile. Dibuat dengan alur Vibe Coding Terstruktur di Antigravity.
> Pembuat: `2415051054 - I Kadek Agus Mertha Kusuma`

## Deskripsi
Pencari kos (tanpa login) bisa melihat daftar kos, mencari berdasarkan area, menyaring harga dan fasilitas, serta membuka detail. Pemilik kos (login) dapat menambah, mengubah, dan menghapus kos **miliknya sendiri**; hak akses ditegakkan di backend lewat RLS.

## Fitur Versi 1
- Daftar dan detail kos
- Pencarian area (tidak peka huruf besar-kecil)
- Filter harga maksimal dan fasilitas
- Register, login, logout pemilik
- Tambah, ubah, hapus kos milik sendiri
- Halaman About (NIM - Nama)
- (Bonus) Jumlah kamar tersedia dan label "Penuh"

## Cara Menjalankan
Prasyarat: Flutter SDK, HP Android (USB debugging) atau emulator, proyek Supabase dengan `supabase/migrations/001_init.sql` sudah dijalankan.

```bash
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=https://xxxxxxxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=isi_anon_key_anda
```

Nilai di atas **contoh palsu**. Isi nilai asli sendiri di terminal Anda. Jangan menulis key di kode, chat, atau repository.

### Build APK
```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=... \
  --dart-define=SUPABASE_ANON_KEY=...
```
APK ada di `build/app/outputs/flutter-apk/`. APK **tidak** dimasukkan ke repository; unggah lewat GitHub Releases.

### Menjalankan Test
```bash
flutter analyze
flutter test
```

## Struktur Dokumen
| Berkas | Isi |
| --- | --- |
| `docs/input/ide.md` | Ide dan bahan awal |
| `docs/PRD.md` | Masalah, scope, user story, AC, NFR |
| `AGENTS.md` | Aturan kerja agen dan Definition of Done |
| `docs/ARCHITECTURE.md` | Komponen, database, konfigurasi, rilis, keputusan |
| `docs/TASKS.md` | Daftar task dan status |
| `docs/test-plan.md` | Skenario uji dari AC |
| `supabase/migrations/` | Skema database dan policy RLS |

## Batasan Versi 1
Tidak mencakup: pembayaran online, chat, ulasan dan rating, rekomendasi AI, verifikasi identitas pemilik, upload foto, peta. Hanya Android.

## Catatan Supabase
Proyek gratis dijeda otomatis setelah satu minggu tidak aktif (data tidak hilang). Buka dashboard atau jalankan aplikasi sekali sebelum demo.

## Rilis
Unduh APK terbaru di halaman **Releases** repository ini (tag `v0.1.0`).
