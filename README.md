# KosFinder

KosFinder adalah aplikasi Android berbasis Flutter untuk membantu pencari menemukan kos dan membantu pemilik mengelola informasi kos. Data, autentikasi pemilik, dan pembatasan akses dikelola melalui Supabase dengan Row Level Security (RLS).

**Versi:** 0.1.0
**Pembuat:** `2415051054 - I Kadek Agus Mertha Kusuma`

## Fitur Versi 1

- Pencari dapat melihat daftar dan detail kos tanpa login.
- Daftar menampilkan tipe kos (putra, putri, campur), area, harga bulanan dan tahunan, serta ketersediaan kamar.
- Pencarian area tidak membedakan huruf besar dan kecil.
- Filter harga minimum/maksimum untuk periode bulanan atau tahunan, fasilitas, dan pengurutan terbaru/termurah/termahal.
- Pemilik dapat mendaftar dengan email, password, nama, dan nomor HP; login dan logout; serta mengelola kos miliknya.
- Pemilik dapat menambah dan mengubah kos, menghapus sementara, lalu memulihkan kos dalam 7 hari. RLS di backend membatasi akses berdasarkan pemilik.
- Kos dengan nol kamar tersedia ditandai "Penuh".
- Halaman About menampilkan identitas pembuat.

## Persiapan Supabase

1. Buat atau siapkan proyek Supabase.
2. Jalankan `supabase/migrations/001_init.sql` di SQL Editor untuk membuat tabel dan policy RLS. Jika skema awal versi lama sudah pernah dipasang, periksa instruksi di `supabase/migrations/002_add_kos_fields_and_soft_delete.sql` sebelum menjalankan migration pembaruan.
3. Opsional: jalankan `supabase/migrations/003_seed_dummy_kos.sql` pada proyek uji yang memiliki setidaknya satu akun. Seed berisi data contoh; jangan jalankan pada proyek produksi tanpa meninjau datanya.
4. Ambil Project URL dan **anon/publishable key** dari Supabase Dashboard. Jangan gunakan `service_role`, dan jangan menaruh key atau password di source code, README, atau repository.

## Cara Menjalankan

Prasyarat: Flutter SDK, Android SDK, perangkat Android dengan USB debugging atau emulator, serta proyek Supabase yang sudah dikonfigurasi.

Di PowerShell, jalankan perintah berikut setelah mengganti nilai contoh dengan konfigurasi proyek Anda:

```powershell
flutter pub get
flutter run --dart-define=SUPABASE_URL=https://project-ref.supabase.co --dart-define=SUPABASE_ANON_KEY=PASTE_ANON_KEY_HERE
```

Gunakan hanya anon/publishable key di aplikasi. Masukkan nilai konfigurasi secara lokal saat menjalankan atau membangun aplikasi; jangan commit nilai asli.

## Build APK

```powershell
flutter build apk --release --dart-define=SUPABASE_URL=https://project-ref.supabase.co --dart-define=SUPABASE_ANON_KEY=PASTE_ANON_KEY_HERE
```

APK hasil build berada di `build/app/outputs/flutter-apk/`. Direktori build diabaikan Git; **jangan masukkan APK ke repository**. Distribusikan APK melalui GitHub Releases jika diperlukan.

## Pemeriksaan

```powershell
flutter analyze
flutter test
```

## Batasan Versi 1

- Target aplikasi versi ini adalah Android; iOS dan web tidak termasuk target rilis.
- Tidak mencakup pembayaran online, chat dalam aplikasi, ulasan/rating, rekomendasi AI, verifikasi identitas pemilik, upload foto, peta, atau notifikasi.
- Ketersediaan backend memerlukan koneksi internet dan proyek Supabase yang aktif.
- Penghapusan kos adalah soft delete; kos dapat dipulihkan pemilik dalam 7 hari sesuai aturan proyek.

## Dokumen Proyek

- `docs/PRD.md` — kebutuhan, user story, dan acceptance criteria.
- `docs/ARCHITECTURE.md` — arsitektur, skema, dan konfigurasi.
- `docs/TASKS.md` — daftar task dan status.
- `docs/test-plan.md` — skenario pengujian.
- `supabase/migrations/` — skema database, policy RLS, dan data contoh.
