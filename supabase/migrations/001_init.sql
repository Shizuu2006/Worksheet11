-- 001_init.sql — Skema awal KosFinder
-- Dijalankan oleh SE sendiri di Supabase Dashboard > SQL Editor.

create table if not exists public.kos (
  id             uuid primary key default gen_random_uuid(),
  owner_id       uuid not null default auth.uid() references auth.users(id) on delete cascade,
  nama           text not null,
  tipe           text not null default 'campur' check (tipe in ('putra', 'putri', 'campur')),
  area           text not null,
  alamat         text not null,
  harga          integer not null check (harga > 0),
  harga_tahunan  integer check (harga_tahunan is null or harga_tahunan > 0),
  fasilitas      text[] not null default '{}',
  deskripsi      text,
  kontak         text,
  kamar_tersedia integer not null default 1 check (kamar_tersedia >= 0),
  deleted_at     timestamptz,
  created_at     timestamptz not null default now()
);

create index if not exists kos_area_idx on public.kos (lower(area));
create index if not exists kos_owner_idx on public.kos (owner_id);
create index if not exists kos_deleted_at_idx on public.kos (deleted_at);

-- Row Level Security: hak akses ditegakkan di backend
alter table public.kos enable row level security;

-- Publik hanya melihat kos aktif; pemilik juga bisa melihat kos hapus sementara (< 7 hari) miliknya
create policy "kos_select_semua" on public.kos
  for select to anon, authenticated
  using (
    deleted_at is null
    or (
      auth.uid() = owner_id
      and deleted_at > now() - interval '7 days'
    )
  );

-- Hanya pengguna login yang boleh menambah, dan harus atas nama dirinya
create policy "kos_insert_pemilik" on public.kos
  for insert to authenticated
  with check (auth.uid() = owner_id);

-- Hanya pemilik yang boleh mengubah kos miliknya (termasuk soft delete & restore)
create policy "kos_update_pemilik" on public.kos
  for update to authenticated
  using (auth.uid() = owner_id)
  with check (auth.uid() = owner_id);

-- Hanya pemilik yang boleh menghapus permanen kos miliknya
create policy "kos_delete_pemilik" on public.kos
  for delete to authenticated
  using (auth.uid() = owner_id);
