-- 050: عرض الإطلاق صار مدفوعاً. لا تفعيل مجاني تلقائي للمحل الجديد. آمن للتشغيل أكثر من مرة.
-- من يدفع قبل 15/1/2027 يبدأ احتساب مدته من 15/1 (موجود في «تأكيد دفع» منذ 045). الاشتراكات الحالية لا تتغير.
create or replace function public.directory_guard_paid()
returns trigger language plpgsql security definer set search_path = public as $$
declare v_changed boolean;
begin
  if auth.uid() is null or public.can_site('gaza-directory', true) then return new; end if;
  if tg_op = 'INSERT' then
    v_changed := new.paid_until is not null or coalesce(new.plan, 'regular') <> 'regular';
  else
    v_changed := new.paid_until is distinct from old.paid_until or new.plan is distinct from old.plan
                 or (old.marketer is not null and new.marketer is distinct from old.marketer);
  end if;
  if v_changed then raise exception 'الاشتراكات وتغيير المسوق لمدير الموقع فقط'; end if;
  return new;
end $$;
notify pgrst, 'reload schema';

-- النتيجة
select (select pg_get_functiondef('public.directory_guard_paid()'::regprocedure) not like '%v_free%') as "التفعيل المجاني متوقف (يجب true)",
       (select count(*) from public.directory_businesses where not hidden and paid_until = date '2027-01-15') as "محلات مجانية حالياً حتى 15/1";
