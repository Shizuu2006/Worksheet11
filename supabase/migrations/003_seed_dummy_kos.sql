-- 003_seed_dummy_kos.sql — Data dummy awal untuk KosFinder
-- Jalankan di Supabase Dashboard > SQL Editor (pastikan sudah ada minimal 1 user di Authentication > Users).

do $$
declare
  v_owner uuid;
begin
  select id into v_owner from auth.users limit 1;
  if v_owner is null then
    raise exception 'Buat minimal 1 user di Supabase Authentication > Users terlebih dahulu.';
  end if;

  insert into public.kos (
    owner_id, nama, tipe, area, alamat, harga, harga_tahunan, fasilitas, deskripsi, kontak, kamar_tersedia
  ) values
    (
      v_owner,
      'Kos Melati Singaraja',
      'putri',
      'Singaraja',
      'Jl. Dewi Sartika No. 12, Singaraja',
      900000,
      9500000,
      array['WiFi', 'Kamar mandi dalam', 'Parkir'],
      'Dekat kampus Undiksha, lingkungan tenang dan bersih.',
      '081234567890',
      3
    ),
    (
      v_owner,
      'Kos Putra Banyuasri',
      'putra',
      'Banyuasri',
      'Jl. Ahmad Yani No. 45, Banyuasri',
      750000,
      8000000,
      array['WiFi', 'Parkir'],
      'Akses 24 jam, parkir motor luas.',
      '081298765432',
      2
    ),
    (
      v_owner,
      'Kos Harmoni Kampus',
      'campur',
      'Singaraja',
      'Jl. Udayana No. 8, Singaraja',
      1500000,
      16500000,
      array['WiFi', 'AC', 'Kamar mandi dalam', 'Parkir'],
      'Kamar full AC, dekat minimarket dan warung makan.',
      '085612345678',
      0
    ),
    (
      v_owner,
      'Kos Sejahtera Denpasar',
      'campur',
      'Denpasar',
      'Jl. Sudirman No. 21, Denpasar',
      1800000,
      19500000,
      array['WiFi', 'AC', 'Kamar mandi dalam'],
      'Lokasi strategis di pusat kota.',
      '087811223344',
      4
    );
end $$;

