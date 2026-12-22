-- 032: مسح المبالغ التجريبية، وتسجيل الدفع رسمياً بخطوة تأكيد منفصلة بعد القبض
-- المبالغ القديمة تُنسخ أولاً إلى directory_payments_backup ثم تُمسح مرة واحدة فقط:
-- إعادة تشغيل الملف لا تمسح أي دفعة رسمية تُسجَّل لاحقاً.
begin;
do $$
begin
  if to_regclass('public.directory_payments_backup') is null then
    lock table public.directory_payments in access exclusive mode;
    create table public.directory_payments_backup as select *, now() as saved_at from public.directory_payments;
    alter table public.directory_payments_backup enable row level security;
    revoke all on public.directory_payments_backup from public, anon, authenticated;
    delete from public.directory_payments where true;
  end if;
end $$;

-- رقم خاص لكل تأكيد: إعادة الضغط مع ضعف الإنترنت لا تسجّل الدفعة مرتين
alter table public.directory_payments add column if not exists ref uuid;
create unique index if not exists directory_payments_ref_uq on public.directory_payments (ref) where ref is not null;

-- تأكيد دفعة: يسجّل المبلغ ويمدّد الاشتراك معاً، أو لا يفعل شيئاً. المدة تبدأ بعد نهاية الاشتراك الحالي أو الفترة المجانية.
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
  v_until := greatest(coalesce(b.paid_until, v_today - 1), v_today - 1, case when v_today <= date '2027-02-15' then date '2027-02-15' end) + p_months * 30;
  update directory_businesses set plan = p_plan, paid_until = v_until, updated_at = now() where id = p_business;
  insert into directory_payments (at, business_id, business_name, plan, amount, days, paid_until, marketer, collected_by, note, ref)
  values (case when p_day = v_today then now() else (p_day + time '12:00') at time zone 'Asia/Gaza' end,
          p_business, b.name, p_plan, p_amount, p_months * 30, v_until, b.marketer, auth.uid(), nullif(trim(p_note), ''), p_ref);
  return v_until;
end $$;
revoke execute on function public.directory_confirm_payment(text, text, numeric, int, date, text, uuid) from public, anon;
grant execute on function public.directory_confirm_payment(text, text, numeric, int, date, text, uuid) to authenticated;
commit;
notify pgrst, 'reload schema';

-- النتيجة
select (select count(*) from public.directory_payments) as "مبالغ مسجلة الآن",
       (select count(*) from public.directory_payments_backup) as "مبالغ مُسحت (محفوظة في النسخة)",
       (select coalesce(sum(amount), 0) from public.directory_payments_backup) as "مجموعها";
