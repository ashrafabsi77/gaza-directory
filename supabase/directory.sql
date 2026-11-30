-- دليل قطاع غزة التجاري 2027 — صور المحلات (القلم الذهبي) وإعلانات الدليل
-- يُشغَّل مرة واحدة في Supabase SQL Editor (نفس مشروع أفراح غزة)
create table if not exists public.directory_photos (
  business_id text primary key,
  url         text not null,
  updated_at  timestamptz not null default now(),
  updated_by  uuid default auth.uid()
);
alter table public.directory_photos enable row level security;
drop policy if exists "directory photos: read" on public.directory_photos;
create policy "directory photos: read" on public.directory_photos for select using (true);
drop policy if exists "directory photos: admin" on public.directory_photos;
create policy "directory photos: admin" on public.directory_photos for all using (public.is_admin()) with check (public.is_admin());
grant select on public.directory_photos to anon, authenticated;

-- إعلانات الدليل: يضيفها المدير من «إدارة الإعلانات» في الدليل
create table if not exists public.directory_ads (
  id          uuid primary key default gen_random_uuid(),
  slot        text not null check (slot in ('top','side','cat','gov')),
  title       text not null,
  subtitle    text,
  image_url   text,
  color       text not null default '#7048e8',
  cat         text,
  gov         text,
  phone       text,
  link        text,
  starts_on   date not null default current_date,
  ends_on     date not null default (current_date + 7),
  active      boolean not null default true,
  created_at  timestamptz not null default now()
);
alter table public.directory_ads enable row level security;
drop policy if exists "directory ads: read running" on public.directory_ads;
create policy "directory ads: read running" on public.directory_ads for select
  using (active and current_date between starts_on and ends_on);
drop policy if exists "directory ads: admin" on public.directory_ads;
create policy "directory ads: admin" on public.directory_ads for all using (public.is_admin()) with check (public.is_admin());
grant select on public.directory_ads to anon, authenticated;
