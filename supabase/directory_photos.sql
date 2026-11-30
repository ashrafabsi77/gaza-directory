-- دليل قطاع غزة التجاري 2027 — صور المحلات التي يغيّرها المدير بالقلم الذهبي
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
