-- 048: دفعة ثانية من صفحات فيسبوك العامة (61) بدون صور، عليها «مثال 7» حتى تُراجَع مع أصحابها.
-- ساعات العمل مؤقتة. مدخل البيانات يبقى فارغاً ليُحسب لأول موظف يستكمل بيانات المحل.
-- لا يغيّر أي محل موجود، ويتخطى المتكرر بالاسم أو الهاتف أو الرابط. آمن للتشغيل أكثر من مرة.
begin;
select set_config('beonline.sync', 'on', true);
create temp table _in (id text, name text, cat text, sub text, gov text, area text, street text, phone text, facebook text) on commit drop;
insert into _in values
  ('nff28df7bcd09','مدرسة الإسراء لتعليم قيادة السيارات','edu','مدارس تعليم السياقة','khy',null,'شارع جلال بجانب برج الفرا','0598682008','https://www.facebook.com/alasra2017'),
  ('nff785349a445','مركز العبادلة للأدوات المنزلية والنجف','home','أدوات منزلية عامة','khy',null,'وسط شارع الميكانيكيا مقابل شركة جوال','0595120292','https://www.facebook.com/alabadla.center'),
  ('nff141dc22f49','جود فاشن','fashion',null,'khy',null,'شارع جلال مقابل البنك الإسلامي العربي',null,'https://www.facebook.com/joud.kh.fashion'),
  ('nff12939d727b','مركز مشكاة للبصريات','health','بصريات ونظارات','khy',null,'شارع جلال شرق شركة جوال',null,'https://www.facebook.com/MESHKAaAT'),
  ('nff1d0b6a8388','أزياء عبد الهادي','fashion',null,'khy',null,'شارع جلال بجوار البنك الإسلامي العربي',null,'https://www.facebook.com/abd.elhadi.fashion'),
  ('nffe7a9976c98','بيسان سنتر','mobile','لابتوب وكمبيوتر','khy',null,'البحر، جنوب مفترق النص','0598434360','https://www.facebook.com/BisanCenterGroup'),
  ('nffd29b28f064','الباشا فون','mobile','جوالات جديدة','khy',null,'وسط شارع جلال','0597140000','https://www.facebook.com/elbashaphone1'),
  ('nff657e2e894d','أحذية السقا','fashion','أحذية','khy','المواصي',null,'0595303136','https://www.facebook.com/alsaqashoes'),
  ('nff31a194cb93','انترناشونال شوز','fashion','أحذية','khy',null,'وسط شارع السيقلي',null,'https://www.facebook.com/international.shoes.2015'),
  ('nff5b7638fd00','محمص ومكسرات الدمشقي','market',null,'gaza',null,'جنوب كيرفور مول','0599881647','https://www.facebook.com/demashqinuts'),
  ('nff69eb9f133e','محمص ومكسرات الرمال أبو شمالة','market',null,'gaza','الرمال','مقابل مستشفى الشفاء، أول شارع أبو حصيرة',null,'https://www.facebook.com/AbuShamalanuts'),
  ('nff047c45d7ed','متجر مكسات للهدايا والتغليف','wed','هدايا وبالونات وديكور','gaza','الساحة','بجانب شركة جوال','0599310075','https://www.facebook.com/mixat.mix'),
  ('nff6874f51c22','عالم الجوالات','mobile','جوالات مستعملة','gaza',null,'آخر الجلاء','0595512448','https://www.facebook.com/profile.php?id=100084820783156'),
  ('nffc5836d1ba2','الحداد للمجوهرات','fashion','إكسسوارات وموضة','gaza',null,'المدخل الشرقي لسوق الذهب','082866245','https://www.facebook.com/Alhadad.Jewelry'),
  ('nff6a8668407e','مجوهرات كرم اسحاق','fashion','إكسسوارات وموضة','gaza',null,'سوق الذهب، القيسارية','0599012370','https://www.facebook.com/isaac.jewelry1'),
  ('nff242b3715a3','مجوهرات جهاد يونس','fashion','إكسسوارات وموضة','gaza',null,'سوق الذهب','0592279722','https://www.facebook.com/Jehad.Youn'),
  ('nffb0b050c264','مجوهرات وليد اسحق','fashion','إكسسوارات وموضة','gaza',null,'سوق الذهب','0598280480','https://www.facebook.com/issac.jewellery'),
  ('nff83b9537cec','مجوهرات خيال','fashion','إكسسوارات وموضة','gaza','الرمال','شارع خالد بن الوليد مقابل كاظم','0594244404','https://www.facebook.com/khayal.jewelry.gold'),
  ('nff1026efa2d4','مجوهرات البحرين','fashion','إكسسوارات وموضة','gaza',null,'سوق الذهب','0567344443','https://www.facebook.com/albahrain.jewelry'),
  ('nff7292395c8c','شركة آفاق الدولية للصرافة','money','صرافة','mid','دير البلح','مفترق البركة','0566111530','https://www.facebook.com/afaqafaqint'),
  ('nffc08916330b','فوريو للاتصالات 4U','mobile','لابتوب وكمبيوتر','mid','دير البلح','المعسكر، تقاطع شارع السوق','0597456466','https://www.facebook.com/4yougaza'),
  ('nffc9549c7ff6','شاليه البركة','fun',null,'mid','دير البلح','شارع البركة',null,'https://www.facebook.com/profile.php?id=100063672938029'),
  ('nff2f0c332fc4','Target تارجت دير البلح','market',null,'mid','دير البلح',null,null,'https://www.facebook.com/profile.php?id=100063448826370'),
  ('nff8811a224e6','أصالة موبايل','mobile','جوالات جديدة','mid','النصيرات','شارع المخيم الجديد، عمارة الناصرة 2','0599200838','https://www.facebook.com/asalajw'),
  ('nffa78495e2d9','محلات أبو عماد بوادي للجلابيات','fashion','ملابس رجالية','north','جباليا','المعسكر، السوق القديم','0594374017','https://www.facebook.com/profile.php?id=100066865083484'),
  ('nff8be0081738','ToyBox ألعاب','wed','هدايا وبالونات وديكور','gaza','الرمال','شارع أحمد عبد العزيز، عمارة جوال','082841777','https://www.facebook.com/TOYBOXZAINELDEEN'),
  ('nff86240f5119','مركز الألعاب','books','قرطاسية','gaza','النصر','بالقرب من جامعة القدس المفتوحة',null,'https://www.facebook.com/zaqoutbookshop'),
  ('nffb837fdfd8f','الحسنية للهدايا والألعاب','wed','هدايا وبالونات وديكور','gaza','الرمال','شارع عمر المختار مقابل الجندي المجهول','082846750','https://www.facebook.com/HassaniaForGifts'),
  ('nff294ad2fa61','معرض رؤوف لمستلزمات وألعاب الأطفال','wed','هدايا وبالونات وديكور','gaza','الرمال','شارع فلسطين','0599784154','https://www.facebook.com/suwantoys'),
  ('nffa46334c4a6','كرموش لهدايا الأطفال والألعاب','wed','هدايا وبالونات وديكور','gaza',null,null,null,'https://www.facebook.com/profile.php?id=100063640296897'),
  ('nffbcfbb0153e','مركز حرب للطازج والمجمدات','market','لحوم ودواجن','mid','دير البلح','شارع صلاح الدين','0599920888','https://www.facebook.com/@harb.center'),
  ('nffcd7b91bfea','ملحمة أشرف الجرجاوي','market','لحوم ودواجن','gaza',null,'شارع الجلاء، مول البيك','0594145166','https://www.facebook.com/profile.php?id=100083557898557'),
  ('nff7f05455bc9','كودو للحوم الطازجة والجاهزة','market','لحوم ودواجن','gaza',null,null,'0598252717','https://www.facebook.com/kudu.freshmeat'),
  ('nffab613b1e6e','ستوديو زياد ديجيتال','wed','تصوير مناسبات','gaza',null,null,null,'https://www.facebook.com/ZIAD.STUDIO.HD'),
  ('nff26b12407a9','معرض عروستي لبدل الزفاف','wed','فساتين زفاف','gaza','الشيخ رضوان','الشارع الأول، المفترق الأول',null,'https://www.facebook.com/arostee'),
  ('nff131d5968a0','ستوديو كوداك','wed','تصوير مناسبات','gaza',null,null,'0595170776','https://www.facebook.com/STUDIO.KODAK4K'),
  ('nff00bd1ff1d9','ستوديو أحمد','wed','تصوير مناسبات','gaza',null,null,null,'https://www.facebook.com/st.ahmed.HD'),
  ('nffc0861d0df9','ستوديو المنار','wed','تصوير مناسبات','north',null,'دوار الصفطاوي','0599919701','https://www.facebook.com/almnar.4k'),
  ('nff94ead799a1','مصلح ساق الله وأولاده لقطع الغيار','cars','قطع غيار','gaza',null,'شارع صلاح الدين، مدخل غزة الجنوبي',null,'https://www.facebook.com/profile.php?id=100064152518379'),
  ('nff9abf5c7554','علي أبو حسنين لقطع الغيار والزيوت','cars','قطع غيار','gaza',null,null,null,'https://www.facebook.com/ali.car123'),
  ('nffcf350fa63b','ورشة ومعرض موسى للألمنيوم','build','أبواب ونوافذ ألمنيوم','north','جباليا','المعسكر، حي العلمي، شارع المضخة','0599744835','https://www.facebook.com/Mousa.1.15'),
  ('nffaaa8c641f1','اسليم وأبو صويص للسيراميك','build','أدوات صحية','mid','الزوايدة',null,'0598931819','https://www.facebook.com/Isleem.Suais'),
  ('nff4f500ea002','شركة البريق للمنظفات','home','منظفات','gaza',null,null,'0598466016','https://www.facebook.com/Albareeqgaza'),
  ('nff3d768f9992','Abayati.ps عبايتي','fashion','عبايات','gaza',null,null,'0593670694','https://www.facebook.com/abayati.gaza'),
  ('nff4fb3cb6a10','معرض حور للزي الشرعي','fashion','عبايات','gaza',null,'مفترق السرايا','0598453178','https://www.facebook.com/ho.gaza2021'),
  ('nff0fb5cbc115','سنتر مسايا لبدل الزفاف وفساتين السهرة','wed','فساتين زفاف','mid','دير البلح','البلد، شارع العزايزة','0592578424','https://www.facebook.com/55masya.centre'),
  ('nffd3b74da1cf','شركة الخليل لتكنولوجيا المعلومات','mobile','صيانة كمبيوتر','gaza',null,null,null,'https://www.facebook.com/ALKHALIL.IT'),
  ('nff20b0e06315','مؤسسة بالكوم للكمبيوتر والإنترنت','mobile','صيانة كمبيوتر','gaza',null,null,'082896965','https://www.facebook.com/palcomcompany'),
  ('nff037d057935','مخبز حمادة الخولي','food','مخابز','gaza',null,null,'0599557555','https://www.facebook.com/hamadaalkhoole'),
  ('nff26b687e614','مخبز الشروق البلدي','food','مخابز','khy',null,'جورة العقاد شرق مسجد الخلفاء الراشدين',null,'https://www.facebook.com/profile.php?id=100065062099379'),
  ('nff092d03aeb3','مناقيش الخولي العباس','food','مخابز','gaza',null,'شارع عمر المختار','0599256839','https://www.facebook.com/alkhouil.bakery'),
  ('nff1837e4c56e','صيدلية دير البلح المركزية','health','صيدليات','mid','دير البلح','البلد، مفترق البركة','0598199199','https://www.facebook.com/deir.albalah.Pharmacy'),
  ('nff2de5d72084','صيدلية البخاري','health','صيدليات','mid','دير البلح','شارع البركة',null,'https://www.facebook.com/BukharyPharm'),
  ('nffb604dce0eb','صيدلية السعادة','health','صيدليات','mid','النصيرات','الشارع العام',null,'https://www.facebook.com/ALSADAPHARMACYNOS'),
  ('nfff2859a5c70','صيدلية خانيونس','health','صيدليات','khy',null,null,null,'https://www.facebook.com/khan.pharm'),
  ('nff94209de86b','صيدلية الأقصى فارم','health','صيدليات','mid','دير البلح',null,null,'https://www.facebook.com/alaqspharm'),
  ('nff62fb1ab0dd','صيدلية المدينة تو','health','صيدليات','mid','النصيرات',null,null,'https://www.facebook.com/almadina.pharmacy2'),
  ('nfff7d118cab7','شركة العالمية للصرافة','money','صرافة','gaza','الرمال','بجوار بنك القاهرة عمان','0594603960','https://www.facebook.com/alealamiaexc'),
  ('nff96cb87835d','الإمارات للصرافة والحوالات','money','صرافة','north','جباليا','شارع العودة تقاطع كمال عدوان',null,'https://www.facebook.com/profile.php?id=100070907195071'),
  ('nff18c5b4780f','حرزالله للصرافة','money','صرافة','gaza',null,'مفترق فلسطين','0599848264','https://www.facebook.com/herzallaexchange'),
  ('nff7a27832ff8','حجاج للصرافة','money','صرافة','gaza',null,'شارع الثلاثيني، رمزون الطيران','0597529090','https://www.facebook.com/HajjajExchange');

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
select (select count(*) from public.directory_businesses where id like 'nff%') as "محلات الدفعة 048",
       61 - (select count(*) from public.directory_businesses where id like 'nff%') as "تم تخطيها لأنها موجودة";
