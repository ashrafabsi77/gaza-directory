-- 029: طلبات الموظفين الجدد + عدة صفات للموظف الواحد (مثلاً: مسوّق + إدخال بيانات + مصمم)
-- «القسم الأساسي» يبقى كما هو، وبه يُحسب أجر الإدخال في تقارير الدليل، و«الصفات الإضافية» تضيف صلاحيات أقسامها.
-- آمن للتشغيل أكثر من مرة، ولا يغيّر أي صلاحية محفوظة.
begin;

alter table public.staff_roles add column if not exists extra_departments text[] not null default '{}';

-- كل صفات الموظف: الأساسية ثم الإضافية.
create or replace function public.staff_departments_of(p_uid uuid default auth.uid())
returns text[] language sql stable security definer set search_path = public as $$
  select coalesce((select array_remove(array_prepend(r.department, r.extra_departments), null)
    from public.staff_roles r where r.profile_id = p_uid), '{}'::text[]);
$$;

-- مدير القسم يوجّه كل موظف يشترك معه في صفة واحدة على الأقل.
create or replace function public.can_direct(p_uid uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select auth.uid() is not null and p_uid <> auth.uid()
    and public.staff_level() <= 5
    and public.staff_level() < public.staff_level(p_uid)
    and public.staff_level(p_uid) <= 6
    and (public.staff_level() <> 5 or public.staff_departments_of() && public.staff_departments_of(p_uid));
$$;

-- p_extra = null تعني: اترك الصفات الإضافية كما هي.
drop function if exists public.set_staff_role(uuid, int, text, boolean, text[]);
create or replace function public.set_staff_role(p_profile uuid, p_level int, p_department text default null, p_all_sites boolean default false, p_sites text[] default '{}', p_extra text[] default null)
returns public.staff_roles language plpgsql security definer set search_path = public as $$
declare v_me int := public.staff_level(); r public.staff_roles; v_extra text[];
begin
  if not exists (select 1 from public.profiles where id = p_profile and role in ('ADMIN', 'STAFF', 'TEAM')) then
    raise exception 'هذا الحساب ليس حساب موظف';
  end if;
  if p_profile = auth.uid() and v_me <> 1 then raise exception 'لا يمكنك تغيير مستواك بنفسك'; end if;
  if v_me <> 1 and not (v_me <= 4 and v_me < public.staff_level(p_profile) and p_level > v_me) then
    raise exception 'ليست لديك صلاحية على هذا الموظف أو هذا المستوى';
  end if;
  if p_level < 1 or p_level > 6 then raise exception 'مستوى غير صحيح'; end if;
  v_extra := coalesce(p_extra, (select x.extra_departments from public.staff_roles x where x.profile_id = p_profile), '{}');
  if exists (select 1 from unnest(v_extra) e where not exists (select 1 from public.staff_departments d where d.id = e)) then
    raise exception 'صفة غير معروفة';
  end if;
  v_extra := coalesce((select array_agg(distinct e) from unnest(v_extra) e where e is distinct from nullif(p_department, '')), '{}');
  insert into public.staff_roles (profile_id, level, department, extra_departments, all_sites, sites, updated_by, updated_at)
  values (p_profile, p_level, nullif(p_department, ''), v_extra, coalesce(p_all_sites, false), coalesce(p_sites, '{}'), auth.uid(), now())
  on conflict (profile_id) do update set level = excluded.level, department = excluded.department, extra_departments = excluded.extra_departments,
    all_sites = excluded.all_sites, sites = excluded.sites, updated_by = excluded.updated_by, updated_at = now()
  returning * into r;
  perform public.log_activity('عدّل صلاحيات موظف', (select full_name from public.profiles where id = p_profile), 'staff');
  return r;
end $$;
grant execute on function public.set_staff_role(uuid, int, text, boolean, text[], text[]) to authenticated;

drop function if exists public.staff_overview();
create function public.staff_overview()
returns table (id uuid, full_name text, unique_code text, role text, level int, department text, all_sites boolean, sites text[], can_direct boolean, extra_departments text[])
language sql stable security definer set search_path = public as $$
  select p.id, p.full_name, p.unique_code, p.role::text, public.staff_level(p.id), r.department,
         coalesce(r.all_sites, public.staff_level(p.id) <= 3), coalesce(r.sites, '{}'), public.can_direct(p.id), coalesce(r.extra_departments, '{}')
  from public.profiles p left join public.staff_roles r on r.profile_id = p.id
  where p.role in ('ADMIN', 'STAFF', 'TEAM') and not p.is_suspended
    and (p.id = auth.uid() or public.staff_level() <= 3 or public.can_direct(p.id))
  order by public.staff_level(p.id), p.full_name;
$$;
grant execute on function public.staff_overview() to authenticated;

drop function if exists public.my_staff_role();
create function public.my_staff_role()
returns table (level int, department text, all_sites boolean, sites text[], extra_departments text[])
language sql stable security definer set search_path = public as $$
  select public.staff_level(), public.staff_department(),
         coalesce((select r.all_sites from public.staff_roles r where r.profile_id = auth.uid()), public.staff_level() <= 3),
         coalesce((select r.sites from public.staff_roles r where r.profile_id = auth.uid()), '{}'),
         coalesce((select r.extra_departments from public.staff_roles r where r.profile_id = auth.uid()), '{}');
$$;
grant execute on function public.my_staff_role() to authenticated;

-- ---------- الدليل ----------
-- الإعلانات لمدير الموقع، ولكل من له صفة التسويق (أساسية أو إضافية).
drop policy if exists "directory ads: managers" on public.directory_ads;
create policy "directory ads: managers" on public.directory_ads for all
  using (public.can_site('gaza-directory', true) or (public.can_site('gaza-directory') and 'marketing' = any (public.staff_departments_of())))
  with check (public.can_site('gaza-directory', true) or (public.can_site('gaza-directory') and 'marketing' = any (public.staff_departments_of())));

drop function if exists public.directory_staff();
create function public.directory_staff()
returns table (id uuid, full_name text, unique_code text, level int, department text, extra_departments text[])
language sql stable security definer set search_path = public as $$
  select p.id, p.full_name, p.unique_code, public.staff_level(p.id), r.department, coalesce(r.extra_departments, '{}')
    from public.profiles p left join public.staff_roles r on r.profile_id = p.id
   where public.can_site('gaza-directory')
     and (p.role in ('ADMIN', 'STAFF', 'TEAM') or r.profile_id is not null)
     and (public.staff_level(p.id) <= 3 or coalesce(r.all_sites, false) or 'gaza-directory' = any (coalesce(r.sites, '{}')))
   order by public.staff_level(p.id), p.full_name;
$$;
grant execute on function public.directory_staff() to authenticated;

-- ---------- رابط الدليل والمنصات ----------
-- صلاحية جديدة: زر مكان التاجر في الدليل والمنصات يظهر للمدير ولمن تُمنح له فقط.
create or replace function public.permission_keys()
returns text[] language sql immutable as $$
  select array[
    'ADS', 'OFFERS', 'BANNERS',
    'VENDORS_ADD', 'VENDORS_EDIT', 'PEN', 'VENDORS_PUBLISH', 'VENDORS_DELETE',
    'CATEGORIES', 'BRAND', 'LINKS'
  ]::text[];
$$;

-- ---------- طلبات الموظفين الجدد ----------
-- الموظف يسجّل من صفحة الدخول: حسابه يُنشأ موقوفاً، وطلبه يظهر للمدير العام في «موظف جديد» حتى يوافق أو يرفض.
-- الكتابة من خادم الموقع فقط، والقراءة للمدير.
create table if not exists public.staff_requests (
  profile_id  uuid primary key references public.profiles (id) on delete cascade,
  job         text not null,
  status      text not null default 'pending' check (status in ('pending', 'approved')),
  created_at  timestamptz not null default now(),
  decided_at  timestamptz,
  decided_by  uuid references public.profiles (id) on delete set null
);
alter table public.staff_requests enable row level security;
drop policy if exists "staff requests: admin read" on public.staff_requests;
create policy "staff requests: admin read" on public.staff_requests for select using (public.is_admin());
revoke insert, update, delete on public.staff_requests from anon, authenticated;
grant select on public.staff_requests to authenticated;
grant all on public.staff_requests to service_role;

commit;
notify pgrst, 'reload schema';
