-- 051: نظام المسوقين (الأفلييت): عمولة ثابتة بالشيكل عن أول دفعة لكل محل (الافتراضي 10 ₪)، يغيّرها المدير لكل مسوق،
-- وسجل ما استلمه كل مسوق. آمن للتشغيل أكثر من مرة. يحتاج 045 و049.
begin;

alter table public.directory_pay_rates add column if not exists marketer_fee numeric(10, 2) not null default 10 check (marketer_fee >= 0);

create table if not exists public.directory_marketer_fees (
  marketer uuid primary key references public.profiles (id) on delete cascade,
  fee numeric(10, 2) not null check (fee >= 0),
  updated_at timestamptz not null default now()
);
create table if not exists public.directory_payouts (
  id bigserial primary key,
  at timestamptz not null default now(),
  marketer uuid not null references public.profiles (id) on delete restrict,
  amount numeric(10, 2) not null check (amount <> 0),
  note text,
  by_user uuid references public.profiles (id) on delete set null default auth.uid(),
  ref uuid not null unique
);
-- لا قراءة ولا كتابة مباشرة: كل شيء عبر الدوال أدناه، ولا تُحذف دفعة مسوق (التصحيح بمبلغ سالب)
alter table public.directory_marketer_fees enable row level security;
alter table public.directory_payouts enable row level security;
revoke all on public.directory_marketer_fees, public.directory_payouts from public, anon, authenticated;

-- العمولة تُحفظ مع الدفعة وقت تأكيدها، فتغيير النسبة لاحقاً لا يغيّر القديم
alter table public.directory_payments add column if not exists commission numeric(10, 2);

create or replace function public.directory_marketer_fee(p_marketer uuid) returns numeric
language sql stable security definer set search_path = public as $$
  select coalesce((select fee from directory_marketer_fees where marketer = p_marketer),
                  (select marketer_fee from directory_pay_rates where id = 1), 10);
$$;
revoke execute on function public.directory_marketer_fee(uuid) from public, anon, authenticated;

create or replace function public.directory_set_commission() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'UPDATE' then
    if coalesce(current_setting('beonline.commission_move', true), '') <> 'on' then new.commission := old.commission; end if;
    return new;
  end if;
  perform pg_advisory_xact_lock(hashtext('dir-pay:' || new.business_id));
  new.commission := case when new.marketer is not null
      and not exists (select 1 from directory_payments p where p.business_id = new.business_id)
    then directory_marketer_fee(new.marketer) else 0 end;
  return new;
end $$;

-- تعبئة الدفعات السابقة مرة واحدة (قبل تركيب الحارس): أول دفعة لكل محل فقط
drop trigger if exists directory_payments_commission on public.directory_payments;
update public.directory_payments p set commission = case
    when p.marketer is not null and p.id = (select q.id from public.directory_payments q where q.business_id = p.business_id order by q.at, q.id limit 1)
    then public.directory_marketer_fee(p.marketer) else 0 end
 where p.commission is null;
create trigger directory_payments_commission before insert or update of commission on public.directory_payments
  for each row execute function public.directory_set_commission();

-- إن حُذفت الدفعة التي حُسبت عنها العمولة وبقيت للمحل دفعة أخرى، تنتقل العمولة إلى أقدم دفعة باقية
create or replace function public.directory_move_commission() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_next bigint;
begin
  if coalesce(old.commission, 0) > 0 then
    select id into v_next from directory_payments where business_id = old.business_id order by at, id limit 1;
    if v_next is not null then
      perform set_config('beonline.commission_move', 'on', true);
      update directory_payments set commission = old.commission where id = v_next and marketer = old.marketer;
      perform set_config('beonline.commission_move', '', true);
    end if;
  end if;
  return old;
end $$;
drop trigger if exists directory_payments_commission_move on public.directory_payments;
create trigger directory_payments_commission_move after delete on public.directory_payments
  for each row execute function public.directory_move_commission();

-- حساب مسوق واحد: المسوق يرى حسابه فقط، والمدير يرى أي حساب
create or replace function public.directory_marketer_account(p_marketer uuid default null) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare v uuid := coalesce(p_marketer, auth.uid()); v_earned numeric; v_paid numeric;
begin
  if auth.uid() is null or not public.can_site('gaza-directory', v is distinct from auth.uid()) then
    raise exception 'لا صلاحية لعرض هذا الحساب';
  end if;
  select coalesce(sum(commission), 0) into v_earned from directory_payments where marketer = v;
  select coalesce(sum(amount), 0) into v_paid from directory_payouts where marketer = v;
  return jsonb_build_object(
    'fee', directory_marketer_fee(v), 'earned', v_earned, 'paid', v_paid, 'balance', v_earned - v_paid,
    'pending_cards', (select count(*) from directory_requests where marketer = v and status = 'pending'),
    'shops', coalesce((select jsonb_agg(s order by s->>'added' desc) from (
        select jsonb_build_object('id', b.id, 'name', b.name, 'phone', b.phone, 'area', b.area, 'plan', b.plan,
                 'paid_until', b.paid_until, 'added', b.updated_at,
                 'payments', (select count(*) from directory_payments p where p.business_id = b.id),
                 'commission', (select coalesce(sum(p.commission), 0) from directory_payments p where p.business_id = b.id and p.marketer = v)) s
          from directory_businesses b where b.marketer = v and not b.hidden) x), '[]'::jsonb),
    'payouts', coalesce((select jsonb_agg(jsonb_build_object('at', at, 'amount', amount, 'note', note) order by at desc)
        from directory_payouts where marketer = v), '[]'::jsonb));
end $$;

-- كل المسوقين (للمدير)
create or replace function public.directory_marketer_accounts() returns jsonb
language plpgsql stable security definer set search_path = public as $$
begin
  if not public.can_site('gaza-directory', true) then raise exception 'حسابات المسوقين لمدير الموقع فقط'; end if;
  return jsonb_build_object(
    'default_fee', (select marketer_fee from directory_pay_rates where id = 1),
    'list', coalesce((select jsonb_agg(row order by (row->>'balance')::numeric desc, row->>'name') from (
      select jsonb_build_object('id', m.id, 'name', pr.full_name, 'code', pr.unique_code,
               'own_fee', f.fee,
               'shops', (select count(*) from directory_businesses b where b.marketer = m.id and not b.hidden),
               'paid_shops', (select count(distinct business_id) from directory_payments p where p.marketer = m.id and p.commission > 0),
               'earned', e.v, 'paid', o.v, 'balance', e.v - o.v) as row
        from (select marketer as id from directory_businesses where marketer is not null and not hidden
              union select marketer from directory_payments where marketer is not null
              union select marketer from directory_payouts
              union select profile_id from staff_roles where department = 'marketing' or 'marketing' = any (coalesce(extra_departments, '{}'))) m
        join profiles pr on pr.id = m.id
        left join directory_marketer_fees f on f.marketer = m.id
        cross join lateral (select coalesce(sum(commission), 0) v from directory_payments where marketer = m.id) e
        cross join lateral (select coalesce(sum(amount), 0) v from directory_payouts where marketer = m.id) o
    ) t), '[]'::jsonb));
end $$;

-- p_marketer فارغ = تغيير الافتراضي. p_fee فارغ = عودة المسوق إلى الافتراضي.
create or replace function public.directory_set_marketer_fee(p_marketer uuid, p_fee numeric) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.can_site('gaza-directory', true) then raise exception 'تغيير العمولة لمدير الموقع فقط'; end if;
  if p_fee < 0 or p_fee > 1000 then raise exception 'العمولة من 0 إلى 1000 شيكل'; end if;
  if p_marketer is null then
    if p_fee is null then raise exception 'اكتب العمولة الافتراضية'; end if;
    update directory_pay_rates set marketer_fee = p_fee, updated_at = now() where id = 1;
  elsif p_fee is null then delete from directory_marketer_fees where marketer = p_marketer;
  else insert into directory_marketer_fees (marketer, fee) values (p_marketer, p_fee)
       on conflict (marketer) do update set fee = excluded.fee, updated_at = now();
  end if;
end $$;

create or replace function public.directory_add_payout(p_marketer uuid, p_amount numeric, p_note text, p_ref uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.can_site('gaza-directory', true) then raise exception 'تسجيل الدفعات لمدير الموقع فقط'; end if;
  if p_marketer is null or p_ref is null or p_amount is null or p_amount = 0 or abs(p_amount) > 100000 then raise exception 'اكتب مبلغاً صحيحاً'; end if;
  insert into directory_payouts (marketer, amount, note, ref) values (p_marketer, p_amount, nullif(trim(p_note), ''), p_ref)
  on conflict (ref) do nothing;
end $$;

revoke execute on function public.directory_marketer_account(uuid), public.directory_marketer_accounts(),
  public.directory_set_marketer_fee(uuid, numeric), public.directory_add_payout(uuid, numeric, text, uuid) from public, anon;
grant execute on function public.directory_marketer_account(uuid), public.directory_marketer_accounts(),
  public.directory_set_marketer_fee(uuid, numeric), public.directory_add_payout(uuid, numeric, text, uuid) to authenticated;

commit;
notify pgrst, 'reload schema';

-- النتيجة
select (select marketer_fee from public.directory_pay_rates where id = 1) as "العمولة الافتراضية ₪",
       (select count(*) from public.directory_payments) as "دفعات مسجلة",
       (select coalesce(sum(commission), 0) from public.directory_payments) as "عمولات محسوبة ₪";
