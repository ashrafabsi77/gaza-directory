-- =====================================================================
--  تحديث 026: ربط «صناعات يدوية قطاع غزة» (gazamade) وتصحيح الصيدليات في «عيادات غزة» (clinics)
--  • gazamade: كل قسم يُربط بقسمه في الدليل. محلاته تدخل الدليل مجاناً بعلامة «مثال 2»، وهي للاستقبال فقط:
--    محلات الدليل لا تُرسل إلى هذا الموقع (محلاته منتجات سيدات الأعمال المسجّلات فيه).
--  • clinics: كانت الصيدليات مربوطة بـ«عيادات أطباء»؛ تُربط بـ«صيدليات»، وتنتقل محلات الدليل في «صيدليات» إلى الموقع،
--    وتُصحَّح الصيدليات المنقولة سابقاً إلى قسمها الفرعي الصحيح.
--  • أفراح غزة (ronaq) يبقى ربطه كما هو.
--  يُشغَّل بعد 020 … 025. آمن لإعادة التشغيل.
-- =====================================================================

-- ---------- gazamade ----------
insert into public.directory_platform_map (dir_cat, dir_sub, category_id, to_platform)
select m.cat, m.sub, c.id, false
from (values
  ('حلويات وكيك', 'food', 'حلويات وكيك'),
  ('معجنات ومخبوزات', 'food', 'مخابز'),
  ('أكل بيتي وطبخ حسب الطلب', 'food', 'مطابخ منزلية'),
  ('مونة: مخللات ومربيات وتوابل', 'market', 'مواد غذائية منزلية'),
  ('قهوة وأعشاب', 'market', 'توابل وبهارات'),
  ('تطريز فلسطيني وتراث', 'fashion', 'خياطة وتفصيل'),
  ('خياطة وتفصيل', 'fashion', 'خياطة وتفصيل'),
  ('كروشيه وحياكة', 'fashion', 'خياطة وتفصيل'),
  ('ملابس وأزياء', 'fashion', 'ملابس نسائية'),
  ('ملابس وألعاب أطفال', 'fashion', 'ملابس أطفال'),
  ('إكسسوارات وحلي يدوية', 'fashion', 'إكسسوارات وموضة'),
  ('هدايا وتغليف وتنسيق', 'wed', 'هدايا وبالونات وديكور'),
  ('صابون ومستحضرات طبيعية', 'beauty', 'منتجات العناية بالبشرة'),
  ('عطور وبخور', 'beauty', 'عطور'),
  ('ديكور وشموع', 'home', 'أدوات ديكور'),
  ('رسم وفنون', 'home', 'أدوات ديكور'),
  ('تنظيم مناسبات وضيافة', 'wed', 'ضيافة وتقديم'),
  ('دورات وتدريب', 'edu', 'دورات مهنية'),
  ('تصميم وتسويق إلكتروني', 'office', 'تسويق رقمي'),
  ('كوافيرات', 'wed', 'كوافير عرائس'),
  ('مكياج وتجميل', 'wed', 'كوافير عرائس'),
  ('حناء ونقش', 'wed', 'كوافير عرائس'),
  ('تحفيف وتجهيز عرائس', 'wed', 'كوافير عرائس'),
  ('بدل عرائس', 'wed', 'بدل أفراح'),
  ('فساتين زفاف وسهرة', 'wed', 'فساتين زفاف'),
  ('معارض تجهيز عرائس', 'wed', 'فساتين زفاف'),
  ('الذهب الصيني', 'wed', 'هدايا وبالونات وديكور'),
  ('ورود وزينة', 'wed', 'هدايا وبالونات وديكور'),
  ('كوشات وديكور', 'wed', 'هدايا وبالونات وديكور'),
  ('أحذية', 'fashion', 'أحذية'),
  ('هدايا وتوزيعات', 'wed', 'هدايا وبالونات وديكور'),
  ('مصممو أزياء', 'fashion', 'خياطة وتفصيل'),
  ('تجهيز بيت الزوجية', 'home', 'أثاث منزلي'),
  ('جلسات تصوير', 'wed', 'تصوير مناسبات'),
  ('أزياء الأم والطفل', 'fashion', 'ملابس أطفال')
) as m(cat_name, cat, sub)
join public.categories c on c.site = 'gazamade' and c.name = m.cat_name
on conflict (category_id) do update set dir_cat = excluded.dir_cat, dir_sub = excluded.dir_sub, to_platform = false;

-- ---------- clinics: الصيدليات ----------
insert into public.directory_platform_map (dir_cat, dir_sub, category_id, to_platform)
select 'health', 'صيدليات', c.id, true
from public.categories c where c.site = 'clinics' and c.name = 'صيدليات'
on conflict (category_id) do update set dir_cat = 'health', dir_sub = 'صيدليات', to_platform = true;

-- الصيدليات التي انتقلت إلى الدليل سابقاً تحت «عيادات أطباء» ← «صيدليات»
update public.directory_businesses b set sub = 'صيدليات'
from public.vendors v join public.categories c on c.id = v.category_id
where b.vendor_id = v.id and c.site = 'clinics' and c.name = 'صيدليات'
  and b.cat = 'health' and b.sub is distinct from 'صيدليات';

-- ---------- دخول المحلات الحالية ----------
-- 1) محلات gazamade الحقيقية ← الدليل
update public.vendors set name = name where site = 'gazamade' and not is_sample;
-- 2) محلات الدليل الحقيقية في «صيدليات» ← موقع عيادات غزة (تحت التجهيز)
update public.directory_businesses set updated_at = now()
where cat = 'health' and sub = 'صيدليات' and vendor_id is null and not sample and not hidden;

notify pgrst, 'reload schema';
