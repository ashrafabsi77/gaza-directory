-- 046: خانتان منفصلتان لكل محل: «مدخل البيانات» (تلقائية من الحساب) و«المسوق». آمن للتشغيل أكثر من مرة.
begin;

alter table public.directory_businesses add column if not exists entered_by uuid references public.profiles (id) on delete set null;

-- مدخل البيانات: صاحب الحساب الذي أضاف المحل، أو أول موظف غيّر بيانات محل قديم. لا يغيّره بعدها إلا المدير.
create or replace function public.directory_entered_by()
returns trigger language plpgsql security definer set search_path = public as $$
declare k text; o jsonb; n jsonb; changed boolean := false;
begin
  if auth.uid() is null or coalesce(current_setting('beonline.sync', true), '') = 'on' then return new; end if;
  if tg_op = 'INSERT' then
    if new.entered_by is null or not public.can_site('gaza-directory', true) then new.entered_by := auth.uid(); end if;
    return new;
  end if;
  if public.can_site('gaza-directory', true) then return new; end if;
  new.entered_by := old.entered_by;
  if old.entered_by is null then
    o := to_jsonb(old); n := to_jsonb(new);
    foreach k in array array['name','cat','sub','gov','area','street','facebook','instagram','tiktok','telegram','website'] loop
      if btrim(coalesce(o ->> k, '')) is distinct from btrim(coalesce(n ->> k, '')) then changed := true; end if;
    end loop;
    if right(regexp_replace(coalesce(o ->> 'phone', ''), '\D', '', 'g'), 9) is distinct from right(regexp_replace(coalesce(n ->> 'phone', ''), '\D', '', 'g'), 9) then changed := true; end if;
    if coalesce(o ->> 'hours', '') <> '' and o ->> 'hours' is distinct from n ->> 'hours' then changed := true; end if;
    if round(coalesce((n ->> 'lat')::numeric, 0), 4) <> round(coalesce((o ->> 'lat')::numeric, 0), 4)
       or round(coalesce((n ->> 'lng')::numeric, 0), 4) <> round(coalesce((o ->> 'lng')::numeric, 0), 4) then changed := true; end if;
    if changed then new.entered_by := auth.uid(); end if;
  end if;
  return new;
end $$;
drop trigger if exists directory_businesses_entered_by on public.directory_businesses;
create trigger directory_businesses_entered_by before insert or update on public.directory_businesses
  for each row execute function public.directory_entered_by();

-- المسوق: يختاره الموظف لمحل ليس له مسوق. تغيير مسوق مسجل يبقى للمدير.
do $patch$
declare d text := pg_get_functiondef('public.directory_guard_paid()'::regprocedure);
begin
  if position('old.marketer is not null and' in d) > 0 then return; end if;
  if position('or new.marketer is distinct from old.marketer' in d) = 0 or position('(new.marketer is not null and new.id not like ''n%'')' in d) = 0 then
    raise exception 'حارس الاشتراكات مختلف عن المتوقع، لم يتغير شيء';
  end if;
  d := replace(d, 'or new.marketer is distinct from old.marketer', 'or (old.marketer is not null and new.marketer is distinct from old.marketer)');
  d := replace(d, '(new.marketer is not null and new.id not like ''n%'')', 'false');
  execute d;
end $patch$;

-- المحلات التي أضافها الفريق سابقاً: مدخل بياناتها من سجل الإضافة
select set_config('beonline.sync', 'on', true);
update public.directory_businesses b set entered_by = l.staff
  from (select distinct on (business_id) business_id, staff from public.directory_log
         where action = 'add' and staff is not null order by business_id, at) l
 where b.id = l.business_id and b.entered_by is null;

commit;
notify pgrst, 'reload schema';

-- النتيجة
select (select count(*) from public.directory_businesses where entered_by is not null) as "محلات عُرف مدخل بياناتها",
       position('old.marketer is not null and' in pg_get_functiondef('public.directory_guard_paid()'::regprocedure)) > 0 as "قاعدة المسوق تعمل";
