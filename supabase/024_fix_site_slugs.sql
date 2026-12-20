-- =====================================================================
--  تحديث 024: تصحيح الأسماء التقنية (slug) في توزيع الأقسام لتطابق مواقعك الفعلية
--  • 023 اشتقّ الأسماء التقنية من الروابط (مثل gaza-food)، بينما مواقعك مسجّلة بأسماء أقصر (food).
--  • حذف النسخة المكررة gaza-noor التي أضافها 023 (هداية موجودة أصلاً باسم noor)، وضبط اسم noor.
--  • إضافة توزيع ثلاثة مواقع موجودة عندك: ألعاب غزة (games)، سوق الاتصالات (telecom)، متجر التطبيقات (apps).
--  يُشغَّل بعد 023. آمن لإعادة التشغيل.
-- =====================================================================

update public.platform_sections set site_slug = case site_slug
  when 'gaza-food' then 'food'              when 'be-online-talent' then 'talent'
  when 'be-online-engineering' then 'engineering' when 'gaza-consult' then 'consult'
  when 'be-online-legal' then 'legal'       when 'be-online-logistics' then 'logistics'
  when 'beonline-delivery' then 'delivery'  when 'be-online-crafts' then 'crafts'
  when 'al-ragheef-al-sakhen' then 'bread'  when 'gaza-malls' then 'mall'
  when 'khayrat-gaza' then 'veg'            when 'gaza-edu-centers' then 'edu'
  when 'gaza-schools' then 'schools'        when 'gaza-universities' then 'uni'
  when 'beonline-academy' then 'academy'    when 'gaza-realty' then 'realty'
  when 'gaza-homeware' then 'homeware'      when 'gaza-electro' then 'electro'
  when 'gaza-digital-subs' then 'subs'      when 'gaza-spaces' then 'spaces'
  when 'gaza-water' then 'water'            when 'gaza-fuel' then 'fuel'
  when 'gaza-exchange' then 'exchange'      when 'gaza-cars' then 'cars'
  when 'gaza-books-print' then 'books'      when 'gaza-fashion' then 'fashion'
  when 'gaza-mobiles' then 'mobiles'        when 'gaza-noor' then 'noor'
  when 'gaza-aid-links' then 'aid'
  else site_slug end
where site_slug in ('gaza-food','be-online-talent','be-online-engineering','gaza-consult','be-online-legal',
  'be-online-logistics','beonline-delivery','be-online-crafts','al-ragheef-al-sakhen','gaza-malls','khayrat-gaza',
  'gaza-edu-centers','gaza-schools','gaza-universities','beonline-academy','gaza-realty','gaza-homeware','gaza-electro',
  'gaza-digital-subs','gaza-spaces','gaza-water','gaza-fuel','gaza-exchange','gaza-cars','gaza-books-print',
  'gaza-fashion','gaza-mobiles','gaza-noor','gaza-aid-links');

-- هداية: الموقع الأصلي noor (hedaya-gaza). يأخذ الاسم الذي عدّلتَه، وتُحذف النسخة المكررة إن لم يرتبط بها شيء.
update public.network_sites set name = 'هداية - المنصة الإسلامية' where slug = 'noor';
delete from public.network_sites s
 where s.slug = 'gaza-noor'
   and not exists (select 1 from public.site_memberships m where m.site_slug = s.slug)
   and not exists (select 1 from public.categories c where c.site = s.slug)
   and not exists (select 1 from public.vendors v where v.site = s.slug);

-- مواقع موجودة عندك ولم يشملها 023
insert into public.platform_sections (site_slug, section_key, sub_name, status)
select 'telecom', 'telecom', name, 'planned' from public.master_subsections where section_key = 'telecom'
on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values
  ('games', 'fun', 'صالات ألعاب وبلايستيشن', 'planned'),
  ('games', 'mobile', 'أجهزة ألعاب وبلايستيشن', 'planned'),
  ('apps', 'digital', 'تطبيقات الأعمال', 'planned')
on conflict do nothing;

notify pgrst, 'reload schema';
