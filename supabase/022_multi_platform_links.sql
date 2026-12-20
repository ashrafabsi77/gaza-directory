-- =====================================================================
--  تحديث 022: المحل الواحد في أكثر من منصة
--  • directory_vendor_links: ربط محل الدليل بمحلاته في المنصات الإضافية
--    (المنصة الأولى تبقى في directory_businesses.vendor_id كما في 020).
--  • إذا كان القسم الفرعي مرسَلاً إلى أكثر من منصة (map_platform_category(..., true) لأكثر من منصة)
--    يُنشأ للمحل محل في كل منصة، تحت التجهيز، ويحمل «مثال 2» في المنصة.
--  • تعديل بيانات المحل (الاسم، العنوان، الجوال، الساعات، الروابط، الصور) في الدليل ينتقل لكل المنصات،
--    والتعديل في أي منصة إضافية ينتقل إلى الدليل (ومنه إلى بقية المنصات عند أول تعديل في الدليل).
--  • حذف محل من منصة لا يحذف محل الدليل، ولا يُنشأ له محل جديد في تلك المنصة تلقائياً.
--  • إضافة منصة جديدة لقسم فرعي تدفع محلات الدليل الموجودة في ذلك القسم إليها.
--  يُشغَّل مرة واحدة في Supabase SQL Editor، بعد 020 و021. آمن لإعادة التشغيل.
-- =====================================================================

create table if not exists public.directory_vendor_links (
  id          bigserial primary key,
  business_id text not null references public.directory_businesses (id) on delete cascade,
  site        text not null,
  vendor_id   uuid references public.vendors (id) on delete set null,   -- null = فُكّ الربط عمداً
  created_at  timestamptz not null default now(),
  unique (business_id, site)
);
create unique index if not exists directory_vendor_links_vendor_uq on public.directory_vendor_links (vendor_id) where vendor_id is not null;
alter table public.directory_vendor_links enable row level security;
drop policy if exists "directory links: managers" on public.directory_vendor_links;
create policy "directory links: managers" on public.directory_vendor_links for all
  using (public.can_site('gaza-directory', true)) with check (public.can_site('gaza-directory', true));

-- نقل تعديل محل منصة إضافية إلى الدليل (البيانات المشتركة فقط)
create or replace function public._extra_vendor_to_directory(v vendors)
returns void language plpgsql security definer set search_path = public as $$
declare b_id text; v_sl jsonb; v_imgs text[]; v_gov text;
begin
  select l.business_id into b_id from directory_vendor_links l where l.vendor_id = v.id;
  if b_id is null or v.is_sample then return; end if;
  v_gov := public._gov_to_directory(v.governorate);
  v_sl := coalesce(v.social_links, '{}'::jsonb);
  v_imgs := public._vendor_images(v.media_urls, v.site);
  perform set_config('beonline.sync', 'on', true);
  perform set_config('ronaq.bypass', 'on', true);
  update directory_businesses b set
    name      = coalesce(nullif(trim(v.name), ''), b.name),
    gov       = coalesce(v_gov, b.gov),
    street    = coalesce(nullif(trim(v.address), ''), b.street),
    phone     = coalesce(public._local_phone(v_sl->>'whatsapp'), b.phone),
    hours     = coalesce(nullif(v.features->>'working_hours', ''), b.hours),
    lat       = coalesce(v.lat, b.lat),
    lng       = coalesce(v.lng, b.lng),
    facebook  = coalesce(nullif(v_sl->>'facebook', ''), b.facebook),
    instagram = coalesce(nullif(v_sl->>'instagram', ''), b.instagram),
    tiktok    = coalesce(nullif(v_sl->>'tiktok', ''), b.tiktok),
    telegram  = coalesce(nullif(v_sl->>'telegram', ''), b.telegram),
    updated_at = now()
  where b.id = b_id;
  if coalesce(array_length(v_imgs, 1), 0) > 0 then
    insert into directory_photos (business_id, url, extra)
    values (b_id, v_imgs[1], coalesce(v_imgs[2:11], '{}'))
    on conflict (business_id) do nothing;
  end if;
  perform set_config('beonline.sync', 'off', true);
  perform set_config('ronaq.bypass', 'off', true);
end $$;
revoke execute on function public._extra_vendor_to_directory(vendors) from public, anon, authenticated;

-- من الدليل إلى المنصات الإضافية
create or replace function public.directory_to_extra_platforms()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  b directory_businesses; r record; l directory_vendor_links; v_primary_site text;
  v_gov governorate; v_addr text; v_vendor uuid; v_taken boolean; v_imgs text[];
begin
  if public._sync_on() then return null; end if;
  select * into b from directory_businesses where id = new.id;
  if not found or b.hidden or b.sample then return null; end if;
  v_gov := public._gov_to_platform(b.gov);
  if v_gov is null then return null; end if;
  select v.site into v_primary_site from vendors v where v.id = b.vendor_id;
  v_addr := nullif(concat_ws('، ', nullif(trim(b.street), ''), nullif(trim(b.area), '')), '');
  v_imgs := coalesce((select array_remove(array[p.url] || p.extra, null) from directory_photos p where p.business_id = b.id), '{}');

  perform set_config('beonline.sync', 'on', true);
  perform set_config('ronaq.bypass', 'on', true);

  for r in
    select distinct on (c.site) m.category_id, c.site
    from directory_platform_map m join categories c on c.id = m.category_id
    where m.dir_cat = b.cat and m.to_platform and (m.dir_sub is null or m.dir_sub = b.sub)
      and c.site is distinct from v_primary_site
    order by c.site, (m.dir_sub is null), m.id
  loop
    select * into l from directory_vendor_links x where x.business_id = b.id and x.site = r.site;
    if found then
      if l.vendor_id is null then continue; end if;      -- فُكّ الربط عمداً
      update vendors v set
        name         = coalesce(nullif(trim(b.name), ''), v.name),
        governorate  = coalesce(v_gov, v.governorate),
        address      = coalesce(v_addr, v.address),
        lat          = coalesce(b.lat, v.lat),
        lng          = coalesce(b.lng, v.lng),
        social_links = coalesce(v.social_links, '{}'::jsonb) || jsonb_strip_nulls(jsonb_build_object(
                         'facebook', nullif(trim(b.facebook), ''), 'instagram', nullif(trim(b.instagram), ''),
                         'tiktok', nullif(trim(b.tiktok), ''), 'telegram', nullif(trim(b.telegram), ''),
                         'whatsapp', public._local_phone(b.phone))),
        features     = case when nullif(trim(b.hours), '') is null then v.features
                            else v.features || jsonb_build_object('working_hours', trim(b.hours)) end
      where v.id = l.vendor_id;
      continue;
    end if;

    -- محل بالاسم والمحافظة نفسيهما في تلك المنصة يُربط ولا يُكرَّر
    select v.id,
           exists (select 1 from directory_businesses d where d.vendor_id = v.id)
           or exists (select 1 from directory_vendor_links k where k.vendor_id = v.id)
      into v_vendor, v_taken
    from vendors v
    where v.site = r.site and not v.is_sample and v.governorate = v_gov
      and lower(regexp_replace(v.name, '\s+', '', 'g')) = lower(regexp_replace(b.name, '\s+', '', 'g'))
    order by 2, v.created_at
    limit 1;
    if v_taken then continue; end if;
    if v_vendor is null then
      insert into vendors (name, category_id, governorate, address, lat, lng, social_links, features,
                           media_urls, is_published, directory_id, import_group)
      values (b.name, r.category_id, v_gov, v_addr, b.lat, b.lng,
              jsonb_strip_nulls(jsonb_build_object(
                'facebook', nullif(trim(b.facebook), ''), 'instagram', nullif(trim(b.instagram), ''),
                'tiktok', nullif(trim(b.tiktok), ''), 'telegram', nullif(trim(b.telegram), ''),
                'whatsapp', public._local_phone(b.phone))),
              jsonb_strip_nulls(jsonb_build_object('price_from', 0, 'packages', '[]'::jsonb, 'highlights', '[]'::jsonb,
                'working_hours', nullif(trim(b.hours), ''))),
              v_imgs, false, b.id, 2)
      returning id into v_vendor;
    else
      update vendors set directory_id = coalesce(directory_id, b.id),
                         import_group = case when import_group is null and owner_id is null then 2 else import_group end
       where id = v_vendor;
    end if;
    insert into directory_vendor_links (business_id, site, vendor_id) values (b.id, r.site, v_vendor)
    on conflict (business_id, site) do nothing;
  end loop;

  perform set_config('beonline.sync', 'off', true);
  perform set_config('ronaq.bypass', 'off', true);
  return null;
end $$;
drop trigger if exists z_directory_businesses_to_extra on public.directory_businesses;
create trigger z_directory_businesses_to_extra after insert or update on public.directory_businesses
  for each row execute function public.directory_to_extra_platforms();

-- صور الدليل ← صور المحل في المنصات الإضافية
create or replace function public.directory_photos_to_extra_platforms()
returns trigger language plpgsql security definer set search_path = public as $$
declare v_imgs text[];
begin
  if public._sync_on() then return null; end if;
  v_imgs := array_remove(array[new.url] || coalesce(new.extra, '{}'), null);
  if coalesce(array_length(v_imgs, 1), 0) = 0 then return null; end if;
  perform set_config('beonline.sync', 'on', true);
  perform set_config('ronaq.bypass', 'on', true);
  update vendors v
     set media_urls = v_imgs || coalesce((select array_agg(u) from unnest(v.media_urls) u where public._is_video(u)), '{}')
   where v.id in (select l.vendor_id from directory_vendor_links l where l.business_id = new.business_id and l.vendor_id is not null);
  perform set_config('beonline.sync', 'off', true);
  perform set_config('ronaq.bypass', 'off', true);
  return null;
end $$;
drop trigger if exists z_directory_photos_to_extra on public.directory_photos;
create trigger z_directory_photos_to_extra after insert or update on public.directory_photos
  for each row execute function public.directory_photos_to_extra_platforms();

revoke execute on function public.directory_to_extra_platforms() from public, anon, authenticated;
revoke execute on function public.directory_photos_to_extra_platforms() from public, anon, authenticated;

-- ---------- من المنصة إلى الدليل (مع استثناء محلات المنصات الإضافية) ----------
create or replace function public.platform_to_directory()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  d directory_businesses; v_cat text; v_sub text; v_id text; v_imgs text[]; v_sl jsonb; v_gov text; v_group int;
begin
  if public._sync_on() or new.is_sample then return null; end if;
  -- محل في منصة إضافية مرتبط بمحل الدليل (022): تنتقل إليه البيانات المشتركة فقط، ولا يُنشأ محل جديد في الدليل
  if exists (select 1 from directory_vendor_links l where l.vendor_id = new.id) then
    perform public._extra_vendor_to_directory(new);
    return null;
  end if;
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

-- ---------- ربط منصة جديدة: تدفع محلات الدليل الموجودة في القسم الفرعي إليها ----------
create or replace function public.map_platform_category(p_category uuid, p_section text, p_sub text, p_send boolean default false)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.can_site('gaza-directory', true) then raise exception 'غير مصرّح' using errcode = '42501'; end if;
  if not exists (select 1 from master_sections where key = p_section) then raise exception 'قسم غير موجود في التصنيف الموحّد'; end if;
  if p_sub is not null and not exists (select 1 from master_subsections where section_key = p_section and name = p_sub) then
    raise exception 'قسم فرعي غير موجود في التصنيف الموحّد';
  end if;
  insert into directory_platform_map (dir_cat, dir_sub, category_id, to_platform)
  values (p_section, p_sub, p_category, coalesce(p_send, false))
  on conflict (category_id) do update set dir_cat = excluded.dir_cat, dir_sub = excluded.dir_sub, to_platform = excluded.to_platform;
  if p_send then
    -- يمرّ كل محل حقيقي ظاهر في هذا القسم على مسارات الإدخال من جديد
    update directory_businesses set updated_at = now()
    where cat = p_section and (p_sub is null or sub = p_sub) and not sample and not hidden;
  end if;
end $$;
grant execute on function public.map_platform_category(uuid, text, text, boolean) to authenticated;

notify pgrst, 'reload schema';
