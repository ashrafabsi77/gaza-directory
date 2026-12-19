-- دليل قطاع غزة التجاري 2027: سجل إدخالات الموظفين، المسوقون، والتحصيل.
-- يُشغَّل مرة واحدة بعد أمر الاشتراكات (directory_plans.sql).

-- ---------- المسوق الذي جلب المحل ----------
alter table public.directory_businesses add column if not exists marketer uuid references public.profiles (id) on delete set null;

-- ---------- سجل الإدخالات: يكتبه الخادم تلقائياً، لا يستطيع الموظف تزويره ----------
create table if not exists public.directory_log (
  id           bigserial primary key,
  at           timestamptz not null default now(),
  staff        uuid references public.profiles (id) on delete set null,
  business_id  text not null,
  business_name text,
  action       text not null check (action in ('add', 'edit', 'main_photo', 'extra_photo')),
  qty          int  not null default 1 check (qty > 0)
);
create index if not exists directory_log_at_idx on public.directory_log (at);
create index if not exists directory_log_staff_idx on public.directory_log (staff);
alter table public.directory_log enable row level security;
drop policy if exists "directory log: managers read" on public.directory_log;
create policy "directory log: managers read" on public.directory_log for select using (public.can_site('gaza-directory', true));
grant select on public.directory_log to authenticated;

-- محل جديد = معرّف يبدأ بـ n أُضيف من الدليل؛ أي حفظ آخر يغيّر بيانات المحل = تعديل.
create or replace function public.directory_log_business()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null or coalesce(current_setting('beonline.sync', true), '') = 'on' then return new; end if;
  if tg_op = 'INSERT' then
    if new.hidden then return new; end if;
    insert into public.directory_log (staff, business_id, business_name, action)
    values (auth.uid(), new.id, new.name, case when new.id like 'n%' then 'add' else 'edit' end);
  elsif not new.hidden and (row(new.name, new.cat, new.gov, new.area, new.street, new.phone, new.hours, new.lat, new.lng,
            new.facebook, new.instagram, new.tiktok, new.telegram)
        is distinct from row(old.name, old.cat, old.gov, old.area, old.street, old.phone, old.hours, old.lat, old.lng,
            old.facebook, old.instagram, old.tiktok, old.telegram)) then
    insert into public.directory_log (staff, business_id, business_name, action) values (auth.uid(), new.id, new.name, 'edit');
  end if;
  return new;
end $$;
drop trigger if exists directory_businesses_log on public.directory_businesses;
create trigger directory_businesses_log after insert or update on public.directory_businesses
  for each row execute function public.directory_log_business();

-- صورة رئيسية جديدة، وكل صورة إضافية جديدة تُحسب مرة واحدة.
create or replace function public.directory_log_photos()
returns trigger language plpgsql security definer set search_path = public as $$
declare v_name text; v_new int;
begin
  if auth.uid() is null or coalesce(current_setting('beonline.sync', true), '') = 'on' then return new; end if;
  select name into v_name from public.directory_businesses where id = new.business_id;
  if new.url is not null and (tg_op = 'INSERT' or new.url is distinct from old.url) then
    insert into public.directory_log (staff, business_id, business_name, action) values (auth.uid(), new.business_id, v_name, 'main_photo');
  end if;
  select count(*) into v_new from unnest(coalesce(new.extra, '{}')) u
   where tg_op = 'INSERT' or not (u = any (coalesce(old.extra, '{}')));
  if v_new > 0 then
    insert into public.directory_log (staff, business_id, business_name, action, qty) values (auth.uid(), new.business_id, v_name, 'extra_photo', v_new);
  end if;
  return new;
end $$;
drop trigger if exists directory_photos_log on public.directory_photos;
create trigger directory_photos_log after insert or update on public.directory_photos
  for each row execute function public.directory_log_photos();

-- ---------- التحصيل: كل مبلغ يقبضه المدير من محل ----------
create table if not exists public.directory_payments (
  id            bigserial primary key,
  at            timestamptz not null default now(),
  business_id   text not null,
  business_name text,
  plan          text not null check (plan in ('regular', 'full')),
  amount        numeric(10, 2) not null check (amount >= 0),
  days          int not null default 30,
  paid_until    date,
  marketer      uuid references public.profiles (id) on delete set null,
  collected_by  uuid references public.profiles (id) on delete set null default auth.uid(),
  note          text
);
create index if not exists directory_payments_at_idx on public.directory_payments (at);
alter table public.directory_payments enable row level security;
drop policy if exists "directory payments: managers" on public.directory_payments;
create policy "directory payments: managers" on public.directory_payments for all
  using (public.can_site('gaza-directory', true)) with check (public.can_site('gaza-directory', true));
grant select, insert, update, delete on public.directory_payments to authenticated;
grant usage on sequence public.directory_payments_id_seq to authenticated;

-- ---------- أسعار الإدخال ونسبة المسوق (يعدّلها المدير من صفحة التقارير) ----------
-- rates: أسعار كل نوع إدخال لمدخل البيانات وللمسوق، ونسبة كل منهما من التحصيل؛ marketer_pct: نصيب المسوق من أول اشتراك.
create table if not exists public.directory_pay_rates (
  id            int primary key default 1 check (id = 1),
  rates         jsonb not null default '{}',
  marketer_pct  numeric(5, 2) not null default 33.33,
  updated_at    timestamptz not null default now()
);
insert into public.directory_pay_rates (id) values (1) on conflict (id) do nothing;
alter table public.directory_pay_rates enable row level security;
drop policy if exists "directory rates: managers" on public.directory_pay_rates;
create policy "directory rates: managers" on public.directory_pay_rates for all
  using (public.can_site('gaza-directory', true)) with check (public.can_site('gaza-directory', true));
grant select, update on public.directory_pay_rates to authenticated;

-- ---------- قائمة موظفي الدليل (الاسم والكود والقسم) ----------
create or replace function public.directory_staff()
returns table (id uuid, full_name text, unique_code text, level int, department text)
language sql stable security definer set search_path = public as $$
  select p.id, p.full_name, p.unique_code, public.staff_level(p.id), r.department
    from public.profiles p left join public.staff_roles r on r.profile_id = p.id
   where public.can_site('gaza-directory')
     and (p.role in ('ADMIN', 'STAFF', 'TEAM') or r.profile_id is not null)
     and (public.staff_level(p.id) <= 3 or coalesce(r.all_sites, false) or 'gaza-directory' = any (coalesce(r.sites, '{}')))
   order by public.staff_level(p.id), p.full_name;
$$;
grant execute on function public.directory_staff() to authenticated;

-- ---------- تغيير المسوق لمحل قائم للمدير فقط (يكمّل حارس الاشتراكات) ----------
create or replace function public.directory_guard_paid()
returns trigger language plpgsql security definer set search_path = public as $$
declare v_changed boolean;
begin
  if tg_op = 'INSERT' then
    v_changed := new.paid_until is not null or coalesce(new.plan, 'regular') <> 'regular'
                 or (new.marketer is not null and new.id not like 'n%');
  else
    v_changed := new.paid_until is distinct from old.paid_until or new.plan is distinct from old.plan
                 or new.marketer is distinct from old.marketer;
  end if;
  if v_changed and auth.uid() is not null and not public.can_site('gaza-directory', true) then
    raise exception 'الاشتراكات وتغيير المسوق لمدير الموقع فقط';
  end if;
  return new;
end $$;

notify pgrst, 'reload schema';
