-- ============================================================================
-- KUMENDAKI — Supabase PostgreSQL Schema & Row Level Security (RLS)
-- Jalankan skrip ini di SQL Editor pada dashboard proyek Supabase Anda.
-- ============================================================================

-- 1. Tabel Profil Pengguna (terhubung ke auth.users)
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null,
  email text not null,
  role text not null default 'pendaki' check (role in ('pendaki', 'admin', 'guest')),
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy "Pengguna dapat melihat profil sendiri"
  on public.profiles for select
  using (auth.uid() = id);

create policy "Pengguna dapat memperbarui nama profil sendiri"
  on public.profiles for update
  using (auth.uid() = id)
  with check (
    auth.uid() = id
    and role = (select p.role from public.profiles p where p.id = auth.uid())
  );

-- Trigger otomatis membuat baris profiles saat user mendaftar via Supabase Auth
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, display_name, email, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'display_name', split_part(new.email, '@', 1)),
    coalesce(new.email, ''),
    'pendaki'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- 2. Tabel Gunung & Status Vulkanik/Cuaca
create table if not exists public.mountains (
  id text primary key,
  name text not null,
  region text not null,
  elevation_mdpl integer not null,
  volcanic_status text not null check (volcanic_status in ('aman', 'waspada', 'siagaBlacklist')),
  weather_condition text not null check (weather_condition in ('cerah', 'berawan', 'hujanRingan', 'hujanLebat', 'hujanPetir')),
  status_reason text not null,
  safe_radius_km double precision not null default 0,
  reference_source text not null,
  sticker_id text not null,
  sticker_emoji text not null,
  updated_at timestamptz not null default now()
);

alter table public.mountains enable row level security;

create policy "Semua pengguna dapat membaca data gunung"
  on public.mountains for select
  using (true);

create policy "Hanya Admin yang dapat mengubah status gunung"
  on public.mountains for update
  using (
    exists (
      select 1 from public.profiles
      where id = auth.uid() and role = 'admin'
    )
  )
  with check (
    exists (
      select 1 from public.profiles
      where id = auth.uid() and role = 'admin'
    )
  );

-- 3. Tabel Checkpoint / Pos Pendakian
create table if not exists public.checkpoints (
  id text primary key,
  mountain_id text not null references public.mountains (id) on delete cascade,
  sequence_order integer not null,
  name text not null,
  latitude double precision not null,
  longitude double precision not null,
  elevation_mdpl integer not null,
  radius_meters double precision not null default 50
);

alter table public.checkpoints enable row level security;

create policy "Semua pengguna dapat membaca checkpoint"
  on public.checkpoints for select
  using (true);

-- 4. Tabel Aktivitas Pendakian
create table if not exists public.hike_activities (
  id text primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  mountain_id text not null references public.mountains (id),
  started_at timestamptz not null,
  ended_at timestamptz,
  validation_status text not null,
  validation_message text,
  points_earned integer not null default 0,
  checked_in_ids text
);

alter table public.hike_activities enable row level security;

create policy "Pendaki mengelola aktivitas miliknya"
  on public.hike_activities for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- 5. Tabel Titik GPS (Idempotent Sync dengan Primary Key id)
create table if not exists public.gps_points (
  id text primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  activity_id text not null,
  latitude double precision not null,
  longitude double precision not null,
  elevation_mdpl double precision not null,
  recorded_at timestamptz not null,
  is_mocked boolean not null default false
);

alter table public.gps_points enable row level security;

create policy "Pendaki mengelola titik GPS miliknya"
  on public.gps_points for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- 6. Tabel Stiker Paspor Digital
create table if not exists public.user_passport_stickers (
  id text primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  mountain_id text not null references public.mountains (id),
  mountain_name text not null,
  sticker_emoji text not null,
  pos_x double precision not null,
  pos_y double precision not null,
  rotation_deg double precision not null,
  unlocked_at timestamptz not null default now()
);

alter table public.user_passport_stickers enable row level security;

create policy "Pendaki mengelola stiker paspor miliknya"
  on public.user_passport_stickers for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- 7. Tabel Jejak Audit Keselamatan (Append-Only, Tanpa DELETE/UPDATE)
create table if not exists public.safety_audit_logs (
  id text primary key,
  mountain_id text not null references public.mountains (id),
  mountain_name text not null,
  admin_id uuid not null references auth.users (id),
  admin_name text not null,
  previous_status text not null,
  new_status text not null,
  reference_source text not null,
  changed_at timestamptz not null default now()
);

alter table public.safety_audit_logs enable row level security;

create policy "Semua pengguna terautentikasi dapat membaca log audit"
  on public.safety_audit_logs for select
  using (auth.role() = 'authenticated');

create policy "Hanya Admin yang dapat menulis log audit"
  on public.safety_audit_logs for insert
  with check (
    admin_id = auth.uid()
    and exists (
      select 1 from public.profiles
      where id = auth.uid() and role = 'admin'
    )
  );

-- 8. Seed awal 6 gunung Jawa Tengah & DIY
insert into public.mountains (
  id, name, region, elevation_mdpl, volcanic_status, weather_condition,
  status_reason, safe_radius_km, reference_source, sticker_id, sticker_emoji
) values
  ('mtn_prau', 'Gunung Prau', 'Wonosobo / Banjarnegara (Jawa Tengah)', 2565, 'aman', 'cerah', 'Aktivitas vulkanik normal (Level I). Jalur Patak Banteng dibuka.', 0, 'MAGMA Indonesia & BMKG Kejajar', 'stk_prau', '🌅'),
  ('mtn_sindoro', 'Gunung Sindoro', 'Temanggung / Wonosobo (Jawa Tengah)', 3153, 'aman', 'berawan', 'Aktivitas normal (Level I). Jalur Kledung aman didaki.', 0, 'MAGMA Indonesia & BMKG Kledung', 'stk_sindoro', '🏔️'),
  ('mtn_sumbing', 'Gunung Sumbing', 'Magelang / Temanggung / Wonosobo (Jawa Tengah)', 3371, 'waspada', 'berawan', 'Waspada kabut tebal di punggungan Garung. Wajib bawa jaket windproof.', 1.5, 'MAGMA Indonesia & BMKG Kaliangkrik', 'stk_sumbing', '🧭'),
  ('mtn_merbabu', 'Gunung Merbabu', 'Boyolali / Magelang / Semarang (Jawa Tengah)', 3145, 'aman', 'cerah', 'Aktivitas vulkanik normal (Level I). Jalur Selo dibuka dengan kuota.', 0, 'MAGMA Indonesia & BMKG Selo', 'stk_merbabu', '🏕️'),
  ('mtn_slamet', 'Gunung Slamet', 'Banyumas / Purbalingga / Tegal (Jawa Tengah)', 3428, 'waspada', 'hujanLebat', 'Status Waspada (Level II) & hujan lebat di pos atas. Dilarang mendekati kawah radius 2 km.', 2.0, 'PVMBG Pos Gambuhan & BMKG Karangreja', 'stk_slamet', '🌋'),
  ('mtn_merapi', 'Gunung Merapi', 'Sleman (DIY) / Magelang / Boyolali / Klaten (Jawa Tengah)', 2930, 'siagaBlacklist', 'berawan', 'Status SIAGA (Level III). Pendakian DITUTUP TOTAL untuk keselamatan.', 7.0, 'BPPTKG PVMBG Yogyakarta', 'stk_merapi', '🚫')
on conflict (id) do nothing;
