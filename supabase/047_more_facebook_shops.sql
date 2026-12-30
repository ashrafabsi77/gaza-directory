-- 047: دفعة محلات من صفحات فيسبوك العامة (54) بدون صور، عليها «مثال 7» حتى تُراجَع مع أصحابها.
-- ساعات العمل مؤقتة. مدخل البيانات يبقى فارغاً ليُحسب لأول موظف يستكمل بيانات المحل.
-- لا يغيّر أي محل موجود، ويتخطى المتكرر بالاسم أو الهاتف أو الرابط. آمن للتشغيل أكثر من مرة.
begin;
select set_config('beonline.sync', 'on', true);
create temp table _in (id text, name text, cat text, sub text, gov text, area text, street text, phone text, facebook text) on commit drop;
insert into _in values
  ('nfe02dfe4c5ac','سويت بيبي','fashion','ملابس أطفال','rafah','البلد',null,'0597337228','https://www.facebook.com/SweetBaby.pal'),
  ('nfe458152804e','النفار لثلاجات العرض والتجارة العامة','elec',null,'gaza',null,'شارع الثلاثيني','0597073007','https://www.facebook.com/NAFFAR'),
  ('nfead361460db','مالديف غزة','food','مطاعم','gaza',null,null,'0593400034','https://www.facebook.com/Maldivegaza'),
  ('nfe8b4fcd65cd','ستبس ماركت','market','سوبرماركت','gaza',null,null,'082896664','https://www.facebook.com/Steps.Market'),
  ('nfe7f3662b4da','مطعم السامر','food','مطاعم','gaza',null,null,'0566801010','https://www.facebook.com/elsamer.restaurant1950'),
  ('nfefdc1b0113f','مطعم الملك','food','مطاعم','gaza',null,null,null,'https://www.facebook.com/Almalak.restaurant'),
  ('nfeabd15073bd','معرض دبي سنتر','home',null,'mid','النصيرات',null,null,'https://www.facebook.com/dubaicenter0'),
  ('nfeaca28c7d51','سوبر ماركت نائل','market','سوبرماركت','mid','النصيرات',null,'0598149115','https://www.facebook.com/profile.php?id=100063699390597'),
  ('nfe77cc3127b4','جوالات بيروت','mobile','جوالات جديدة','gaza',null,null,'0595600028','https://www.facebook.com/jawwalat.bayrot'),
  ('nfebd8a8192dc','Go Mobile','mobile','جوالات جديدة','gaza',null,null,null,'https://www.facebook.com/GoMobilePS'),
  ('nfea9b8426abe','Waseem Phone','mobile','جوالات جديدة','gaza',null,null,null,'https://www.facebook.com/waseemPhone'),
  ('nfe9a8a1de2b5','Big Bag للشنط والإكسسوارات','fashion','حقائب','gaza','الرمال','شارع أحمد عبد العزيز','0566022900','https://www.facebook.com/pigbagps'),
  ('nfe68b17d464a','سوار الشام للحلويات والمعجنات','food','حلويات وكيك','mid','دير البلح','شارع عكيلة','0595820654','https://www.facebook.com/sawar2018'),
  ('nfe59a81f4b9d','حلويات النجمة الشهيرة','food','حلويات وكيك','gaza',null,'السرايا','0599633070','https://www.facebook.com/nejma.sweet'),
  ('nfe77fd35b226','Sweets Mom','food','حلويات وكيك','gaza',null,null,'0597252776','https://www.facebook.com/SweetsMom'),
  ('nfe9a75870ec0','مخبز القدس الحديث','food','مخابز','north','جباليا',null,null,'https://www.facebook.com/Jerusalem.modern.bakery'),
  ('nfe3d9145b980','مركز الدكتور عماد المجدلاوي لطب الأسنان','health','عيادات أسنان','gaza',null,'مفترق ضبيط','0599854382','https://www.facebook.com/dr.emad.m.center'),
  ('nfea84cfab5c8','عيادة ياقوت لطب الأسنان','health','عيادات أسنان','gaza',null,null,null,'https://www.facebook.com/yaqout.clinic'),
  ('nfeb187790122','مركز كناري لطب أسنان الأطفال','health','عيادات أسنان','gaza',null,'شارع الجلاء','0597111870','https://www.facebook.com/canary.center'),
  ('nfe37ced3762e','جلامور للتجميل','beauty','صالونات تجميل نسائية','gaza','الشجاعية',null,'0592890633','https://www.facebook.com/glamourbeatycenterGaza'),
  ('nfeea919f5a30','صالون موضة','beauty','صالونات تجميل نسائية','mid','البريج','بلوك 8','0595828516','https://www.facebook.com/MODA.SALON1'),
  ('nfe0955c650a9','نور البدر','home',null,'gaza',null,null,null,'https://www.facebook.com/Noor.bader00'),
  ('nfeadcd7424b8','أبو شرار للتجارة العامة','home','أدوات منزلية عامة','mid','النصيرات','الدوار العام، شارع يافا','0599024790','https://www.facebook.com/abusharar2'),
  ('nfe42a45788f3','مركز نفحة للتدريب واللغات','edu','دورات مهنية','gaza',null,'مفترق الجامعة الإسلامية، عمارة ليچو','0594040320','https://www.facebook.com/Nafha.center'),
  ('nfe0bfba9159e','مكتبة آفاق','books','قرطاسية','gaza','تل الهوا','مقابل وزارة التربية والتعليم',null,'https://www.facebook.com/Afaqshop'),
  ('nfe40665b9039','مكتبة ومطبعة سمسم','books','طباعة وتصوير','gaza',null,'دوار أنصار',null,'https://www.facebook.com/mktabet.semsem'),
  ('nfe95aa779c04','مكتبة ومطبعة أفكار','books','طباعة وتصوير','gaza',null,'عسقولة، شارع مدارس الوكالة','0592545412','https://www.facebook.com/print.afkar'),
  ('nfebf6911fd6c','Serenity للعناية والتجميل','beauty','كوزمتكس ومستحضرات تجميل','gaza','الساحة','مقابل شركة جوال','0598282926','https://www.facebook.com/4ladygaza'),
  ('nfee9e68414d2','متجر HER هير','beauty','كوزمتكس ومستحضرات تجميل','gaza',null,'مفترق الاتصالات، مجمع فلوريا',null,'https://www.facebook.com/her.store.gaza'),
  ('nfe24a3bb8a7a','عطور لميس','beauty','عطور','gaza',null,'شارع عمر المختار','0597711205','https://www.facebook.com/p/%D8%B9%D8%B7%D9%88%D8%B1-%D9%84%D9%85%D9%8A%D8%B3-Lamis-Perfumes-100064625298081'),
  ('nfe553f57d159','طيبة للماركات العالمية','beauty','كوزمتكس ومستحضرات تجميل','gaza','الرمال','شارع عمر المختار شرق كاظم','0567772304','https://www.facebook.com/makrteba'),
  ('nfefd03d16bfe','شركة ناشيونال للتجارة','beauty','كوزمتكس ومستحضرات تجميل','gaza',null,null,'0567664545','https://www.facebook.com/national.gaza'),
  ('nfe9513217dbc','Jul Cosmetic','beauty','كوزمتكس ومستحضرات تجميل','gaza',null,null,null,'https://www.facebook.com/julCosmetics'),
  ('nfe240a6b4be9','ورشة حمد لكهرباء السيارات','cars','كراجات صيانة','gaza',null,null,null,'https://www.facebook.com/people/%D9%88%D8%B1%D8%B4%D8%A9-%D8%AD%D9%8E%D9%85%D9%8E%D8%AF-%D9%84%D9%83%D9%87%D8%B1%D8%A8%D8%A2%D8%A1-%D8%A7%D9%84%D8%B3%D9%8A%D8%A7%D8%B1%D8%A7%D8%AA-_-Hamad-Workshop/100063462815607'),
  ('nfef91fa1c97c','Mr.Garage','cars','كراجات صيانة','gaza',null,null,'0599441208','https://www.facebook.com/p/MrGarage-100054359508274'),
  ('nfee962c101ba','مركز راما التعليمي','edu','مراكز تقوية وتوجيهي','gaza',null,'شارع الصحابة','0592680041','https://www.facebook.com/p/%D9%85%D8%B1%D9%83%D8%B2-%D8%B1%D8%A7%D9%85%D8%A7-%D8%A7%D9%84%D8%AA%D8%B9%D9%84%D9%8A%D9%85%D9%8A-100052455679300'),
  ('nfeb83e57bc60','مركز التميز التعليمي','edu','مراكز تقوية وتوجيهي','gaza','الشيخ رضوان','شارع السوق مقابل مدرسة حمامة','0595100175','https://www.facebook.com/tamayoz.center'),
  ('nfe1166bdc8a8','Glamour Training للتدريب','edu','دورات مهنية','gaza','الرمال','شارع الوحدة بجوار مخبز الشنطي','0599904998','https://www.facebook.com/glamourTraining2014'),
  ('nfe8c4e920b6e','معرض بعلوشة للأحذية','fashion','أحذية','gaza','الشيخ رضوان',null,null,'https://www.facebook.com/people/%D9%85%D8%B9%D8%B1%D8%B6-%D8%A8%D8%B9%D9%84%D9%88%D8%B4%D8%A9-%D9%84%D9%84%D8%A3%D8%AD%D8%B0%D9%8A%D8%A9-%D9%81%D8%B1%D8%B9-%D8%A7%D9%84%D8%B4%D9%8A%D8%AE-%D8%B1%D8%B6%D9%88%D8%A7%D9%86/100063811912070'),
  ('nfe38a7ce6b04','Brand shoes','fashion','أحذية','gaza','الشيخ رضوان','مفترق السوق بجانب بيسان',null,'https://www.facebook.com/brand1.shoes1'),
  ('nfe3ba5a0e623','SAMRA Fashion','fashion','ملابس نسائية','gaza','الرمال','شارع أحمد عبد العزيز غرب جوال','0595097666','https://www.facebook.com/SAMRA.Fashion.Gaza'),
  ('nfe7bab87c918','معرض تاج محل للأدوات المنزلية','home','أدوات منزلية عامة','gaza','الشيخ رضوان',null,null,'https://www.facebook.com/p/%D9%85%D8%B9%D8%B1%D8%B6-%D8%AA%D8%A7%D8%AC-%D9%85%D8%AD%D9%84-%D9%84%D9%84%D8%A3%D8%AF%D9%88%D8%A7%D8%AA-%D8%A7%D9%84%D9%85%D9%86%D8%B2%D9%84%D9%8A%D8%A9-100063771244683'),
  ('nfe2dd1c7195c','محلات أبو فايز مقداد للملابس','fashion',null,'gaza','الشيخ رضوان','ميدان الشهداء','0599925136','https://www.facebook.com/100083535094256'),
  ('nfe0a826cc2cf','Zommo Fashion','fashion','ملابس رجالية','gaza','الرمال','مفترق بالميرا، شارع عبد القادر الحسيني','082860334','https://www.facebook.com/zommo.fashion'),
  ('nfe64db30aafc','ريتال ستور','home','أدوات ديكور','north','بيت لاهيا','المشروع، امتداد شارع السوق غرباً','0598077716','https://www.facebook.com/Ritalstore1'),
  ('nfeb3f212c27d','بوتيك فادي','fashion',null,'north','بيت لاهيا','المشروع، امتداد شارع السوق غرباً بجوار صيدلية الخالدين',null,'https://www.facebook.com/fadyclothes'),
  ('nfe22d9399c91','طيبة ماركت TIBA','market','سوبرماركت','rafah','حي الجنينة','مفترق مجدي يونس، شارع مسجد سعد بن معاذ',null,'https://www.facebook.com/TIPAMARKET'),
  ('nfe9b183bfd8b','Sham Space','spaces','مساحات عمل','gaza','الرمال','شارع الشهداء، عمارة ساق الله','0592306637','https://www.facebook.com/sham.space.1'),
  ('nfeb7d6d93eb5','شركة ألفا نت','telecom',null,'gaza',null,'شارع الجلاء، برج وطن',null,'https://www.facebook.com/AlfaNetIT'),
  ('nfe2e7a13f041','معرض عبد الهادي للمستعمل','home','أثاث منزلي','gaza',null,null,'0595866846','https://www.facebook.com/AbdelHediusedfurniture'),
  ('nfeaddca62c02','المختبر التخصصي الطبي','health','مختبرات تحاليل','gaza',null,null,null,'https://www.facebook.com/SpecializedMedicalLabGaza'),
  ('nfe08c2ed77a0','مختبرات جين الطبية','health','مختبرات تحاليل','gaza',null,null,null,'https://www.facebook.com/GENE.MEDICAL.LABS'),
  ('nfe7025253d7f','مركز عمان الاستشاري','health','عيادات أطباء','gaza','الرمال','الجندي المجهول مقابل بنك فلسطين','0593350000','https://www.facebook.com/p/%D9%85%D8%B1%D9%83%D8%B2-%D8%B9%D9%85%D8%A7%D9%86-%D8%A7%D9%84%D8%A7%D8%B3%D8%AA%D8%B4%D8%A7%D8%B1%D9%8A-%D8%BA%D8%B2%D8%A9-Amman-Medical-Center-100090598961534'),
  ('nfee584ffe283','مختبر الخليل الطبي','health','مختبرات تحاليل','gaza',null,'شارع القدس المفتوحة','0599034345','https://www.facebook.com/p/%D9%85%D8%AE%D8%AA%D8%A8%D8%B1-%D8%A7%D9%84%D8%AE%D9%84%D9%8A%D9%84-%D8%A7%D9%84%D8%B7%D8%A8%D9%8A-100057773975357');

create temp table _new on commit drop as
select f.* from _in f
where not exists (
  select 1 from public.directory_businesses b
  where b.id = f.id
     or (f.phone is not null and right(regexp_replace(coalesce(b.phone, ''), '\D', '', 'g'), 8) = right(f.phone, 8))
     or (f.facebook is not null and rtrim(lower(coalesce(b.facebook, '')), '/') = lower(f.facebook))
     or (b.gov = f.gov and not b.hidden and regexp_replace(translate(b.name, 'أإآىة', 'ااايه'), '\s+', ' ', 'g') = regexp_replace(translate(f.name, 'أإآىة', 'ااايه'), '\s+', ' ', 'g')));

insert into public.directory_businesses (id, name, cat, sub, gov, area, street, phone, hours, facebook, sample, example_group, hidden, plan, paid_until)
select id, name, cat, sub, gov, area, street, phone, '9:00 ص – 10:00 م', facebook, true, 7, false, 'full', date '2027-01-15' from _new;

-- سجل الإضافة بدون اسم موظف، حتى يُحسب المحل لمن يستكمله
insert into public.directory_log (staff, business_id, business_name, action)
select null, id, name, 'add' from _new;
commit;

-- النتيجة
select (select count(*) from public.directory_businesses where id like 'nfe%') as "محلات مثال 7",
       54 - (select count(*) from public.directory_businesses where id like 'nfe%') as "تم تخطيها لأنها موجودة";
