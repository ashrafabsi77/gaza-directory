-- 035: زر «عرض جديد» وشاشة «المتابعون». آمن للتشغيل أكثر من مرة، ولا يغيّر أي محل أو متابع موجود.
begin;
create table if not exists public.directory_offers (
  id uuid primary key default gen_random_uuid(),
  business_id text not null,
  body text not null check (char_length(btrim(body)) between 3 and 400),
  image_url text check (image_url is null or image_url ~* '^https://'),
  starts_on date not null default (now() at time zone 'Asia/Gaza')::date,
  ends_on date not null,
  stopped boolean not null default false,
  created_at timestamptz not null default now(),
  check (ends_on >= starts_on)
);
create index if not exists directory_offers_biz on public.directory_offers (business_id, ends_on);
alter table public.directory_offers enable row level security;

-- أي متابع فُتحت له رسالة أي عرض، حتى لا يصله العرض مرتين
create table if not exists public.directory_offer_sends (
  offer_id uuid not null references public.directory_offers (id) on delete cascade,
  follower_id bigint not null references public.directory_followers (id) on delete cascade,
  sent_by uuid default auth.uid(),
  sent_at timestamptz not null default now(),
  primary key (offer_id, follower_id)
);
alter table public.directory_offer_sends enable row level security;

-- العرض خدمة للاشتراك الكامل الساري فقط
create or replace function public.directory_is_full(p_id text) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from directory_businesses b where b.id = p_id and not b.hidden and not coalesce(b.sample, false)
    and b.plan = 'full' and b.paid_until >= (now() at time zone 'Asia/Gaza')::date)
$$;

-- الزائر يرى العرض الساري فقط، والموظف يرى الكل
drop policy if exists offers_read on public.directory_offers;
create policy offers_read on public.directory_offers for select
  using ((not stopped and (now() at time zone 'Asia/Gaza')::date between starts_on and ends_on) or public.can_site('gaza-directory'));
drop policy if exists offers_add on public.directory_offers;
create policy offers_add on public.directory_offers for insert to authenticated
  with check (public.can_site('gaza-directory') and public.directory_is_full(business_id));
drop policy if exists offers_edit on public.directory_offers;
create policy offers_edit on public.directory_offers for update to authenticated
  using (public.can_site('gaza-directory')) with check (public.can_site('gaza-directory'));

-- أرقام المتابعين والإرسال للمدير فقط
drop policy if exists sends_manage on public.directory_offer_sends;
create policy sends_manage on public.directory_offer_sends for all to authenticated
  using (public.can_site('gaza-directory', true)) with check (public.can_site('gaza-directory', true));

grant select on public.directory_offers to anon, authenticated;
grant insert on public.directory_offers to authenticated;
revoke update on public.directory_offers from anon, authenticated;
grant update (stopped) on public.directory_offers to authenticated;
grant select, insert, update, delete on public.directory_offer_sends to authenticated;
commit;

-- النتيجة
select (select count(*) from public.directory_followers) as "متابعون مسجّلون الآن",
       (select count(*) from public.directory_offers) as "عروض",
       (select count(*) from pg_policies where tablename in ('directory_offers', 'directory_offer_sends')) as "صلاحيات (يجب 4)";
