-- =====================================================================
--  تحديث 021: التصنيف الموحّد للأقسام — مرجع واحد لكل مواقع بي أون لاين والدليل
--  • master_sections / master_subsections: الأقسام والأقسام الفرعية الرسمية (مفاتيح ثابتة).
--    هي نفس أقسام «دليل قطاع غزة التجاري 2027» بعد إزالة التكرار.
--  • platform_sections: أي منصة تعرض أي قسم فرعي. القسم الواحد قد يكون في عدة منصات (وهذا طبيعي).
--  • map_platform_category(): تربط قسماً في منصة بالتصنيف الموحّد، فيعمل الإدخال المزدوج
--    مع الدليل (020) تلقائياً لأي منصة جديدة دون تعديل آلية الربط.
--  • دمج الأقسام الفرعية المكررة في محلات الدليل الحالية.
--  يُشغَّل مرة واحدة في Supabase SQL Editor، وبعد 020. آمن لإعادة التشغيل.
-- =====================================================================

create table if not exists public.master_sections (
  key  text primary key,
  name text not null,
  sort int  not null default 0
);
create table if not exists public.master_subsections (
  section_key text not null references public.master_sections (key) on delete cascade,
  name        text not null,
  sort        int  not null default 0,
  primary key (section_key, name)
);
create table if not exists public.platform_sections (
  id          bigserial primary key,
  site_slug   text not null,
  section_key text not null references public.master_sections (key) on delete cascade,
  sub_name    text,
  status      text not null default 'planned' check (status in ('live','planned'))
);
-- القسم الفرعي الواحد يجوز أن يكون في عدة منصات؛ الممنوع فقط تكرار السطر نفسه لمنصة واحدة
drop index if exists public.platform_sections_uq;
create unique index if not exists platform_sections_uq on public.platform_sections (site_slug, section_key, coalesce(sub_name, ''));
alter table public.master_sections    enable row level security;
alter table public.master_subsections enable row level security;
alter table public.platform_sections  enable row level security;
drop policy if exists "master sections: read" on public.master_sections;
create policy "master sections: read" on public.master_sections for select using (true);
drop policy if exists "master subsections: read" on public.master_subsections;
create policy "master subsections: read" on public.master_subsections for select using (true);
drop policy if exists "platform sections: read" on public.platform_sections;
create policy "platform sections: read" on public.platform_sections for select using (true);
drop policy if exists "master sections: managers" on public.master_sections;
create policy "master sections: managers" on public.master_sections for all
  using (public.can_site('gaza-directory', true)) with check (public.can_site('gaza-directory', true));
drop policy if exists "master subsections: managers" on public.master_subsections;
create policy "master subsections: managers" on public.master_subsections for all
  using (public.can_site('gaza-directory', true)) with check (public.can_site('gaza-directory', true));
drop policy if exists "platform sections: managers" on public.platform_sections;
create policy "platform sections: managers" on public.platform_sections for all
  using (public.can_site('gaza-directory', true)) with check (public.can_site('gaza-directory', true));
grant select on public.master_sections, public.master_subsections, public.platform_sections to anon, authenticated;
grant insert, update, delete on public.master_sections, public.master_subsections, public.platform_sections to authenticated;
grant usage, select on sequence public.platform_sections_id_seq to authenticated;

-- ---------- الأقسام الرسمية ----------
insert into public.master_sections (key, name, sort) values ('food', 'مطاعم ومأكولات', 1) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('market', 'بقالة وسوبرماركت', 2) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('health', 'صحة وصيدليات', 3) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('beauty', 'جمال وعناية', 4) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('fashion', 'ملابس وأزياء', 5) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('wed', 'أفراح ومناسبات', 6) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('mobile', 'جوالات وإلكترونيات', 7) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('elec', 'أجهزة كهربائية', 8) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('home', 'أدوات ومستلزمات منزلية', 9) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('power', 'طاقة وكهرباء', 10) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('build', 'مواد بناء وأدوات', 11) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('crafts', 'حرف وصيانة منزلية', 12) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('cars', 'سيارات', 13) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('move', 'نقل وتوصيل', 14) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('edu', 'تعليم وتدريب', 15) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('office', 'مكاتب وخدمات مهنية', 16) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('realty', 'عقارات', 17) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('money', 'مالية وصرافة', 18) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('telecom', 'اتصالات وإنترنت', 19) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('fuel', 'وقود ومياه وغاز', 20) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('books', 'كتب وقرطاسية وطباعة', 21) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('agri', 'زراعة وحيوانات', 22) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('fun', 'ترفيه ورياضة', 23) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('spaces', 'مساحات عمل وقاعات', 24) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('public', 'خدمات عامة وطوارئ', 25) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.master_sections (key, name, sort) values ('digital', 'خدمات رقمية', 26) on conflict (key) do update set name = excluded.name, sort = excluded.sort;

-- ---------- الأقسام الفرعية الرسمية ----------
insert into public.master_subsections (section_key, name, sort) values ('food', 'مطاعم', 1), ('food', 'مشاوي', 2), ('food', 'شاورما', 3), ('food', 'بيتزا', 4), ('food', 'حلويات وكيك', 5), ('food', 'مخابز', 6), ('food', 'عصائر وعصير طازج', 7), ('food', 'مطابخ منزلية', 8), ('food', 'كافيهات', 9), ('food', 'توصيل طعام', 10)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('market', 'سوبرماركت', 1), ('market', 'بقالة', 2), ('market', 'خضار وفواكه', 3), ('market', 'لحوم ودواجن', 4), ('market', 'أسماك', 5), ('market', 'ألبان وأجبان', 6), ('market', 'توابل وبهارات', 7), ('market', 'مواد تموينية بالجملة', 8), ('market', 'مواد غذائية منزلية', 9)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('health', 'صيدليات', 1), ('health', 'صيدليات مناوبة', 2), ('health', 'مستلزمات طبية', 3), ('health', 'مختبرات تحاليل', 4), ('health', 'بصريات ونظارات', 5), ('health', 'عيادات أسنان', 6), ('health', 'عيادات أطباء', 7), ('health', 'مستلزمات كبار السن', 8), ('health', 'مراكز علاج طبيعي', 9)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('beauty', 'صالونات تجميل نسائية', 1), ('beauty', 'حلاقة رجالية', 2), ('beauty', 'كوزمتكس ومستحضرات تجميل', 3), ('beauty', 'عطور', 4), ('beauty', 'مراكز تجميل ومساج', 5), ('beauty', 'أدوات حلاقة', 6), ('beauty', 'منتجات العناية بالبشرة', 7), ('beauty', 'مستلزمات الشعر', 8)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('fashion', 'ملابس نسائية', 1), ('fashion', 'ملابس رجالية', 2), ('fashion', 'ملابس أطفال', 3), ('fashion', 'عبايات', 4), ('fashion', 'فساتين سهرة', 5), ('fashion', 'أحذية', 6), ('fashion', 'حقائب', 7), ('fashion', 'ملابس رياضية', 8), ('fashion', 'ملابس داخلية', 9), ('fashion', 'خياطة وتفصيل', 10), ('fashion', 'ملابس مستعملة', 11), ('fashion', 'إكسسوارات وموضة', 12)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('wed', 'قاعات أفراح', 1), ('wed', 'كوافير عرائس', 2), ('wed', 'فساتين زفاف', 3), ('wed', 'بدل أفراح', 4), ('wed', 'تصوير مناسبات', 5), ('wed', 'ضيافة وتقديم', 6), ('wed', 'فرق زفة ودبكة', 7), ('wed', 'تأجير سيارات زفاف', 8), ('wed', 'كيك مناسبات', 9), ('wed', 'هدايا وبالونات وديكور', 10), ('wed', 'مطربون', 11)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('mobile', 'جوالات جديدة', 1), ('mobile', 'جوالات مستعملة', 2), ('mobile', 'ملحقات جوال', 3), ('mobile', 'صيانة جوالات', 4), ('mobile', 'لابتوب وكمبيوتر', 5), ('mobile', 'صيانة كمبيوتر', 6), ('mobile', 'شاشات وتلفزيونات', 7), ('mobile', 'كاميرات', 8), ('mobile', 'أجهزة ألعاب وبلايستيشن', 9)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('elec', 'ثلاجات وغسالات', 1), ('elec', 'مكيفات', 2), ('elec', 'أفران وأجهزة مطبخ', 3), ('elec', 'أجهزة منزلية صغيرة', 4), ('elec', 'صيانة أجهزة كهربائية', 5), ('elec', 'مراوح وسخانات', 6)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('home', 'أواني طبخ', 1), ('home', 'أدوات مطبخ', 2), ('home', 'بلاستيكيات', 3), ('home', 'منظفات', 4), ('home', 'أدوات تنظيف', 5), ('home', 'أدوات منزلية عامة', 6), ('home', 'أثاث منزلي', 7), ('home', 'مفروشات وستائر', 8), ('home', 'سجاد وموكيت', 9), ('home', 'أدوات ديكور', 10)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('power', 'طاقة شمسية', 1), ('power', 'بطاريات وإنفرترات', 2), ('power', 'مواد كهربائية', 3), ('power', 'إضاءة ولمبات', 4), ('power', 'مولدات كهرباء', 5), ('power', 'صيانة مولدات', 6)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('build', 'مواد بناء', 1), ('build', 'أدوات كهربائية', 2), ('build', 'أدوات صحية', 3), ('build', 'بلاط ورخام', 4), ('build', 'دهانات', 5), ('build', 'أبواب ونوافذ ألمنيوم', 6), ('build', 'عِدد ومعدات', 7), ('build', 'تأجير عِدد ومعدات', 8)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('crafts', 'سباكة', 1), ('crafts', 'كهرباء منزلية', 2), ('crafts', 'نجارة', 3), ('crafts', 'تكييف وتبريد', 4), ('crafts', 'دهان وديكور', 5), ('crafts', 'تنظيف منازل', 6), ('crafts', 'صيانة عامة', 7), ('crafts', 'مكافحة حشرات', 8), ('crafts', 'تركيب وتصنيع', 9), ('crafts', 'حرف أخرى', 10), ('crafts', 'حدادة', 11)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('cars', 'معارض سيارات', 1), ('cars', 'تأجير سيارات', 2), ('cars', 'قطع غيار', 3), ('cars', 'كراجات صيانة', 4), ('cars', 'إطارات وبطاريات', 5), ('cars', 'غسيل سيارات', 6), ('cars', 'إكسسوارات سيارات', 7), ('cars', 'زيوت وشحم', 8)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('move', 'توصيل طرود', 1), ('move', 'توصيل طلبات', 2), ('move', 'ديلفري', 3), ('move', 'شركات شحن', 4), ('move', 'نقل عفش', 5), ('move', 'مكاتب تاكسيات', 6), ('move', 'خدمات مشاوير', 7), ('move', 'شركات تخزين', 8)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('edu', 'مدارس خاصة', 1), ('edu', 'روضات', 2), ('edu', 'مراكز تقوية وتوجيهي', 3), ('edu', 'تعليم لغات', 4), ('edu', 'برمجة وكمبيوتر', 5), ('edu', 'دورات مهنية', 6), ('edu', 'مراكز تحفيظ القرآن', 7), ('edu', 'مدارس تعليم السياقة', 8), ('edu', 'جامعات وكليات', 9), ('edu', 'أكاديميات رقمية', 10)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('office', 'محامون ومكاتب محاماة', 1), ('office', 'كتّاب عدل', 2), ('office', 'مكاتب محاسبة', 3), ('office', 'استشارات', 4), ('office', 'دراسات جدوى', 5), ('office', 'ترجمة', 6), ('office', 'تصميم جرافيك', 7), ('office', 'تسويق رقمي', 8), ('office', 'تصوير وفيديو إعلاني', 9), ('office', 'مكاتب هندسية', 10), ('office', 'خدمات مكتبية', 11)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('realty', 'شقق للبيع', 1), ('realty', 'شقق للإيجار', 2), ('realty', 'أراضٍ', 3), ('realty', 'محلات تجارية', 4), ('realty', 'مكاتب للإيجار', 5), ('realty', 'مكاتب عقارات', 6)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('money', 'صرافة', 1), ('money', 'حوالات', 2), ('money', 'بنوك وصرافات', 3), ('money', 'محافظ إلكترونية', 4), ('money', 'شركات تأمين', 5)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('telecom', 'شرائح وحزم', 1), ('telecom', 'بطاقات إنترنت', 2), ('telecom', 'راوترات ومقويات', 3), ('telecom', 'صيانة شبكات', 4), ('telecom', 'شحن رصيد', 5), ('telecom', 'نقاط شحن', 6)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('fuel', 'محطات وقود', 1), ('fuel', 'غاز منزلي', 2), ('fuel', 'مياه تحلية', 3), ('fuel', 'جالونات مياه', 4), ('fuel', 'خزانات مياه', 5)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('books', 'مكتبات', 1), ('books', 'قرطاسية', 2), ('books', 'طباعة وتصوير', 3), ('books', 'كروت دعوات', 4), ('books', 'لوحات إعلانية', 5), ('books', 'مستلزمات مدرسية', 6)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('agri', 'مشاتل', 1), ('agri', 'أدوات زراعية', 2), ('agri', 'مستلزمات حيوانات', 3), ('agri', 'عيادات بيطرية', 4)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('fun', 'صالات ألعاب وبلايستيشن', 1), ('fun', 'صالات رياضية', 2), ('fun', 'ملاعب', 3), ('fun', 'أدوات رياضية', 4), ('fun', 'حدائق ومتنزهات', 5)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('spaces', 'مساحات عمل', 1), ('spaces', 'قاعات اجتماعات', 2)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('public', 'مستشفيات', 1), ('public', 'إسعاف', 2), ('public', 'طوارئ', 3), ('public', 'مساجد ومواقيت الصلاة', 4), ('public', 'مراكز خدمة عامة', 5), ('public', 'روابط المساعدات', 6)
  on conflict (section_key, name) do update set sort = excluded.sort;
insert into public.master_subsections (section_key, name, sort) values ('digital', 'اشتراكات برامج وتطبيقات', 1), ('digital', 'بطاقات شحن رقمية', 2), ('digital', 'استضافة ودومينات', 3), ('digital', 'تصميم مواقع', 4), ('digital', 'تطبيقات الأعمال', 5)
  on conflict (section_key, name) do update set sort = excluded.sort;

-- ---------- دمج الأقسام الفرعية المكررة في محلات الدليل ----------
-- (قسم قديم ← قسم جديد). لا يحذف شيئاً: يغيّر اسم القسم الفرعي (وأحياناً القسم) في المحلات فقط.
update public.directory_businesses set cat = 'office', sub = 'محامون ومكاتب محاماة' where cat = 'office' and sub = 'محامون';
update public.directory_businesses set cat = 'office', sub = 'محامون ومكاتب محاماة' where cat = 'office' and sub = 'مكاتب محاماة';
update public.directory_businesses set cat = 'office', sub = 'تصوير وفيديو إعلاني' where cat = 'office' and sub = 'تصوير وفيديو';
update public.directory_businesses set cat = 'build', sub = 'مواد بناء' where cat = 'build' and sub = 'محلات مواد بناء';
update public.directory_businesses set cat = 'crafts', sub = 'حدادة' where cat = 'build' and sub = 'حدادة';
update public.directory_businesses set cat = 'edu', sub = 'دورات مهنية' where cat = 'edu' and sub = 'تعليم وتدريب';
update public.directory_businesses set cat = 'crafts', sub = 'حرف أخرى' where cat = 'crafts' and sub = 'حرف ومهن';
update public.directory_businesses set cat = 'cars', sub = 'كراجات صيانة' where cat = 'cars' and sub = 'خدمات السيارات';
update public.directory_businesses set cat = 'fun', sub = 'صالات ألعاب وبلايستيشن' where cat = 'fun' and sub = 'بلايستيشن';
update public.directory_businesses set cat = 'fun', sub = 'صالات ألعاب وبلايستيشن' where cat = 'fun' and sub = 'صالات ألعاب';
update public.directory_businesses set cat = 'digital', sub = 'بطاقات شحن رقمية' where cat = 'fun' and sub = 'شحن ألعاب';
update public.directory_businesses set cat = 'mobile', sub = 'أجهزة ألعاب وبلايستيشن' where cat = 'mobile' and sub = 'ألعاب وبلايستيشن';
update public.directory_businesses set cat = 'food', sub = 'كافيهات' where cat = 'spaces' and sub = 'كافيهات';
update public.directory_businesses set cat = 'spaces', sub = 'قاعات اجتماعات' where cat = 'spaces' and sub = 'حجز قاعات';
update public.directory_businesses set cat = 'health', sub = 'مستلزمات طبية' where cat = 'health' and sub = 'أجهزة طبية';
update public.directory_businesses set cat = 'home', sub = 'أدوات منزلية عامة' where cat = 'home' and sub = 'عدّة البيت';
update public.directory_businesses set cat = 'fuel', sub = 'محطات وقود' where cat = 'fuel' and sub = 'سولار وبنزين';

-- ---------- أي منصة تعرض أي قسم فرعي (للقسم الواحد أكثر من منصة إن لزم) ----------
-- المنصة المسجَّلة «live» تعمل الآن مع الدليل؛ «planned» تنتظر بناء المنصة وتسجيلها.
delete from public.platform_sections;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'ronaq', 'wed', name, 'live' from public.master_subsections where section_key = 'wed' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('clinics', 'health', 'عيادات أطباء', 'live') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('clinics', 'health', 'عيادات أسنان', 'live') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('clinics', 'health', 'مختبرات تحاليل', 'live') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('clinics', 'health', 'مراكز علاج طبيعي', 'live') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'gaza-food', 'food', name, 'planned' from public.master_subsections where section_key = 'food' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('malls', 'market', 'سوبرماركت', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('malls', 'market', 'بقالة', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('malls', 'market', 'مواد غذائية منزلية', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('malls', 'market', 'مواد تموينية بالجملة', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'malls', 'fashion', name, 'planned' from public.master_subsections where section_key = 'fashion' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'malls', 'mobile', name, 'planned' from public.master_subsections where section_key = 'mobile' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'malls', 'beauty', name, 'planned' from public.master_subsections where section_key = 'beauty' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'malls', 'books', name, 'planned' from public.master_subsections where section_key = 'books' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'malls', 'home', name, 'planned' from public.master_subsections where section_key = 'home' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('produce', 'market', 'خضار وفواكه', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('produce', 'market', 'لحوم ودواجن', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('produce', 'market', 'أسماك', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('produce', 'market', 'ألبان وأجبان', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('produce', 'market', 'توابل وبهارات', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'crafts', 'crafts', name, 'planned' from public.master_subsections where section_key = 'crafts' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('crafts', 'build', 'تأجير عِدد ومعدات', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('legal', 'office', 'محامون ومكاتب محاماة', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('legal', 'office', 'كتّاب عدل', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('engineering', 'office', 'مكاتب هندسية', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('engineering', 'office', 'استشارات', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('engineering', 'office', 'دراسات جدوى', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('talent', 'office', 'تصميم جرافيك', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('talent', 'office', 'تسويق رقمي', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('talent', 'office', 'تصوير وفيديو إعلاني', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('talent', 'office', 'ترجمة', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('education', 'edu', 'مدارس خاصة', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('education', 'edu', 'روضات', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('education', 'edu', 'مراكز تقوية وتوجيهي', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('education', 'edu', 'تعليم لغات', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('education', 'edu', 'برمجة وكمبيوتر', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('education', 'edu', 'دورات مهنية', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('education', 'edu', 'مدارس تعليم السياقة', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('education', 'edu', 'جامعات وكليات', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('education', 'edu', 'أكاديميات رقمية', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('hedaya', 'edu', 'مراكز تحفيظ القرآن', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) values ('hedaya', 'public', 'مساجد ومواقيت الصلاة', 'planned') on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'logistics', 'move', name, 'planned' from public.master_subsections where section_key = 'move' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'apps', 'digital', name, 'planned' from public.master_subsections where section_key = 'digital' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'appliances', 'elec', name, 'planned' from public.master_subsections where section_key = 'elec' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'realty', 'realty', name, 'planned' from public.master_subsections where section_key = 'realty' on conflict do nothing;
insert into public.platform_sections (site_slug, section_key, sub_name, status) select 'telecom', 'telecom', name, 'planned' from public.master_subsections where section_key = 'telecom' on conflict do nothing;

-- ---------- ربط قسم في منصة بالتصنيف الموحّد ----------
-- مثال عند بناء منصة جديدة:
--   select public.map_platform_category('<uuid القسم في المنصة>', 'food', 'مطاعم', true);
-- p_send = true: محلات هذا القسم الفرعي في الدليل تُرسَل إلى هذه المنصة؛ false: تستقبل فقط.
-- ملاحظة: الإرسال الآلي من الدليل (020) ما زال إلى منصة واحدة لكل محل؛ الربط بعدة منصات في آن واحد يحتاج جدول ربط (خطوة لاحقة).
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
end $$;
grant execute on function public.map_platform_category(uuid, text, text, boolean) to authenticated;

notify pgrst, 'reload schema';
