-- دليل قطاع غزة التجاري 2027 — الأقسام والمحلات يضيفها ويعدّلها المدير من الدليل نفسه
-- يُشغَّل مرة واحدة في Supabase SQL Editor (نفس مشروع أفراح غزة)
create table if not exists public.directory_categories (
  id          text primary key,
  name        text not null,
  color       text not null default '#495057',
  sort        int  not null default 100,
  hidden      boolean not null default false,
  updated_at  timestamptz not null default now()
);
alter table public.directory_categories enable row level security;
drop policy if exists "directory categories: read" on public.directory_categories;
create policy "directory categories: read" on public.directory_categories for select using (true);
drop policy if exists "directory categories: admin" on public.directory_categories;
create policy "directory categories: admin" on public.directory_categories for all using (public.is_admin()) with check (public.is_admin());
grant select on public.directory_categories to anon, authenticated;
grant insert, update, delete on public.directory_categories to authenticated;

create table if not exists public.directory_businesses (
  id          text primary key,
  name        text not null,
  cat         text not null,
  gov         text not null,
  area        text,
  street      text,
  phone       text,
  hours       text,
  lat         double precision,
  lng         double precision,
  facebook    text,
  instagram   text,
  tiktok      text,
  telegram    text,
  sample      boolean not null default false,
  hidden      boolean not null default false,
  updated_at  timestamptz not null default now()
);
alter table public.directory_businesses enable row level security;
drop policy if exists "directory businesses: read" on public.directory_businesses;
create policy "directory businesses: read" on public.directory_businesses for select using (true);
drop policy if exists "directory businesses: admin" on public.directory_businesses;
create policy "directory businesses: admin" on public.directory_businesses for all using (public.is_admin()) with check (public.is_admin());
grant select on public.directory_businesses to anon, authenticated;
grant insert, update, delete on public.directory_businesses to authenticated;
