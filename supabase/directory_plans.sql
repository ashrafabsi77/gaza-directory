-- دليل قطاع غزة التجاري 2027: الاشتراكات (عادي وكامل) والصور الإضافية.
-- يكفي تشغيل هذا الملف مرة واحدة (يشمل أمر الاشتراكات السابق).

-- الاشتراك: حتى أي تاريخ، ونوعه (عادي 30 ₪ أو كامل 50 ₪ شهرياً).
alter table public.directory_businesses add column if not exists paid_until date;
alter table public.directory_businesses add column if not exists plan text not null default 'regular';
alter table public.directory_businesses drop constraint if exists directory_businesses_plan_check;
alter table public.directory_businesses add constraint directory_businesses_plan_check check (plan in ('regular', 'full'));

-- الصور: الصورة الرئيسية (url) و10 صور إضافية (extra).
alter table public.directory_photos alter column url drop not null;
alter table public.directory_photos add column if not exists extra text[] not null default '{}';
alter table public.directory_photos drop constraint if exists directory_photos_extra_max;
alter table public.directory_photos add constraint directory_photos_extra_max check (coalesce(array_length(extra, 1), 0) <= 10);

-- بدء الاشتراك أو تمديده أو تغيير نوعه لمدير الموقع فقط؛ الموظف يعدّل البيانات والصور.
create or replace function public.directory_guard_paid()
returns trigger language plpgsql security definer set search_path = public as $$
declare v_changed boolean;
begin
  if tg_op = 'INSERT' then
    v_changed := new.paid_until is not null or coalesce(new.plan, 'regular') <> 'regular';
  else
    v_changed := new.paid_until is distinct from old.paid_until or new.plan is distinct from old.plan;
  end if;
  if v_changed and auth.uid() is not null and not public.can_site('gaza-directory', true) then
    raise exception 'الاشتراكات لمدير الموقع فقط';
  end if;
  return new;
end $$;
drop trigger if exists directory_businesses_guard_paid on public.directory_businesses;
create trigger directory_businesses_guard_paid before insert or update on public.directory_businesses
  for each row execute function public.directory_guard_paid();

notify pgrst, 'reload schema';
