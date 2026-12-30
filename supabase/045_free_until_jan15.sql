-- 045: الفترة المجانية تنتهي 15/1/2027 (يوم الإطلاق) بدل 15/2/2027. آمن للتشغيل أكثر من مرة.
-- يُقدَّم تاريخ الاشتراك المجاني فقط. أي محل له دفعة مسجلة لا يتغير. التواريخ القديمة تُحفظ في نسخة احتياطية.
begin;

create or replace function public.directory_guard_paid()
returns trigger language plpgsql security definer set search_path = public as $$
declare v_changed boolean; v_free constant date := date '2027-01-15';
begin
  if auth.uid() is null or public.can_site('gaza-directory', true) then return new; end if;
  if tg_op = 'INSERT' then
    -- محل جديد من نموذج الإضافة. عند تعديل محل قائم لا تُحفظ هاتان القيمتان، فيبقى اشتراكه كما هو.
    if new.id like 'n%' and (now() at time zone 'Asia/Gaza')::date <= v_free then
      new.plan := 'full'; new.paid_until := v_free;
      return new;
    end if;
    v_changed := new.paid_until is not null or coalesce(new.plan, 'regular') <> 'regular'
                 or false;
  else
    v_changed := new.paid_until is distinct from old.paid_until or new.plan is distinct from old.plan
                 or (old.marketer is not null and new.marketer is distinct from old.marketer);
  end if;
  if v_changed then raise exception 'الاشتراكات وتغيير المسوق لمدير الموقع فقط'; end if;
  return new;
end $$;

create or replace function public.directory_confirm_payment(p_business text, p_plan text, p_amount numeric, p_months int, p_day date, p_note text, p_ref uuid)
returns date language plpgsql security definer set search_path = public as $$
declare b directory_businesses; v_until date; v_today date := (now() at time zone 'Asia/Gaza')::date;
begin
  if not public.can_site('gaza-directory', true) then raise exception 'تأكيد الدفع لمدير الموقع فقط'; end if;
  if p_ref is null or p_plan is null or p_plan not in ('regular', 'full') then raise exception 'بيانات الدفعة ناقصة'; end if;
  if p_amount is null or p_amount <= 0 then raise exception 'اكتب المبلغ المقبوض'; end if;
  if p_months is null or p_months not between 1 and 24 then raise exception 'عدد الأشهر من 1 إلى 24'; end if;
  if p_day is null or p_day > v_today then raise exception 'تاريخ القبض غير صحيح'; end if;
  select * into b from directory_businesses where id = p_business and not hidden for update;
  if not found then raise exception 'احفظ بيانات المحل أولاً ثم سجّل الدفعة'; end if;
  select paid_until into v_until from directory_payments where ref = p_ref;
  if found then return v_until; end if;
  v_until := greatest(coalesce(b.paid_until, v_today - 1), v_today - 1, case when v_today <= date '2027-01-15' then date '2027-01-15' end) + p_months * 30;
  update directory_businesses set plan = p_plan, paid_until = v_until, updated_at = now() where id = p_business;
  insert into directory_payments (at, business_id, business_name, plan, amount, days, paid_until, marketer, collected_by, note, ref)
  values (case when p_day = v_today then now() else (p_day + time '12:00') at time zone 'Asia/Gaza' end,
          p_business, b.name, p_plan, p_amount, p_months * 30, v_until, b.marketer, auth.uid(), nullif(trim(p_note), ''), p_ref);
  return v_until;
end $$;
revoke execute on function public.directory_confirm_payment(text, text, numeric, int, date, text, uuid) from public, anon;
grant execute on function public.directory_confirm_payment(text, text, numeric, int, date, text, uuid) to authenticated;

create table if not exists public.directory_free_period_backup (
  business_id text primary key, paid_until date not null, saved_at timestamptz not null default now());
alter table public.directory_free_period_backup enable row level security;
revoke all on public.directory_free_period_backup from anon, authenticated;

insert into public.directory_free_period_backup (business_id, paid_until)
select b.id, b.paid_until from public.directory_businesses b
 where b.paid_until = date '2027-02-15'
   and not exists (select 1 from public.directory_payments p where p.business_id = b.id)
on conflict (business_id) do nothing;

select set_config('beonline.sync', 'on', true);
update public.directory_businesses b set paid_until = date '2027-01-15', updated_at = now()
 where b.paid_until = date '2027-02-15'
   and not exists (select 1 from public.directory_payments p where p.business_id = b.id);

commit;
notify pgrst, 'reload schema';

-- النتيجة
select (select count(*) from public.directory_businesses where paid_until = date '2027-01-15') as "مجاني حتى 15/1",
       (select count(*) from public.directory_businesses where paid_until = date '2027-02-15') as "بقي على 15/2",
       (select count(*) from public.directory_free_period_backup) as "محفوظة في النسخة";
