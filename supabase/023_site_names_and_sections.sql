-- =====================================================================
--  تحديث 023: أسماء المواقع الرسمية (من كشف المواقع) وتوزيع الأقسام الموحّدة عليها
--  • الاسم الظاهر للموقع = الاسم الذي عدّلتَه في الكشف (وإلا الاسم القديم). الاسم التقني (slug) لا يتغير.
--    تغيير اسم موقع لاحقاً: update public.network_sites set name = '...' where slug = '...';
--  • كل موقع موجود (بالرابط أو بالـ slug) يتغير اسمه فقط؛ لا يُمسّ شيء آخر منه.
--  • كل موقع غير موجود في الجدول يُضاف «غير مفعّل» (is_active = false) فلا يظهر للزوار حتى تفعّله أنت.
--  • يُعاد توزيع الأقسام الموحّدة (021) على المواقع بأسمائها التقنية الحقيقية.
--  • اسم المنصة على روابط الدليل يُقرأ من الجدول لكل المواقع (فتغيير الاسم ينتقل للدليل).
--  يُشغَّل مرة واحدة في Supabase SQL Editor، بعد 020 و021 و022. آمن لإعادة التشغيل.
-- =====================================================================

do $$
declare r record; v_n int;
begin
  for r in select * from (values
    ('ronaq', 'أفراح غزة', 'https://ronaq-chi.vercel.app', 'الأفراح والمناسبات', 101),
    ('clinics', 'أطباء وعيادات وصيدليات ومختبرات قطاع غزة', 'https://gaza-clinics.vercel.app', 'العيادات والأطباء والصيدليات', 102),
    ('gaza-made', 'صناعات يدوية قطاع غزة', 'https://gaza-made.vercel.app', 'منتجات سيدات الأعمال المنتِجات', 103),
    ('gaza-food', 'مطاعم ومطابخ قطاع غزة', 'https://gaza-food.vercel.app', 'المطاعم والمطابخ', 104),
    ('be-online-talent', 'مبدعو غزة — Be Online Talent', 'https://be-online-talent.vercel.app', 'خدمات المبدعين: تصميم وبرمجة وتسويق', 105),
    ('be-online-engineering', 'المكاتب الهندسية — Be Online Engineering', 'https://be-online-engineering.vercel.app', 'المكاتب الهندسية', 106),
    ('be-online-logistics', 'الخدمات اللوجستية — Be Online Logistics', 'https://be-online-logistics.vercel.app', 'شحن ونقل وتخزين', 107),
    ('be-online-legal', 'الخدمات القانونية — Be Online Legal', 'https://be-online-legal.vercel.app', 'محامون ومستشارون قانونيون', 108),
    ('be-online-crafts', 'مهنيى وصنايعية قطاع غزة', 'https://be-online-crafts.vercel.app', 'أصحاب المهن وتأجير العِدد', 109),
    ('al-ragheef-al-sakhen', 'الرغيف الساخن — واصل لعندك', 'https://al-ragheef-al-sakhen.vercel.app', 'توزيع الخبز', 110),
    ('gaza-malls', 'مولات وسوبرماركتات قطاع غزة', 'https://gaza-malls.vercel.app', 'مولات وسوبرماركتات ومحلات', 111),
    ('khayrat-gaza', 'خضار وفواكه قطاع غزة', 'https://khayrat-gaza.vercel.app', 'خضار وفواكه', 112),
    ('gaza-edu-centers', 'مراكز غزة التعليمية', 'https://gaza-edu-centers.vercel.app', 'مراكز تعليمية ومدرّسون', 113),
    ('gaza-realty', 'عقارات غزة', 'https://gaza-realty.vercel.app', 'شقق وبيوت وأراضٍ ومحلات', 114),
    ('gaza-homeware', 'الأدوات المنزلية بقطاع غزة', 'https://gaza-homeware.vercel.app', 'أدوات منزلية ومطبخ', 115),
    ('gaza-electro', 'الأجهزة والأدوات الكهربائية بقطاع غزة', 'https://gaza-electro.vercel.app', 'أجهزة كهربائية وطاقة شمسية', 116),
    ('gaza-digital-subs', 'اشتراكات ديجيتال', 'https://gaza-digital-subs.vercel.app', 'اشتراكات برامج وتطبيقات', 117),
    ('gaza-spaces', 'مساحات وكافيهات قطاع غزة', 'https://gaza-spaces.vercel.app', 'مساحات عمل وكوفي شوب', 118),
    ('gaza-consult', 'استشارات ومشاريع لقطاع غزة', 'https://gaza-consult.vercel.app', 'استشارات ودراسات جدوى', 119),
    ('gaza-universities', 'جامعات وكليات قطاع غزة', 'https://gaza-universities.vercel.app', 'جامعات وكليات', 120),
    ('gaza-schools', 'مدارس وروضات قطاع غزة', 'https://gaza-schools.vercel.app', 'مدارس وروضات ونقاط تعليمية', 121),
    ('beonline-academy', 'أكاديمية Be Online', 'https://beonline-academy.vercel.app', 'دورات رقمية', 122),
    ('gaza-water', 'مياه قطاع غزة', 'https://gaza-water.vercel.app', 'محطات التحلية', 123),
    ('gaza-fuel', 'وقود قطاع غزة', 'https://gaza-fuel.vercel.app', 'سولار وبنزين وغاز', 124),
    ('gaza-exchange', 'صرافة وأموال لقطاع غزة', 'https://gaza-exchange.vercel.app', 'محلات الصرافة والحوالات', 125),
    ('gaza-cars', 'سيارات قطاع غزة', 'https://gaza-cars.vercel.app', 'معارض وقطع غيار وصيانة', 126),
    ('gaza-aid-links', 'روابط المساعدات', 'https://gaza-aid-links.vercel.app', 'دليل موثّق لروابط المساعدات', 127),
    ('beonline-delivery', 'Be Online Delivery', 'https://beonline-delivery.vercel.app', 'توصيل طرود وطلبات', 128),
    ('gaza-books-print', 'مكتبات ومطابع قطاع غزة', 'https://gaza-books-print.vercel.app', 'كتب وقرطاسية وطباعة', 129),
    ('gaza-fashion', 'أزياء وملابس قطاع غزة', 'https://gaza-fashion.vercel.app', 'عبايات وملابس وأحذية', 130),
    ('gaza-mobiles', 'عالم الجوالات بقطاع غزة', 'https://gaza-mobiles.vercel.app', 'جوالات وإكسسوارات وصيانة', 131),
    ('gaza-noor', 'هداية - المنصة الإسلامية', 'https://gaza-noor.vercel.app', 'تحفيظ القرآن، مستلزمات المسلم، مواقيت الصلاة، المساجد، الأذكار، الزكاة', 135)
  ) as t(slug, name, url, descr, ord)
  loop
    update public.network_sites set name = r.name
     where slug = r.slug or lower(rtrim(coalesce(url, ''), '/')) = lower(r.url);
    get diagnostics v_n = row_count;
    if v_n = 0 then
      insert into public.network_sites (slug, name, url, description, sort_order, is_active, kind)
      values (r.slug, r.name, r.url, nullif(r.descr, ''), r.ord, false, 'site')
      on conflict (slug) do nothing;
    end if;
  end loop;
end $$;

-- اسم المنصة المعروض في الدليل: من جدول المواقع لكل المواقع (كان أفراح غزة مكتوباً في الكود)
create or replace function public._platform_name(p_site text) returns text language sql stable security definer set search_path = public as $$
  select name from network_sites where slug = p_site
$$;

-- ---------- توزيع الأقسام الموحّدة على المواقع (بدل توزيع 021 التقديري) ----------
delete from public.platform_sections;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'ronaq', 'wed', name, 'live' from public.master_subsections where section_key = 'wed' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('clinics', 'health', 'صيدليات', 'live') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('clinics', 'health', 'صيدليات مناوبة', 'live') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('clinics', 'health', 'مختبرات تحاليل', 'live') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('clinics', 'health', 'عيادات أسنان', 'live') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('clinics', 'health', 'عيادات أطباء', 'live') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('clinics', 'health', 'مراكز علاج طبيعي', 'live') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'gaza-food', 'food', name, 'planned' from public.master_subsections where section_key = 'food' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('be-online-talent', 'office', 'تصميم جرافيك', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('be-online-talent', 'office', 'تسويق رقمي', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('be-online-talent', 'office', 'تصوير وفيديو إعلاني', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('be-online-talent', 'office', 'ترجمة', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('be-online-engineering', 'office', 'مكاتب هندسية', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-consult', 'office', 'استشارات', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-consult', 'office', 'دراسات جدوى', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-consult', 'office', 'مكاتب محاسبة', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('be-online-legal', 'office', 'محامون ومكاتب محاماة', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('be-online-legal', 'office', 'كتّاب عدل', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('be-online-logistics', 'move', 'شركات شحن', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('be-online-logistics', 'move', 'نقل عفش', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('be-online-logistics', 'move', 'شركات تخزين', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('beonline-delivery', 'move', 'توصيل طرود', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('beonline-delivery', 'move', 'توصيل طلبات', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('beonline-delivery', 'move', 'ديلفري', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'be-online-crafts', 'crafts', name, 'planned' from public.master_subsections where section_key = 'crafts' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('be-online-crafts', 'build', 'تأجير عِدد ومعدات', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('al-ragheef-al-sakhen', 'food', 'مخابز', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-malls', 'market', 'سوبرماركت', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-malls', 'market', 'بقالة', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-malls', 'market', 'مواد تموينية بالجملة', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-malls', 'market', 'مواد غذائية منزلية', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('khayrat-gaza', 'market', 'خضار وفواكه', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-edu-centers', 'edu', 'مراكز تقوية وتوجيهي', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-edu-centers', 'edu', 'تعليم لغات', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-edu-centers', 'edu', 'برمجة وكمبيوتر', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-edu-centers', 'edu', 'دورات مهنية', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-edu-centers', 'edu', 'مدارس تعليم السياقة', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-schools', 'edu', 'مدارس خاصة', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-schools', 'edu', 'روضات', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-universities', 'edu', 'جامعات وكليات', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('beonline-academy', 'edu', 'أكاديميات رقمية', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'gaza-realty', 'realty', name, 'planned' from public.master_subsections where section_key = 'realty' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'gaza-homeware', 'home', name, 'planned' from public.master_subsections where section_key = 'home' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'gaza-electro', 'elec', name, 'planned' from public.master_subsections where section_key = 'elec' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'gaza-electro', 'power', name, 'planned' from public.master_subsections where section_key = 'power' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'gaza-digital-subs', 'digital', name, 'planned' from public.master_subsections where section_key = 'digital' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'gaza-spaces', 'spaces', name, 'planned' from public.master_subsections where section_key = 'spaces' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-spaces', 'food', 'كافيهات', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-water', 'fuel', 'مياه تحلية', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-water', 'fuel', 'جالونات مياه', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-water', 'fuel', 'خزانات مياه', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-fuel', 'fuel', 'محطات وقود', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-fuel', 'fuel', 'غاز منزلي', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'gaza-exchange', 'money', name, 'planned' from public.master_subsections where section_key = 'money' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'gaza-cars', 'cars', name, 'planned' from public.master_subsections where section_key = 'cars' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'gaza-books-print', 'books', name, 'planned' from public.master_subsections where section_key = 'books' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'gaza-fashion', 'fashion', name, 'planned' from public.master_subsections where section_key = 'fashion' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'gaza-mobiles', 'mobile', name, 'planned' from public.master_subsections where section_key = 'mobile' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-noor', 'edu', 'مراكز تحفيظ القرآن', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-noor', 'public', 'مساجد ومواقيت الصلاة', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('gaza-aid-links', 'public', 'روابط المساعدات', 'planned') on conflict do nothing;

notify pgrst, 'reload schema';
