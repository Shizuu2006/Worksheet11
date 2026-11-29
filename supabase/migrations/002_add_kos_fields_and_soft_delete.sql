-- 002_add_kos_fields_and_soft_delete.sql
-- Jalankan di Supabase Dashboard > SQL Editor jika 001_init.sql versi lama sudah pernah dijalankan.

alter table public.kos
  add column if not exists tipe text not null default 'campur' check (tipe in ('putra', 'putri', 'campur')),
  add column if not exists harga_tahunan integer check (harga_tahunan is null or harga_tahunan > 0),
  add column if not exists deleted_at timestamptz;

create index if not exists kos_deleted_at_idx on public.kos (deleted_at);

drop policy if exists "kos_select_semua" on public.kos;
create policy "kos_select_semua" on public.kos
  for select to anon, authenticated
  using (
    deleted_at is null
    or (
      auth.uid() = owner_id
      and deleted_at > now() - interval '7 days'
    )
  );

grant select on public.kos to anon, authenticated;
grant insert, update, delete on public.kos to authenticated;

