-- 049: «بطاقة التاجر»: التاجر يعبئ بياناته وصوره من رابط، وتصل للموظف ليدخلها محلاً جديداً. آمن للتشغيل أكثر من مرة، ولا يغيّر أي محل أو صورة موجودة.
begin;

create table if not exists public.directory_requests (
  id text primary key check (id ~ '^[0-9a-f]{32}$'),
  status text not null default 'draft' check (status in ('draft', 'pending', 'entered', 'rejected')),
  data jsonb not null default '{}',
  files text[] not null default '{}',
  marketer uuid references public.profiles (id) on delete set null,
  consent_at timestamptz,
  created_at timestamptz not null default now(),
  sent_at timestamptz,
  business_id text,
  reviewed_by uuid, reviewed_at timestamptz
);
create index if not exists directory_requests_status on public.directory_requests (status, created_at);
alter table public.directory_requests enable row level security;

-- الموظف فقط يقرأ البطاقات ويغيّر حالتها. التاجر والزائر لا يقرآن شيئاً.
drop policy if exists requests_read on public.directory_requests;
create policy requests_read on public.directory_requests for select to authenticated
  using (status <> 'draft' and public.can_site('gaza-directory'));
drop policy if exists requests_review on public.directory_requests;
create policy requests_review on public.directory_requests for update to authenticated
  using (status = 'pending' and public.can_site('gaza-directory'))
  with check (status in ('entered', 'rejected') and reviewed_by = auth.uid() and public.can_site('gaza-directory'));
revoke all on public.directory_requests from anon, authenticated;
grant select on public.directory_requests to authenticated;
grant update (status, business_id, reviewed_by, reviewed_at) on public.directory_requests to authenticated;

-- مخزن مغلق لصور البطاقات: صور JPG فقط، وحتى 3 ميجا للصورة
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('merchant-requests', 'merchant-requests', false, 3145728, array['image/jpeg'])
on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

-- يقبل الرفع فقط داخل مجلد بطاقة بدأت خلال يوم ولم تُرسل بعد، وحتى 14 ملفاً للبطاقة و1500 للمخزن كله
create or replace function public.directory_request_file_ok(p_name text) returns boolean
language sql stable security definer set search_path = public as $$
  select p_name ~ '^[0-9a-f]{32}/[0-9a-z-]{1,40}\.jpg$'
     and exists (select 1 from directory_requests r where r.id = split_part(p_name, '/', 1) and r.status = 'draft' and r.created_at > now() - interval '1 day')
     and (select count(*) from storage.objects o where o.bucket_id = 'merchant-requests' and o.name like split_part(p_name, '/', 1) || '/%') < 14
     and (select count(*) from storage.objects o where o.bucket_id = 'merchant-requests') < 1500
$$;
drop policy if exists "merchant requests: add" on storage.objects;
create policy "merchant requests: add" on storage.objects for insert to anon, authenticated
  with check (bucket_id = 'merchant-requests' and public.directory_request_file_ok(name));
drop policy if exists "merchant requests: staff read" on storage.objects;
create policy "merchant requests: staff read" on storage.objects for select to authenticated
  using (bucket_id = 'merchant-requests' and public.can_site('gaza-directory'));
drop policy if exists "merchant requests: staff delete" on storage.objects;
create policy "merchant requests: staff delete" on storage.objects for delete to authenticated
  using (bucket_id = 'merchant-requests' and public.can_site('gaza-directory'));

-- بداية بطاقة: رقم سري لا يُخمَّن. حد أقصى يمنع العبث.
create or replace function public.directory_request_start() returns text
language plpgsql security definer set search_path = public as $$
declare v_id text := replace(gen_random_uuid()::text, '-', '');
begin
  delete from directory_requests where status = 'draft' and created_at < now() - interval '2 days';
  if (select count(*) from directory_requests where created_at > now() - interval '1 hour') >= 40
     or (select count(*) from directory_requests where created_at > now() - interval '1 day') >= 150
     or (select count(*) from directory_requests where status in ('draft', 'pending')) >= 500 then
    raise exception 'الطلبات كثيرة الآن. حاول بعد ساعة، أو راسلنا على 0567603375';
  end if;
  insert into directory_requests (id) values (v_id);
  return v_id;
end $$;

-- إرسال البطاقة. تكرار الإرسال بعد انقطاع الإنترنت لا يصنع بطاقة ثانية.
create or replace function public.directory_request_send(p_id text, p_data jsonb, p_files text[], p_consent boolean, p_ref uuid default null)
returns void language plpgsql security definer set search_path = public as $$
declare r directory_requests; f text[] := coalesce(p_files, '{}'); n int; d jsonb; v_phone text; v_lat numeric; v_lng numeric; v_mkt uuid;
begin
  select * into r from directory_requests where id = p_id for update;
  if not found then raise exception 'انتهت صلاحية الصفحة. حدّثها وأعد الإرسال'; end if;
  if r.status <> 'draft' then return; end if;
  if not coalesce(p_consent, false) then raise exception 'الموافقة على النشر مطلوبة'; end if;
  if jsonb_typeof(p_data) is distinct from 'object' then raise exception 'البيانات ناقصة'; end if;
  if char_length(btrim(coalesce(p_data ->> 'name', ''))) not between 2 and 80 then raise exception 'اكتب اسم المحل'; end if;
  if coalesce(p_data ->> 'cat', '') = '' then raise exception 'اختر القسم'; end if;
  if coalesce(p_data ->> 'gov', '') = '' then raise exception 'اختر المحافظة'; end if;
  v_phone := regexp_replace(coalesce(p_data ->> 'phone', ''), '\D', '', 'g');
  if char_length(v_phone) not between 7 and 15 then raise exception 'اكتب رقم جوال صحيحاً'; end if;
  if coalesce(p_data ->> 'plan', '') not in ('free', 'regular', 'full') then raise exception 'اختر نوع الاشتراك'; end if;
  if cardinality(f) > 11 then raise exception 'الحد 11 صورة'; end if;
  if cardinality(f) > 0 then
    select count(distinct o.name) into n from storage.objects o where o.bucket_id = 'merchant-requests' and o.name = any (f) and o.name like p_id || '/%';
    if n <> cardinality(f) then raise exception 'لم تكتمل الصور'; end if;
  end if;
  if coalesce(p_data ->> 'lat', '') ~ '^\d{2}\.\d+$' and coalesce(p_data ->> 'lng', '') ~ '^\d{2}\.\d+$' then
    v_lat := (p_data ->> 'lat')::numeric; v_lng := (p_data ->> 'lng')::numeric;
    if v_lat not between 31.2 and 31.62 or v_lng not between 34.2 and 34.6 then v_lat := null; v_lng := null; end if;
  end if;
  d := jsonb_strip_nulls(jsonb_build_object(
    'name', btrim(p_data ->> 'name'), 'cat', left(p_data ->> 'cat', 60), 'sub', nullif(left(btrim(p_data ->> 'sub'), 60), ''),
    'gov', left(p_data ->> 'gov', 40), 'area', nullif(left(btrim(p_data ->> 'area'), 40), ''), 'street', nullif(left(btrim(p_data ->> 'street'), 120), ''),
    'phone', v_phone, 'hours', nullif(left(btrim(p_data ->> 'hours'), 100), ''), 'lat', v_lat, 'lng', v_lng,
    'facebook', nullif(left(btrim(p_data ->> 'facebook'), 300), ''), 'instagram', nullif(left(btrim(p_data ->> 'instagram'), 300), ''),
    'tiktok', nullif(left(btrim(p_data ->> 'tiktok'), 300), ''), 'note', nullif(left(btrim(p_data ->> 'note'), 500), ''), 'plan', p_data ->> 'plan'));
  -- المسوق صاحب الرابط يُسجَّل فقط إن كان من موظفي الدليل
  select p.id into v_mkt from profiles p left join staff_roles s on s.profile_id = p.id
   where p.id = p_ref and (p.role in ('ADMIN', 'STAFF', 'TEAM') or s.profile_id is not null)
     and (public.staff_level(p.id) <= 3 or coalesce(s.all_sites, false) or 'gaza-directory' = any (coalesce(s.sites, '{}')));
  update directory_requests set status = 'pending', data = d, files = f, marketer = v_mkt, consent_at = now(), sent_at = now() where id = p_id;
end $$;

revoke execute on function public.directory_request_start(), public.directory_request_send(text, jsonb, text[], boolean, uuid), public.directory_request_file_ok(text) from public;
grant execute on function public.directory_request_start(), public.directory_request_send(text, jsonb, text[], boolean, uuid), public.directory_request_file_ok(text) to anon, authenticated;

commit;
notify pgrst, 'reload schema';

-- النتيجة
select (select count(*) from pg_policies where tablename = 'directory_requests' or policyname like 'merchant requests:%') as "صلاحيات (يجب 5)",
       (select not public from storage.buckets where id = 'merchant-requests') as "المخزن مغلق (يجب true)",
       (select count(*) from public.directory_requests where status = 'pending') as "بطاقات تنتظر الإدخال";
