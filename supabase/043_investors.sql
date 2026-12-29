-- 043: المستثمرون في دليل غزة. المدير العام يضيفهم ويحدد نسبة كل واحد، والمستثمر يرى بكوده بياناته فقط.
-- آمن للتشغيل أكثر من مرة (ويحدّث النسخة الأولى من الملف إن كانت قد شُغّلت).
begin;
create table if not exists public.directory_investors (
  id         bigserial primary key,
  name       text not null,
  amount     numeric(12, 2) not null check (amount > 0),
  pct        numeric(5, 2) not null default 10 check (pct > 0 and pct <= 100),
  start_on   date not null,
  code_hash  text not null unique,
  active     boolean not null default true,
  created_at timestamptz not null default now()
);
alter table public.directory_investors add column if not exists notes text;
-- لا توجد أي سياسة قراءة: الوصول للجدول من خلال الدوال التالية فقط.
alter table public.directory_investors enable row level security;
revoke all on public.directory_investors from public, anon, authenticated;

drop function if exists public.directory_investor_add(text, numeric, numeric, date);
drop function if exists public.directory_investor_list();

create or replace function public.directory_investor_boss() returns void
language plpgsql security definer set search_path = public as $$
begin
  if not coalesce(public.can_site('gaza-directory', true) and public.staff_level() = 1, false) then
    raise exception 'إدارة المستثمرين للمدير العام فقط';
  end if;
end $$;

create or replace function public.directory_investor_hash(p_code text) returns text
language sql immutable set search_path = public as $$
  select encode(sha256(convert_to(lower(trim(p_code)), 'UTF8')), 'hex');
$$;

-- إضافة (p_id فارغ) أو تعديل. عند الإضافة ترجّع الكود مرة واحدة ولا يُحفظ إلا بصمته.
create or replace function public.directory_investor_save(p_id bigint, p_name text, p_amount numeric, p_pct numeric, p_start date, p_notes text)
returns text language plpgsql security definer set search_path = public as $$
declare v_code text;
begin
  perform public.directory_investor_boss();
  if nullif(trim(p_name), '') is null or p_amount is null or p_pct is null or p_start is null then raise exception 'بيانات المستثمر ناقصة'; end if;
  lock table directory_investors in exclusive mode;
  if coalesce((select sum(pct) from directory_investors where active and id is distinct from p_id), 0) + p_pct > 100 then
    raise exception 'مجموع نسب المستثمرين يتجاوز 100%%';
  end if;
  if p_id is null then
    v_code := left(replace(gen_random_uuid()::text, '-', ''), 12);
    insert into directory_investors (name, amount, pct, start_on, notes, code_hash)
    values (trim(p_name), p_amount, p_pct, p_start, nullif(trim(p_notes), ''), public.directory_investor_hash(v_code));
  else
    update directory_investors set name = trim(p_name), amount = p_amount, pct = p_pct, start_on = p_start, notes = nullif(trim(p_notes), '')
     where id = p_id;
    if not found then raise exception 'المستثمر غير موجود'; end if;
  end if;
  return v_code;
end $$;

-- كود جديد (إذا ضاع القديم) ويعيد تفعيل المستثمر الموقوف.
create or replace function public.directory_investor_newcode(p_id bigint)
returns text language plpgsql security definer set search_path = public as $$
declare v_code text := left(replace(gen_random_uuid()::text, '-', ''), 12);
begin
  perform public.directory_investor_boss();
  lock table directory_investors in exclusive mode;
  if coalesce((select sum(pct) from directory_investors where active or id = p_id), 0) > 100 then
    raise exception 'مجموع نسب المستثمرين يتجاوز 100%%';
  end if;
  update directory_investors set code_hash = public.directory_investor_hash(v_code), active = true where id = p_id;
  if not found then raise exception 'المستثمر غير موجود'; end if;
  return v_code;
end $$;

create or replace function public.directory_investor_stop(p_id bigint)
returns void language plpgsql security definer set search_path = public as $$
begin
  perform public.directory_investor_boss();
  update directory_investors set active = false where id = p_id;
end $$;

create or replace function public.directory_investor_list()
returns table (id bigint, name text, amount numeric, pct numeric, start_on date, notes text, active boolean)
language plpgsql security definer set search_path = public as $$
begin
  perform public.directory_investor_boss();
  return query select i.id, i.name, i.amount, i.pct, i.start_on, i.notes, i.active from directory_investors i order by i.id;
end $$;

-- دخل الدليل غير الاشتراكات (إعلانات وخدمات). الإلغاء لا يحذف السطر.
create table if not exists public.directory_income (
  id         bigserial primary key,
  day        date not null,
  kind       text not null check (kind in ('ad', 'photo', 'messages', 'other')),
  details    text not null,
  amount     numeric(12, 2) not null check (amount > 0),
  voided     boolean not null default false,
  ref        uuid not null unique,
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now()
);
alter table public.directory_income enable row level security;
drop policy if exists "directory income: managers" on public.directory_income;
create policy "directory income: managers" on public.directory_income for all
  using (public.can_site('gaza-directory', true)) with check (public.can_site('gaza-directory', true));
revoke all on public.directory_income from public, anon, authenticated;
grant select, insert, update on public.directory_income to authenticated;
grant usage on sequence public.directory_income_id_seq to authenticated;

-- كل دخل الدليل في مكان واحد: الاشتراكات المؤكدة + الإعلانات والخدمات. عرض داخلي.
create or replace view public.directory_all_income as
  select (p.at at time zone 'Asia/Gaza')::date as day, 'sub'::text as kind,
         coalesce(p.business_name, p.business_id) || ' · ' || case p.plan when 'full' then 'اشتراك كامل' else 'اشتراك عادي' end as details,
         p.amount, 's' || p.id as key
    from public.directory_payments p
  union all
  select i.day, i.kind, i.details, i.amount, 'i' || i.id from public.directory_income i where not i.voided;
revoke all on public.directory_all_income from public, anon, authenticated;

-- التقرير: المجاميع حسب النوع وحسب الشهر منذ تاريخ البداية. دالة داخلية.
create or replace function public.directory_investor_report(i public.directory_investors)
returns jsonb language sql stable security definer set search_path = public as $$
  with r as (select * from directory_all_income where day >= i.start_on),
  m as (select to_char(day, 'YYYY-MM') as month, sum(amount) as revenue from r group by 1),
  k as (select kind, sum(amount) as revenue from r group by 1)
  select jsonb_build_object(
    'name', i.name, 'amount', i.amount, 'pct', i.pct, 'start_on', i.start_on, 'notes', i.notes,
    'revenue', coalesce((select sum(revenue) from m), 0),
    'share', round(coalesce((select sum(revenue) from m), 0) * i.pct / 100, 2),
    'kinds', coalesce((select jsonb_agg(jsonb_build_object('kind', kind, 'revenue', revenue) order by revenue desc) from k), '[]'::jsonb),
    'months', coalesce((select jsonb_agg(jsonb_build_object('month', month, 'revenue', revenue, 'share', round(revenue * i.pct / 100, 2)) order by month desc) from m), '[]'::jsonb));
$$;

-- تفاصيل شهر واحد، 100 عملية في كل دفعة. دالة داخلية.
create or replace function public.directory_investor_lines(i public.directory_investors, p_month text, p_offset int)
returns jsonb language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(jsonb_build_object('day', x.day, 'kind', x.kind, 'details', x.details, 'amount', x.amount) order by x.day desc, x.key), '[]'::jsonb)
    from (select * from directory_all_income
           where day >= i.start_on and to_char(day, 'YYYY-MM') = p_month
           order by day desc, key limit 100 offset greatest(p_offset, 0)) x;
$$;

create or replace function public.directory_investor_items(p_code text, p_month text, p_offset int default 0)
returns jsonb language sql stable security definer set search_path = public as $$
  select public.directory_investor_lines(i, p_month, p_offset) from directory_investors i
   where i.active and i.code_hash = public.directory_investor_hash(p_code);
$$;

create or replace function public.directory_investor_peek_items(p_id bigint, p_month text, p_offset int default 0)
returns jsonb language plpgsql security definer set search_path = public as $$
begin
  perform public.directory_investor_boss();
  return (select public.directory_investor_lines(i, p_month, p_offset) from directory_investors i where i.id = p_id);
end $$;

-- ما يراه المستثمر بكوده
create or replace function public.directory_investor_view(p_code text)
returns jsonb language sql stable security definer set search_path = public as $$
  select public.directory_investor_report(i) from directory_investors i
   where i.active and i.code_hash = public.directory_investor_hash(p_code);
$$;

-- المدير يرى ما يراه المستثمر
create or replace function public.directory_investor_peek(p_id bigint)
returns jsonb language plpgsql security definer set search_path = public as $$
begin
  perform public.directory_investor_boss();
  return (select public.directory_investor_report(i) from directory_investors i where i.id = p_id);
end $$;

revoke execute on function public.directory_investor_boss(), public.directory_investor_hash(text),
  public.directory_investor_report(public.directory_investors),
  public.directory_investor_save(bigint, text, numeric, numeric, date, text), public.directory_investor_newcode(bigint),
  public.directory_investor_stop(bigint), public.directory_investor_list(), public.directory_investor_peek(bigint),
  public.directory_investor_view(text) from public, anon, authenticated;
grant execute on function public.directory_investor_save(bigint, text, numeric, numeric, date, text), public.directory_investor_newcode(bigint),
  public.directory_investor_stop(bigint), public.directory_investor_list(), public.directory_investor_peek(bigint) to authenticated;
grant execute on function public.directory_investor_view(text) to anon, authenticated;
revoke execute on function public.directory_investor_lines(public.directory_investors, text, int),
  public.directory_investor_items(text, text, int), public.directory_investor_peek_items(bigint, text, int) from public, anon, authenticated;
grant execute on function public.directory_investor_items(text, text, int) to anon, authenticated;
grant execute on function public.directory_investor_peek_items(bigint, text, int) to authenticated;
commit;
notify pgrst, 'reload schema';
