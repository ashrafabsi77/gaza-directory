-- =====================================================================
--  تحديث 025: ربط موقع «مطاعم ومطابخ قطاع غزة» (food) بالدليل
--  • كل قسم في الموقع يُربط بقسمه الفرعي الرسمي في الدليل (قسم «مطاعم ومأكولات»).
--  • الأقسام التي تشترك في قسم فرعي واحد: واحد فقط منها هو وجهة الإدخال من الدليل (to_platform):
--      مطاعم ← «مطاعم شرقية وغربية»، مطابخ منزلية ← «أكل بيتي».
--  • محلات الموقع الحقيقية (غير الأمثلة) تدخل الدليل مجاناً بعلامة «مثال 2».
--  • محلات الدليل الحقيقية في أقسام المطاعم تدخل الموقع «تحت التجهيز» (لا يراها الزوار حتى تنشرها).
--  • أقسام الدليل التي لا قسم لها في الموقع (عصائر، مخابز، كافيهات، توصيل طعام) لا تنتقل.
--  يُشغَّل بعد 020 و021 و022 و023 و024. آمن لإعادة التشغيل.
-- =====================================================================

insert into public.directory_platform_map (dir_cat, dir_sub, category_id, to_platform)
select 'food', m.sub, c.id, m.send
from (values
  ('مطابخ المناسبات والولائم', 'مطابخ منزلية',  false),
  ('مشاوي',                    'مشاوي',         true),
  ('شاورما',                   'شاورما',        true),
  ('مقبلات وحمص',              'مطاعم',         false),
  ('مأكولات بحرية',            'مطاعم',         false),
  ('برغر',                     'مطاعم',         false),
  ('بيتزا',                    'بيتزا',         true),
  ('أكل بيتي',                 'مطابخ منزلية',  true),
  ('حلويات',                   'حلويات وكيك',   true),
  ('مطاعم شرقية وغربية',       'مطاعم',         true)
) as m(cat_name, sub, send)
join public.categories c on c.site = 'food' and c.name = m.cat_name
on conflict (category_id) do update
  set dir_cat = excluded.dir_cat, dir_sub = excluded.dir_sub, to_platform = excluded.to_platform;

-- 1) محلات الموقع الحقيقية ← الدليل
update public.vendors set name = name
where site = 'food' and not is_sample;

-- 2) محلات الدليل الحقيقية في أقسام المطاعم ← الموقع (تحت التجهيز)
update public.directory_businesses set updated_at = now()
where cat = 'food' and sub in ('مطاعم', 'مشاوي', 'شاورما', 'بيتزا', 'مطابخ منزلية', 'حلويات وكيك')
  and vendor_id is null and not sample and not hidden;

notify pgrst, 'reload schema';
