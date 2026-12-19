-- =====================================================================
--  تحديث 020: ازدواجية الإدخال بين «دليل قطاع غزة التجاري 2027» والمنصات
--  • أي محل يُدخَل في الدليل وقسمه له منصة (أفراح غزة، عيادات غزة) يدخل المنصة تلقائياً
--    «تحت التجهيز» (لا يراه الزوار حتى ينشره الفريق).
--  • أي محل يُدخَل في منصة يدخل الدليل تلقائياً باشتراك مجاني، ومعه صوره وخريطته وروابطه،
--    وهذه تُحفظ في الدليل لكنها لا تظهر إلا حسب اشتراك المحل في الدليل.
--  • أي تعديل لاحق في البيانات المشتركة ينتقل للجهة الأخرى (آخر تعديل هو المعتمد).
--    الحقل الفارغ لا يمسح ما في الجهة الأخرى.
--  • أمثلة العرض (is_sample في المنصة، و«مثال» غير المرتبط في الدليل) لا تنتقل.
--  • كل محل ينتقل بالربط يحمل «مثال 2» في الطرفين (جاهز للموافقة)، وإزالة العلامة في أي طرف
--    (إلغاء «يظهر عليه مثال» في الدليل، أو إزالة المجموعة في المنصة) تزيلها من الطرف الآخر.
--    لا توضع العلامة على محل مشترك في الدليل، ولا على متجر سجّله صاحبه بنفسه في المنصة.
--  • لكل محل مرتبط: رابط من الدليل إلى صفحته في منصته، ورابط من المنصة إلى مكانه في الدليل.
--  يُشغَّل مرة واحدة في Supabase SQL Editor (نفس مشروع أفراح غزة).
-- =====================================================================

-- ---------- الأعمدة ----------
alter table public.vendors add column if not exists is_published boolean not null default true;
alter table public.vendors add column if not exists published_at timestamptz;
alter table public.vendors add column if not exists directory_id text;
alter table public.directory_businesses add column if not exists sub text;
alter table public.directory_businesses add column if not exists vendor_id uuid;
alter table public.directory_businesses add column if not exists platform_url text;
alter table public.directory_businesses add column if not exists platform_name text;
alter table public.directory_businesses add column if not exists example_group int;
alter table public.vendors add column if not exists import_group int;
alter table public.directory_businesses drop constraint if exists directory_businesses_vendor_fk;
alter table public.directory_businesses add constraint directory_businesses_vendor_fk
  foreign key (vendor_id) references public.vendors (id) on delete set null;
create unique index if not exists directory_businesses_vendor_uq on public.directory_businesses (vendor_id) where vendor_id is not null;

-- ---------- مطابقة الأقسام: قسم الدليل (وقسمه الفرعي) ↔ قسم المنصة ----------
-- كل قسم في المنصة يرجع إلى مكان واحد في الدليل.
-- to_platform: هذا السطر هو الذي يُستعمل لإدخال محل من الدليل إلى المنصة (أول سطر لكل قسم فرعي).
create table if not exists public.directory_platform_map (
  id          bigserial primary key,
  dir_cat     text not null,
  dir_sub     text,
  category_id uuid not null references public.categories (id) on delete cascade,
  to_platform boolean not null default false,
  unique (category_id)
);
alter table public.directory_platform_map enable row level security;
drop policy if exists "directory map: read" on public.directory_platform_map;
create policy "directory map: read" on public.directory_platform_map for select using (true);
drop policy if exists "directory map: managers" on public.directory_platform_map;
create policy "directory map: managers" on public.directory_platform_map for all
  using (public.can_site('gaza-directory', true)) with check (public.can_site('gaza-directory', true));
grant select on public.directory_platform_map to anon, authenticated;
grant insert, update, delete on public.directory_platform_map to authenticated;

-- الأقسام الحالية في أفراح غزة وعيادات غزة (الأقسام الجديدة تُطابَق لاحقاً من الإدارة أو بإعادة تشغيل هذا الجزء).
insert into public.directory_platform_map (dir_cat, dir_sub, category_id)
select m.cat, m.sub, c.id
from public.categories c
cross join lateral (
  select x.cat, x.sub from (values
    (1,  'صال|قاع',                                   'wed',    'قاعات أفراح'),
    (2,  'فستان|فساتين',                              'wed',    'فساتين زفاف'),
    (3,  'بدل',                                       'wed',    'بدل أفراح'),
    (4,  'كوافير|تجميل|ميك|مكياج|حن|سبا',                 'wed',    'كوافير عرائس'),
    (5,  'مطرب|فنان|دي ?جي|صوتيات',                   'wed',    'مطربون'),
    (6,  'دبك|مديح|زف',                               'wed',    'فرق زفة ودبكة'),
    (7,  'باص',                                       'move',   'خدمات مشاوير'),
    (8,  'سيار',                                      'wed',    'تأجير سيارات زفاف'),
    (9,  'تصوير|فيديو|مصور',                          'wed',    'تصوير مناسبات'),
    (10, 'كيك|حلو|حلا',                               'wed',    'كيك مناسبات'),
    (11, 'ضياف|بوفيه|طعام|مطبخ|مطاعم|ولائم|كاترينغ',  'wed',    'ضيافة وتقديم'),
    (12, 'ديكور|بالون|هدايا|توزيعات|ورد|زهور|كوش|خيام|صيوان|إضاءة|مسارح|دعوة|زين|تجهيز', 'wed', 'هدايا وبالونات وديكور'),
    (99, '.',                                         'wed',    null)
  ) as x(ord, re, cat, sub)
  where c.name ~* x.re order by x.ord limit 1
) m
where c.site = 'ronaq'
on conflict (category_id) do nothing;

insert into public.directory_platform_map (dir_cat, dir_sub, category_id)
select 'health',
       case when c.name ~ 'أسنان' then 'عيادات أسنان'
            when c.name ~ 'مختبر|تحاليل' then 'مختبرات تحاليل'
            when c.name ~ 'علاج الطبيعي' then 'مراكز علاج طبيعي'
            else 'عيادات أطباء' end,
       c.id
from public.categories c
where c.site = 'clinics'
on conflict (category_id) do nothing;

-- أول قسم لكل قسم فرعي هو وجهة الإدخال من الدليل («عيادات أطباء» ← الباطنية، ويغيّره الفريق في المنصة إن لزم).
-- فقط أقسام «أفراح ومناسبات» و«صحة» في الدليل تُرسل محلاتها إلى المنصات؛ الباقي يُستقبل فقط.
update public.directory_platform_map m set to_platform = true
where m.id in (
  select distinct on (dm.dir_cat, coalesce(dm.dir_sub, '')) dm.id
  from public.directory_platform_map dm join public.categories c on c.id = dm.category_id
  where dm.dir_sub is not null and dm.dir_cat in ('wed', 'health')
  order by dm.dir_cat, coalesce(dm.dir_sub, ''), (c.name ~ 'الباطنية|كوشات') desc, c.sort_order, dm.id
)
and not exists (
  select 1 from public.directory_platform_map o
  where o.to_platform and o.dir_cat = m.dir_cat and coalesce(o.dir_sub, '') = coalesce(m.dir_sub, '')
);

-- ---------- أدوات مساعدة ----------
create or replace function public._sync_on() returns boolean language sql stable as $$
  select coalesce(current_setting('beonline.sync', true), '') = 'on'
$$;

create or replace function public._gov_to_platform(g text) returns governorate language sql immutable as $$
  select case g when 'north' then 'الشمال' when 'gaza' then 'غزة' when 'mid' then 'الوسطى'
                when 'khy' then 'خان يونس' when 'rafah' then 'رفح' end::governorate
$$;
create or replace function public._gov_to_directory(g governorate) returns text language sql immutable as $$
  select case g::text when 'الشمال' then 'north' when 'غزة' then 'gaza' when 'الوسطى' then 'mid'
                      when 'خان يونس' then 'khy' when 'رفح' then 'rafah' end
$$;

create or replace function public._platform_base(p_site text) returns text language sql stable security definer set search_path = public as $$
  select case p_site when 'ronaq' then 'https://afrah-gaza.vercel.app'
                     else rtrim((select url from network_sites where slug = p_site), '/') end
$$;

create or replace function public._platform_name(p_site text) returns text language sql stable security definer set search_path = public as $$
  select case p_site when 'ronaq' then 'أفراح غزة' else (select name from network_sites where slug = p_site) end
$$;

create or replace function public._is_video(u text) returns boolean language sql immutable as $$
  select u ~* '\.(mp4|webm|mov|m4v)(\?|$)' or u ~* '(youtube\.com|youtu\.be|vimeo\.com)'
$$;

-- صور المنصة بروابط كاملة (بعض صور أفراح غزة محفوظة كمسارات /v/...)
create or replace function public._vendor_images(p_media text[], p_site text) returns text[] language sql stable as $$
  select coalesce(array_agg(case when u like '/%' then public._platform_base(p_site) || u else u end order by n), '{}')
  from unnest(coalesce(p_media, '{}')) with ordinality as t(u, n)
  where u is not null and u <> '' and not public._is_video(u)
    and (u like '/%' or u ~* '^https://')
$$;

-- رقم الجوال بصيغة 05xxxxxxxx من رقم أو رابط واتساب
create or replace function public._local_phone(p text) returns text language sql immutable as $$
  select nullif(regexp_replace(regexp_replace(regexp_replace(coalesce(p, ''), '\D', '', 'g'), '^(00)?97[02]', '0'), '^5', '05'), '')
$$;

-- ---------- من الدليل إلى المنصة ----------
create or replace function public.directory_to_platform()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  v_cat uuid; v_site text; v_vendor uuid; v_taken boolean := false; v_addr text; v_cat_site text; v_group int;
begin
  if public._sync_on() or new.hidden then return null; end if;
  -- فكّ الربط (أو حذف محل المنصة) لا يُنشئ محلاً جديداً في المنصة
  if tg_op = 'UPDATE' and old.vendor_id is not null and new.vendor_id is null then return null; end if;
  if tg_op = 'UPDATE' and new.vendor_id is not null
     and (new.name, new.cat, new.sub, new.gov, new.area, new.street, new.phone, new.hours, new.lat, new.lng,
          new.facebook, new.instagram, new.tiktok, new.telegram, new.vendor_id, new.hidden, new.sample, new.example_group)
         is not distinct from
         (old.name, old.cat, old.sub, old.gov, old.area, old.street, old.phone, old.hours, old.lat, old.lng,
          old.facebook, old.instagram, old.tiktok, old.telegram, old.vendor_id, old.hidden, old.sample, old.example_group)
  then return null; end if;

  perform set_config('beonline.sync', 'on', true);
  perform set_config('ronaq.bypass', 'on', true);

  select m.category_id into v_cat from directory_platform_map m
  where m.dir_cat = new.cat and m.to_platform and (m.dir_sub is null or m.dir_sub = new.sub)
  order by (m.dir_sub is null), m.id limit 1;
  v_addr := nullif(concat_ws('، ', nullif(trim(new.street), ''), nullif(trim(new.area), '')), '');

  if new.vendor_id is null then
    -- محل «مثال» غير مرتبط، أو قسم بلا منصة: لا شيء
    if v_cat is null or new.sample or public._gov_to_platform(new.gov) is null then
      perform set_config('beonline.sync', 'off', true); perform set_config('ronaq.bypass', 'off', true);
      return null;
    end if;
    select site into v_site from categories where id = v_cat;
    -- إن كان المحل موجوداً في المنصة بالاسم نفسه والمحافظة نفسها، يُربط به ولا يُكرَّر.
    -- وإن كان ذلك المحل مرتبطاً أصلاً بمحل آخر في الدليل (تكرار داخل الدليل)، لا يُنشأ له محل جديد في المنصة.
    select v.id, exists (select 1 from directory_businesses d where d.vendor_id = v.id)
      into v_vendor, v_taken
    from vendors v
    where v.site = v_site and not v.is_sample and v.governorate = public._gov_to_platform(new.gov)
      and lower(regexp_replace(v.name, '\s+', '', 'g')) = lower(regexp_replace(new.name, '\s+', '', 'g'))
    order by 2, v.created_at
    limit 1;
    if v_taken then
      perform set_config('beonline.sync', 'off', true); perform set_config('ronaq.bypass', 'off', true);
      return null;
    end if;
    if v_vendor is null then
      insert into vendors (name, category_id, governorate, address, lat, lng, social_links, features,
                           media_urls, is_published, directory_id, import_group)
      values (new.name, v_cat, public._gov_to_platform(new.gov), v_addr, new.lat, new.lng,
              jsonb_strip_nulls(jsonb_build_object(
                'facebook', nullif(trim(new.facebook), ''), 'instagram', nullif(trim(new.instagram), ''),
                'tiktok', nullif(trim(new.tiktok), ''), 'telegram', nullif(trim(new.telegram), ''),
                'whatsapp', public._local_phone(new.phone))),
              jsonb_strip_nulls(jsonb_build_object('price_from', 0, 'packages', '[]'::jsonb, 'highlights', '[]'::jsonb,
                'working_hours', nullif(trim(new.hours), ''))),
              coalesce((select array_remove(array[p.url] || p.extra, null) from directory_photos p where p.business_id = new.id), '{}'),
              false, new.id, 2)
      returning id into v_vendor;
      v_group := 2;
    else
      -- محل موجود في المنصة: يبقى على مجموعته، وإن لم تكن له مجموعة ولم يسجّله صاحبه بنفسه يأخذ «مثال 2»
      update vendors set directory_id = new.id,
                         import_group = case when import_group is null and owner_id is null then 2 else import_group end
       where id = v_vendor
      returning import_group into v_group;
    end if;
    update directory_businesses
       set vendor_id = v_vendor, platform_url = public._platform_base(v_site) || '/vendors/' || v_vendor,
           platform_name = public._platform_name(v_site),
           -- «مثال 2» في الدليل أيضاً، إلا للمحل المشترك في الدليل
           sample = case when paid_until is null and v_group is not null then true else sample end,
           example_group = case when paid_until is null then v_group else example_group end
     where id = new.id;
  else
    select site into v_site from vendors where id = new.vendor_id;
    select site into v_cat_site from categories where id = v_cat;
    update vendors v set
      name         = coalesce(nullif(trim(new.name), ''), v.name),
      governorate  = coalesce(public._gov_to_platform(new.gov), v.governorate),
      address      = coalesce(v_addr, v.address),
      lat          = coalesce(new.lat, v.lat),
      lng          = coalesce(new.lng, v.lng),
      social_links = coalesce(v.social_links, '{}'::jsonb) || jsonb_strip_nulls(jsonb_build_object(
                       'facebook', nullif(trim(new.facebook), ''), 'instagram', nullif(trim(new.instagram), ''),
                       'tiktok', nullif(trim(new.tiktok), ''), 'telegram', nullif(trim(new.telegram), ''),
                       'whatsapp', public._local_phone(new.phone))),
      features     = case when nullif(trim(new.hours), '') is null then v.features
                          else v.features || jsonb_build_object('working_hours', trim(new.hours)) end,
      -- تغيير القسم في الدليل يغيّر قسم المنصة فقط إن كان القسم الجديد على المنصة نفسها
      category_id  = case when v_cat is not null and v_cat_site = v_site
                           and (new.cat, new.sub) is distinct from (old.cat, old.sub) then v_cat else v.category_id end,
      -- الموافقة: إلغاء «مثال» في الدليل يزيل المجموعة من المنصة؛ وتغيير رقم المجموعة ينتقل كما هو
      import_group = case when tg_op = 'UPDATE' and old.sample and not new.sample then null
                          when tg_op = 'UPDATE' and new.example_group is distinct from old.example_group then new.example_group
                          else v.import_group end,
      directory_id = new.id
    where v.id = new.vendor_id;
    if tg_op = 'UPDATE' and old.sample and not new.sample and new.example_group is not null then
      update directory_businesses set example_group = null where id = new.id;
    end if;
  end if;

  perform set_config('beonline.sync', 'off', true);
  perform set_config('ronaq.bypass', 'off', true);
  return null;
end $$;
drop trigger if exists directory_businesses_to_platform on public.directory_businesses;
create trigger directory_businesses_to_platform after insert or update on public.directory_businesses
  for each row execute function public.directory_to_platform();

-- صور الدليل (القلم الذهبي) → صور المحل في المنصة، مع إبقاء فيديوهات المنصة
create or replace function public.directory_photos_to_platform()
returns trigger language plpgsql security definer set search_path = public as $$
declare v_vendor uuid; v_imgs text[];
begin
  if public._sync_on() then return null; end if;
  select vendor_id into v_vendor from directory_businesses where id = new.business_id;
  if v_vendor is null then return null; end if;
  v_imgs := array_remove(array[new.url] || coalesce(new.extra, '{}'), null);
  if coalesce(array_length(v_imgs, 1), 0) = 0 then return null; end if;
  perform set_config('beonline.sync', 'on', true);
  perform set_config('ronaq.bypass', 'on', true);
  update vendors v
     set media_urls = v_imgs || coalesce((select array_agg(u) from unnest(v.media_urls) u where public._is_video(u)), '{}')
   where v.id = v_vendor;
  perform set_config('beonline.sync', 'off', true);
  perform set_config('ronaq.bypass', 'off', true);
  return null;
end $$;
drop trigger if exists directory_photos_to_platform on public.directory_photos;
create trigger directory_photos_to_platform after insert or update on public.directory_photos
  for each row execute function public.directory_photos_to_platform();

-- ---------- من المنصة إلى الدليل ----------
create or replace function public.platform_to_directory()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  d directory_businesses; v_cat text; v_sub text; v_id text; v_imgs text[]; v_sl jsonb; v_gov text; v_group int;
begin
  if public._sync_on() or new.is_sample then return null; end if;
  if tg_op = 'UPDATE'
     and (new.name, new.category_id, new.governorate, new.address, new.lat, new.lng, new.social_links,
          new.features->>'working_hours', new.media_urls, new.import_group)
         is not distinct from
         (old.name, old.category_id, old.governorate, old.address, old.lat, old.lng, old.social_links,
          old.features->>'working_hours', old.media_urls, old.import_group)
     and exists (select 1 from directory_businesses where vendor_id = new.id)
  then return null; end if;

  v_gov := public._gov_to_directory(new.governorate);
  if v_gov is null then return null; end if;
  select m.dir_cat, m.dir_sub into v_cat, v_sub from directory_platform_map m where m.category_id = new.category_id;
  if v_cat is null then
    v_cat := case new.site when 'ronaq' then 'wed' when 'clinics' then 'health' end;
    v_sub := case new.site when 'clinics' then 'عيادات أطباء' end;
  end if;
  if v_cat is null then return null; end if;   -- منصة ليس لها مكان في الدليل بعد

  v_sl := coalesce(new.social_links, '{}'::jsonb);
  v_imgs := public._vendor_images(new.media_urls, new.site);

  perform set_config('beonline.sync', 'on', true);
  perform set_config('ronaq.bypass', 'on', true);

  select * into d from directory_businesses where vendor_id = new.id;
  if not found then
    v_id := case new.site when 'ronaq' then 'af-' else new.site || '-' end || new.id;
    -- يدخل الدليل مجاناً بعلامة «مثال 2» (أو مجموعته في المنصة إن كانت له) حتى يوافق صاحبه ويعتمده الفريق
    v_group := coalesce(new.import_group, 2);
    insert into directory_businesses (id, name, cat, sub, gov, street, phone, hours, lat, lng,
                                      facebook, instagram, tiktok, telegram, sample, plan, paid_until,
                                      vendor_id, platform_url, platform_name, example_group)
    values (v_id, new.name, v_cat, v_sub, v_gov, nullif(trim(new.address), ''),
            public._local_phone(v_sl->>'whatsapp'), nullif(new.features->>'working_hours', ''), new.lat, new.lng,
            v_sl->>'facebook', v_sl->>'instagram', v_sl->>'tiktok', v_sl->>'telegram', true, 'regular', null,
            new.id, public._platform_base(new.site) || '/vendors/' || new.id,
            public._platform_name(new.site), v_group)
    on conflict (id) do update set vendor_id = excluded.vendor_id, platform_url = excluded.platform_url,
                                   platform_name = excluded.platform_name,
                                   sample = true, example_group = excluded.example_group;
    -- الصور تُحفظ في الدليل (ولا تمسح صورة وضعها الفريق بالقلم الذهبي)
    if coalesce(array_length(v_imgs, 1), 0) > 0 then
      insert into directory_photos (business_id, url, extra)
      values (v_id, v_imgs[1], coalesce(v_imgs[2:11], '{}'))
      on conflict (business_id) do nothing;
    end if;
    -- «مثال 2» في المنصة أيضاً، إلا لمتجر سجّله صاحبه بنفسه
    update vendors set directory_id = v_id,
                       import_group = case when import_group is null and owner_id is null then 2 else import_group end
     where id = new.id;
  else
    update directory_businesses b set
      name      = coalesce(nullif(trim(new.name), ''), b.name),
      gov       = v_gov,
      cat       = case when tg_op = 'UPDATE' and new.category_id is distinct from old.category_id then v_cat else b.cat end,
      sub       = case when tg_op = 'UPDATE' and new.category_id is distinct from old.category_id then v_sub else b.sub end,
      street    = case when tg_op = 'UPDATE' and new.address is distinct from old.address and nullif(trim(new.address), '') is not null
                       then trim(new.address) else b.street end,
      area      = case when tg_op = 'UPDATE' and new.address is distinct from old.address and nullif(trim(new.address), '') is not null
                       then null else b.area end,
      phone     = coalesce(public._local_phone(v_sl->>'whatsapp'), b.phone),
      hours     = coalesce(nullif(new.features->>'working_hours', ''), b.hours),
      lat       = coalesce(new.lat, b.lat),
      lng       = coalesce(new.lng, b.lng),
      facebook  = coalesce(nullif(v_sl->>'facebook', ''), b.facebook),
      instagram = coalesce(nullif(v_sl->>'instagram', ''), b.instagram),
      tiktok    = coalesce(nullif(v_sl->>'tiktok', ''), b.tiktok),
      telegram  = coalesce(nullif(v_sl->>'telegram', ''), b.telegram),
      platform_url  = public._platform_base(new.site) || '/vendors/' || new.id,
      platform_name = public._platform_name(new.site),
      -- الموافقة في المنصة (إزالة المجموعة) تزيل «مثال» من الدليل؛ وتغيير رقمها ينتقل كما هو
      example_group = case when tg_op = 'UPDATE' and new.import_group is distinct from old.import_group then new.import_group else b.example_group end,
      sample    = case when tg_op = 'UPDATE' and new.import_group is distinct from old.import_group
                       then (new.import_group is not null and b.paid_until is null) else b.sample end,
      updated_at = now()
    where b.id = d.id;
    if tg_op = 'UPDATE' and new.media_urls is distinct from old.media_urls and coalesce(array_length(v_imgs, 1), 0) > 0 then
      insert into directory_photos (business_id, url, extra)
      values (d.id, v_imgs[1], coalesce(v_imgs[2:11], '{}'))
      on conflict (business_id) do update set url = excluded.url, extra = excluded.extra, updated_at = now();
    end if;
  end if;

  perform set_config('beonline.sync', 'off', true);
  perform set_config('ronaq.bypass', 'off', true);
  return null;
end $$;
drop trigger if exists vendors_to_directory on public.vendors;
create trigger vendors_to_directory after insert or update on public.vendors
  for each row execute function public.platform_to_directory();

-- حذف محل من المنصة: يبقى في الدليل، ويُزال منه رابط المنصة فقط
create or replace function public.platform_vendor_deleted()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  perform set_config('beonline.sync', 'on', true);
  update directory_businesses set vendor_id = null, platform_url = null, platform_name = null where vendor_id = old.id;
  perform set_config('beonline.sync', 'off', true);
  return old;
end $$;
drop trigger if exists vendors_deleted_unlink_directory on public.vendors;
create trigger vendors_deleted_unlink_directory before delete on public.vendors
  for each row execute function public.platform_vendor_deleted();

-- لا تُستدعى هذه الدوال مباشرة
revoke execute on function public.directory_to_platform() from public, anon, authenticated;
revoke execute on function public.directory_photos_to_platform() from public, anon, authenticated;
revoke execute on function public.platform_to_directory() from public, anon, authenticated;
revoke execute on function public.platform_vendor_deleted() from public, anon, authenticated;

-- ---------- ما ينقله الربط لا يُحسب عملاً لموظف الإدخال في الدليل ----------
-- (سجل عمل الموظفين في الدليل يحسب الإضافة والتعديل والصور؛ النقل التلقائي من المنصات ليس من عمل أحد)
do $$
declare f text; d text;
begin
  foreach f in array array['public.directory_log_business()', 'public.directory_log_photos()'] loop
    if to_regprocedure(f) is null then continue; end if;
    d := pg_get_functiondef(to_regprocedure(f));
    if d like '%beonline.sync%' then continue; end if;
    d := replace(d, 'if auth.uid() is null then return new; end if;',
                    'if auth.uid() is null or public._sync_on() then return new; end if;');
    execute d;
  end loop;
end $$;

-- ---------- إدخال ما هو موجود الآن (مرة واحدة) ----------
-- 1) كل محلات المنصات الحقيقية تدخل الدليل
update public.vendors set name = name where not is_sample;
-- 2) كل محلات الدليل الحقيقية التي لقسمها منصة تدخل المنصة «تحت التجهيز»
update public.directory_businesses set updated_at = now()
where vendor_id is null and not sample and not hidden;
