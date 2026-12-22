-- 030: الأقسام الفرعية من الموقع، ودمج قسم «أفراح ومناسبات» المكرر، وتوحيد نهاية كل الاشتراكات على 15/2/2027
-- لا يحذف شيئاً نهائياً: المكرر يُخفى، والتواريخ القديمة تُحفظ في directory_subscriptions_backup.
-- آمن للتشغيل أكثر من مرة.
begin;
-- النقل من هنا لا ينشئ ولا يغيّر محلات في المنصات
select set_config('beonline.sync', 'on', true), set_config('ronaq.bypass', 'on', true);

-- قاعدة «الحذف لمدير الموقع فقط» لا تعرف صاحب الحساب داخل SQL Editor، فتُوقف أثناء هذا الملف فقط وتعود قبل نهايته
alter table public.directory_businesses disable trigger directory_businesses_guard_hide;

-- ---------- 1) القسم المكرر ----------
-- محل القسم المكرر الموجود أصلاً في القسم الأساسي (الاسم والمحافظة والهاتف نفسها) يُخفى، ونسخة القسم الأساسي تبقى.
update public.directory_businesses d set hidden = true, updated_at = now()
where d.cat = 'cmxbkg1c9e2e0' and not d.hidden and d.paid_until is null
  and exists (select 1 from public.directory_businesses k
               where k.cat = 'wed' and not k.hidden and k.gov = d.gov
                 and trim(k.name) = trim(d.name) and coalesce(k.phone, '') = coalesce(d.phone, ''));
-- أي محل آخر فيه (إن أضيف بعد الفحص) ينتقل إلى القسم الأساسي
update public.directory_businesses set cat = 'wed', updated_at = now() where cat = 'cmxbkg1c9e2e0';
update public.directory_ads set cat = 'wed' where cat = 'cmxbkg1c9e2e0';
update public.directory_businesses set sub = 'قاعات أفراح' where id = 'nmxw1il9vkhf3' and sub is null;
update public.directory_categories set hidden = true, updated_at = now() where id = 'cmxbkg1c9e2e0';

-- ---------- 2) «لغسل وتحويل الأموال» ----------
-- يُخفى من الدليل (وهو غير منشور أصلاً في أفراح غزة)
update public.directory_businesses set hidden = true, updated_at = now() where id = 'af-52d8824e-e6c1-405a-98db-bf050fc99ef8';

-- ---------- 3) كل الاشتراكات تنتهي 15/2/2027 ----------
create table if not exists public.directory_subscriptions_backup (
  business_id text primary key, business_name text, paid_until date, plan text, saved_at timestamptz not null default now());
alter table public.directory_subscriptions_backup enable row level security;
revoke all on public.directory_subscriptions_backup from anon, authenticated;
insert into public.directory_subscriptions_backup (business_id, business_name, paid_until, plan)
select id, name, paid_until, plan from public.directory_businesses where paid_until is not null
on conflict (business_id) do nothing;
update public.directory_businesses set paid_until = date '2027-02-15', updated_at = now()
where paid_until is not null and paid_until <> date '2027-02-15';

alter table public.directory_businesses enable trigger directory_businesses_guard_hide;

-- ---------- 4) الأقسام الفرعية تُضاف وتُعدّل من الموقع ----------
-- subs: أسماء الأقسام الفرعية بالترتيب (فارغ = الأسماء المكتوبة في الموقع). sub_alias: الاسم القديم ← الاسم الجديد.
alter table public.directory_categories add column if not exists subs jsonb;
alter table public.directory_categories add column if not exists sub_alias jsonb not null default '{}'::jsonb;

-- إضافة (p_old فارغ)، تغيير اسم، أو حذف (p_new فارغ). تغيير الاسم ينقل محلاته والربط مع المنصات معه.
create or replace function public.directory_edit_sub(p_cat text, p_old text, p_new text, p_base jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare c directory_categories; v_new text := nullif(trim(p_new), ''); v_old text := nullif(p_old, ''); v_subs jsonb; v_alias jsonb;
begin
  if not public.can_site('gaza-directory', true) then raise exception 'الأقسام لمدير الموقع فقط'; end if;
  if v_new is null and v_old is null then raise exception 'اكتب اسم القسم الفرعي'; end if;
  if length(v_new) > 40 then raise exception 'الاسم طويل (40 حرفاً على الأكثر)'; end if;
  insert into directory_categories (id, name, color, sort)
  values (p_cat, p_base->>'name', coalesce(p_base->>'color', '#495057'), coalesce((p_base->>'sort')::int, 100))
  on conflict (id) do nothing;
  select * into c from directory_categories where id = p_cat for update;
  v_subs := coalesce(c.subs, p_base->'subs', '[]'::jsonb); v_alias := c.sub_alias;
  if v_old is not null and not v_subs ? v_old then raise exception 'القسم الفرعي غير موجود. حدّث الصفحة'; end if;
  if v_new is not null and v_new is distinct from v_old and v_subs ? v_new then raise exception 'يوجد قسم فرعي بهذا الاسم'; end if;
  if v_new is not distinct from v_old then return v_subs; end if;

  if v_old is null then
    v_subs := v_subs || to_jsonb(v_new);
  else
    select coalesce(jsonb_agg(case when x = v_old then v_new else x end order by n) filter (where x <> v_old or v_new is not null), '[]'::jsonb)
      into v_subs from jsonb_array_elements_text(v_subs) with ordinality t(x, n);
    select coalesce(jsonb_object_agg(k, case when v = v_old then coalesce(v_new, '') else v end), '{}'::jsonb)
      into v_alias from jsonb_each_text(v_alias) e(k, v);
    v_alias := v_alias || jsonb_build_object(v_old, coalesce(v_new, ''));
    perform set_config('beonline.sync', 'on', true);
    update directory_businesses set sub = v_new where cat = p_cat and sub = v_old;
    perform set_config('beonline.sync', 'off', true);
    if v_new is not null then update directory_platform_map set dir_sub = v_new where dir_cat = p_cat and dir_sub = v_old; end if;
  end if;
  if v_new is not null then v_alias := v_alias - v_new; end if;
  update directory_categories set subs = v_subs, sub_alias = v_alias, updated_at = now() where id = p_cat;
  return v_subs;
end $$;
revoke execute on function public.directory_edit_sub(text, text, text, jsonb) from public, anon;
grant execute on function public.directory_edit_sub(text, text, text, jsonb) to authenticated;

commit;
notify pgrst, 'reload schema';

-- النتيجة
select (select count(*) from public.directory_businesses where cat = 'cmxbkg1c9e2e0' and not hidden) as "باق في القسم المكرر",
       (select count(*) from public.directory_businesses where cat = 'wed' and not hidden) as "محلات أفراح ومناسبات",
       (select count(*) from public.directory_businesses where paid_until = date '2027-02-15') as "اشتراكات حتى 15/2/2027",
       (select count(*) from public.directory_businesses where paid_until <> date '2027-02-15') as "اشتراكات بتاريخ آخر";
