-- 038: رابط خاص لكل تاجر يرفع منه صور محله، وتبقى الصور مخفية حتى يوافق عليها موظف. آمن للتشغيل أكثر من مرة، ولا يغيّر أي محل أو صورة موجودة.
begin;
create table if not exists public.directory_upload_links (
  token text primary key check (token ~ '^[0-9a-f]{32}$'),
  business_id text not null,
  business_name text not null check (char_length(business_name) between 1 and 200),
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default now() + interval '30 days'
);
create index if not exists directory_upload_links_biz on public.directory_upload_links (business_id, expires_at);
alter table public.directory_upload_links enable row level security;

create table if not exists public.directory_uploads (
  id uuid primary key default gen_random_uuid(),
  token text not null references public.directory_upload_links (token) on delete cascade,
  business_id text not null,
  business_name text not null,
  files text[] not null default '{}',
  phone text, address text, hours text, note text,
  wants_removal boolean not null default false,
  consent_at timestamptz,
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  created_at timestamptz not null default now(),
  reviewed_by uuid, reviewed_at timestamptz
);
create index if not exists directory_uploads_status on public.directory_uploads (status, created_at);
alter table public.directory_uploads enable row level security;

-- الموظف فقط يصنع الروابط ويرى ما وصل. الزائر لا يقرأ أي جدول منهما.
drop policy if exists upload_links_read on public.directory_upload_links;
create policy upload_links_read on public.directory_upload_links for select to authenticated using (public.can_site('gaza-directory'));
drop policy if exists upload_links_add on public.directory_upload_links;
create policy upload_links_add on public.directory_upload_links for insert to authenticated with check (public.can_site('gaza-directory') and created_by = auth.uid());
drop policy if exists uploads_read on public.directory_uploads;
create policy uploads_read on public.directory_uploads for select to authenticated using (public.can_site('gaza-directory'));
drop policy if exists uploads_review on public.directory_uploads;
create policy uploads_review on public.directory_uploads for update to authenticated
  using (public.can_site('gaza-directory')) with check (public.can_site('gaza-directory') and reviewed_by = auth.uid());
revoke all on public.directory_upload_links, public.directory_uploads from anon, authenticated;
grant select on public.directory_upload_links, public.directory_uploads to authenticated;
grant insert (token, business_id, business_name, created_by) on public.directory_upload_links to authenticated;
grant update (status, reviewed_by, reviewed_at) on public.directory_uploads to authenticated;

-- مخزن مغلق للصور قبل الموافقة: صور JPG فقط، وحتى 3 ميجا للصورة
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('merchant-uploads', 'merchant-uploads', false, 3145728, array['image/jpeg'])
on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

-- يقبل الرفع فقط داخل مجلد رابط سارٍ، وحتى 33 صورة للرابط كله
create or replace function public.directory_upload_ok(p_name text) returns boolean
language sql stable security definer set search_path = public as $$
  select p_name ~ '^[0-9a-f]{32}/[0-9a-z-]{1,40}\.jpg$'
     and exists (select 1 from directory_upload_links l where l.token = split_part(p_name, '/', 1) and l.expires_at > now())
     and (select count(*) from storage.objects o where o.bucket_id = 'merchant-uploads' and o.name like split_part(p_name, '/', 1) || '/%') < 33
$$;
drop policy if exists "merchant uploads: add" on storage.objects;
create policy "merchant uploads: add" on storage.objects for insert to anon, authenticated
  with check (bucket_id = 'merchant-uploads' and public.directory_upload_ok(name));
drop policy if exists "merchant uploads: staff read" on storage.objects;
create policy "merchant uploads: staff read" on storage.objects for select to authenticated
  using (bucket_id = 'merchant-uploads' and public.can_site('gaza-directory'));
drop policy if exists "merchant uploads: staff delete" on storage.objects;
create policy "merchant uploads: staff delete" on storage.objects for delete to authenticated
  using (bucket_id = 'merchant-uploads' and public.can_site('gaza-directory'));

-- صفحة التاجر: تسأل عن اسم المحل، ثم ترسل الطلب
create or replace function public.directory_upload_info(p_token text) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object('name', l.business_name, 'business_id', l.business_id,
    'pending', (select count(*) from directory_uploads u where u.token = l.token and u.status = 'pending'))
  from directory_upload_links l where l.token = p_token and l.expires_at > now()
$$;
create or replace function public.directory_upload_send(p_token text, p_files text[], p_consent boolean,
  p_phone text default null, p_address text default null, p_hours text default null, p_note text default null, p_remove boolean default false) returns void
language plpgsql security definer set search_path = public as $$
declare l directory_upload_links; f text[] := coalesce(p_files, '{}'); n int;
begin
  select * into l from directory_upload_links where token = p_token and expires_at > now() for update;
  if not found then raise exception 'انتهت صلاحية الرابط'; end if;
  if (select count(*) from directory_uploads u where u.token = p_token and u.status = 'pending') >= 3 then raise exception 'وصلتنا طلباتك السابقة وهي قيد المراجعة'; end if;
  if coalesce(p_remove, false) then f := '{}';
  else
    if not coalesce(p_consent, false) then raise exception 'الموافقة على النشر مطلوبة'; end if;
    if cardinality(f) not between 1 and 11 then raise exception 'أرسل من صورة إلى 11 صورة'; end if;
    select count(distinct o.name) into n from storage.objects o where o.bucket_id = 'merchant-uploads' and o.name = any (f) and o.name like p_token || '/%';
    if n <> cardinality(f) then raise exception 'لم تكتمل الصور'; end if;
  end if;
  insert into directory_uploads (token, business_id, business_name, files, phone, address, hours, note, wants_removal, consent_at)
  values (p_token, l.business_id, l.business_name, f, nullif(left(btrim(p_phone), 30), ''), nullif(left(btrim(p_address), 200), ''),
    nullif(left(btrim(p_hours), 100), ''), nullif(left(btrim(p_note), 500), ''), coalesce(p_remove, false), case when coalesce(p_remove, false) then null else now() end);
end $$;
revoke execute on function public.directory_upload_info(text), public.directory_upload_send(text, text[], boolean, text, text, text, text, boolean), public.directory_upload_ok(text) from public;
grant execute on function public.directory_upload_info(text), public.directory_upload_send(text, text[], boolean, text, text, text, text, boolean), public.directory_upload_ok(text) to anon, authenticated;
commit;

-- النتيجة
select (select count(*) from pg_policies where tablename in ('directory_upload_links', 'directory_uploads') or policyname like 'merchant uploads:%') as "صلاحيات (يجب 7)",
       (select not public from storage.buckets where id = 'merchant-uploads') as "المخزن مغلق (يجب true)",
       (select count(*) from public.directory_uploads) as "طلبات وصلت";
