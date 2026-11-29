# AGENTS.md — Aturan Kerja Agen AI untuk KosFinder

## Konteks Proyek
KosFinder: aplikasi Android (Flutter) untuk mencari dan mengelola kos. Backend: Supabase (database, auth, RLS).
Dokumen acuan — baca hanya yang relevan dengan task:
- `docs/PRD.md` — masalah, scope, user story, acceptance criteria (AC)
- `docs/ARCHITECTURE.md` — komponen, database, konfigurasi, rilis
- `docs/TASKS.md` — daftar task dan status

## Cara Kerja
1. **Satu task per permintaan.** Kerjakan hanya task yang disebut SE.
2. **Jangan mengubah file di luar task** (lihat kolom "File" di TASKS.md).
3. Untuk perubahan besar, **tulis rencana dulu** dan tunggu persetujuan SE.
4. Pilih **solusi paling sederhana** yang memenuhi AC.
5. **Jangan menambah package** tanpa persetujuan SE.
6. **Jangan menambah fitur** yang tidak ada di PRD.
7. Jika PRD ambigu, **tanyakan ke SE**; jangan menebak dan jangan memperbaiki diam-diam di kode.
8. Jangan mengubah sistem (PATH, instalasi SDK, dll.) tanpa persetujuan SE.
9. Jawaban ringkas: tampilkan hanya yang berubah.

## Teknologi
- Flutter (Dart), state management: **Provider** (satu-satunya).
- Backend: **Supabase** lewat paket `supabase_flutter`.
- Pola: Screen → Provider → Repository → Supabase.

## Keamanan (wajib)
- **Tidak ada key atau password** di kode, chat, atau repository. Jangan membuat/menampilkan file `.env`.
- `SUPABASE_URL` dan `SUPABASE_ANON_KEY` dibaca dari `--dart-define`.
- Key `service_role` **tidak pernah** dipakai di aplikasi.
- Hak akses ditegakkan dengan **Row Level Security (RLS)** di Supabase, bukan hanya dengan menyembunyikan tombol di UI.
- Setiap tabel baru wajib punya policy RLS.
- Skema database diubah lewat migration baru (`supabase/migrations/00X_*.sql`), bukan membuat ulang skema.

## Git
- Satu task (atau satu dokumen) = satu commit, hanya **setelah SE setuju**.
- Pesan commit menyebut ID, contoh: `T07: filter harga (US04-AC1)` atau `docs: tambah PRD`.
- Jangan commit `.env`, key, atau file APK.
- Test dinamai dengan ID AC bila memungkinkan (mis. `US04-AC1`).

## Definition of Done (per task)
- [ ] `flutter analyze` bersih (tanpa error/warning).
- [ ] `flutter test` lulus, termasuk unit test untuk logika baru.
- [ ] Aplikasi dijalankan di device/emulator dan AC terkait dicoba.
- [ ] Status task di `docs/TASKS.md` diperbarui.
- [ ] Laporan singkat: apa yang dibuat, hasil analyze dan test, **apa yang belum diuji**.

## Identitas
Halaman About menampilkan: `<NIM> - <NAMA>` (isi sesuai data SE).
