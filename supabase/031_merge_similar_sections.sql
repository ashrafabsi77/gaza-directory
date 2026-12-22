-- 031: دمج الأقسام المتشابهة كأقسام فرعية داخل الأقسام الأساسية، وإضافة قسم فرعي «دراي كلين وغسيل ملابس»
-- لا يحذف محلاً ولا يغيّر اشتراكاً. القسم القديم يُخفى بعد انتقال محلاته. آمن للتشغيل أكثر من مرة.
-- يُشغَّل بعد ملف 030.
begin;
-- النقل من هنا لا ينشئ ولا يغيّر محلات في المنصات
select set_config('beonline.sync', 'on', true), set_config('ronaq.bypass', 'on', true);

-- القسم الفرعي الجديد داخل «حرف وصيانة منزلية»
insert into public.directory_categories (id, name, color, sort, subs)
values ('crafts', 'حرف وصيانة منزلية', '#e67700', 12,
        '["سباكة","كهرباء منزلية","نجارة","تكييف وتبريد","دهان وديكور","تنظيف منازل","صيانة عامة","دراي كلين وغسيل ملابس","مكافحة حشرات","تركيب وتصنيع","حرف أخرى","حدادة"]')
on conflict (id) do update
  set subs = case when directory_categories.subs is null then excluded.subs
                  when directory_categories.subs @> '["دراي كلين وغسيل ملابس"]' then directory_categories.subs
                  else directory_categories.subs || '["دراي كلين وغسيل ملابس"]' end,
      updated_at = now();

-- محلات الدراي كلين أولاً، ثم باقي الأقسام
update public.directory_businesses set cat = 'crafts', sub = 'دراي كلين وغسيل ملابس', updated_at = now()
where cat = 'cmxbkhyx4c8bx' and name ~ '(كلين|غسيل|مغسلة|مصبغة)';

create temp table _m (old_cat text, new_cat text, new_sub text) on commit drop;
insert into _m values
  ('cmxbkhyx4c8bx', 'crafts', 'صيانة عامة'),
  ('cmxbkil0o6x6i', 'move',   'ديلفري'),
  ('cmxbkj45dp1h9', 'move',   'مكاتب تاكسيات'),
  ('cmxbkjtq946ez', 'beauty', 'كوزمتكس ومستحضرات تجميل'),
  ('cmxbkksldtor4', 'power',  'طاقة شمسية'),
  ('cmx994ha9iex9', 'wed',    'بدل أفراح');
update public.directory_businesses b set cat = m.new_cat, sub = m.new_sub, updated_at = now() from _m m where b.cat = m.old_cat;
update public.directory_ads a set cat = m.new_cat from _m m where a.cat = m.old_cat;
update public.directory_categories c set hidden = true, updated_at = now() from _m m where c.id = m.old_cat;
commit;

-- النتيجة
select (select count(*) from public.directory_businesses where cat like 'cmx%' and not hidden) as "باق في الأقسام القديمة",
       (select count(*) from public.directory_businesses where sub = 'دراي كلين وغسيل ملابس' and not hidden) as "دراي كلين",
       (select count(*) from public.directory_businesses where cat = 'move' and sub in ('ديلفري', 'مكاتب تاكسيات') and not hidden) as "ديلفري وتاكسيات",
       (select count(*) from public.directory_categories where id like 'cmx%' and not hidden) as "أقسام قديمة ظاهرة";
