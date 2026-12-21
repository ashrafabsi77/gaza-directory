-- 027: متابعو عروض المحلات (برضاهم) + عدّاد الزيارات القادمة من رابط كل محل
create table if not exists public.directory_followers (
  id bigint generated always as identity primary key,
  business_id text not null,
  phone text not null check (phone ~ '^05[0-9]{8}$'),
  consent boolean not null default true check (consent),
  created_at timestamptz not null default now(),
  unique (business_id, phone)
);
create table if not exists public.directory_visits (
  id bigint generated always as identity primary key,
  business_id text not null,
  source text not null default 'link',
  created_at timestamptz not null default now()
);
create index if not exists directory_visits_biz on public.directory_visits (business_id, created_at);

alter table public.directory_followers enable row level security;
alter table public.directory_visits enable row level security;

drop policy if exists followers_insert on public.directory_followers;
create policy followers_insert on public.directory_followers for insert to anon, authenticated
  with check (consent and phone ~ '^05[0-9]{8}$');
drop policy if exists followers_read on public.directory_followers;
create policy followers_read on public.directory_followers for select to authenticated
  using (public.can_site('gaza-directory', true));
drop policy if exists followers_del on public.directory_followers;
create policy followers_del on public.directory_followers for delete to authenticated
  using (public.can_site('gaza-directory', true));

drop policy if exists visits_insert on public.directory_visits;
create policy visits_insert on public.directory_visits for insert to anon, authenticated
  with check (source in ('link','ref','share'));
drop policy if exists visits_read on public.directory_visits;
create policy visits_read on public.directory_visits for select to authenticated
  using (public.can_site('gaza-directory', true));

grant insert on public.directory_followers, public.directory_visits to anon, authenticated;
grant select, delete on public.directory_followers to authenticated;
grant select on public.directory_visits to authenticated;

-- ملخص لكل محل: عدد المتابعين والزيارات (للمدراء فقط عبر RLS)
create or replace view public.directory_shop_reach with (security_invoker = on) as
select b.id, b.name,
  (select count(*) from public.directory_followers f where f.business_id = b.id) as followers,
  (select count(*) from public.directory_visits v where v.business_id = b.id) as visits
from public.directory_businesses b;
grant select on public.directory_shop_reach to authenticated;
