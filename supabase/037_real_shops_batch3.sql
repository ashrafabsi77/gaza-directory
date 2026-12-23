-- 037: محلات حقيقية من صفحات فيسبوك العامة (53)، معظمها من خانيونس والوسطى ورفح والشمال، عليها «مثال 5» حتى تُراجَع مع أصحابها.
-- المدخل: أشرف محمد العبسي. ساعات العمل مؤقتة. لا يغيّر أي محل موجود، ويتخطى المتكرر. آمن للتشغيل أكثر من مرة.
begin;
select set_config('beonline.sync', 'on', true);
create temp table _in (id text, name text, cat text, sub text, gov text, area text, street text, phone text, facebook text, lat double precision, lng double precision) on commit drop;
insert into _in values
  ('nfd5bcf71046a','سوبر ماركت العشرة','market','سوبرماركت','khy',null,'شارع صلاح الدين، طريق رفح الشرقية، بجوار عيادة معن','0598696683','https://www.facebook.com/p/%D8%B3%D9%88%D8%A8%D8%B1-%D9%85%D8%A7%D8%B1%D9%83%D8%AA-%D8%A7%D9%84%D8%B9%D8%B4%D8%B1%D8%A9-100063494801249',null,null),
  ('nfd9bbd5fe3fe','عبسان ماركت','market','سوبرماركت','khy','عبسان الكبيرة','دوار عبسان الكبيرة، بجوار البلدية','0595605253','https://www.facebook.com/abasanmarket2016',null,null),
  ('nfd7a6f896098','الماسة ماركت','market','سوبرماركت','khy','البلد','آخر شارع جلال',null,'https://www.facebook.com/almasamarket',null,null),
  ('nfd1c517bff6a','سوبر ماركت عزيز','market','سوبرماركت','khy','حي الأمل','مقابل البوابة الشرقية لمستشفى الأمل (الهلال الأحمر)','0592871730','https://www.facebook.com/Supermarket.Aziz',null,null),
  ('nfd623d95f96b','سوبر ماركت أول الأمل','market','سوبرماركت','khy',null,null,'0595245363','https://www.facebook.com/awalamalm',null,null),
  ('nfd1c7f1b9528','العائلة ماركت Family Market','market','سوبرماركت','khy','القرارة','شارع صلاح الدين، مقابل مخبز سنابل',null,'https://www.facebook.com/2FaMiLyMARKET',null,null),
  ('nfd0b11f0c37c','شاهين ماركت خانيونس','market','سوبرماركت','khy','حي الأمل','الطريق الإماراتي، بجوار جمعية إعمار',null,'https://www.facebook.com/shaheen.market',null,null),
  ('nfdfb7e2cdd6f','سوبر ماركت الخيرات','market','سوبرماركت','khy',null,'شارع البحر، غرب عمارة جاسر، بجانب مطعم حسني','0592000420','https://www.facebook.com/alkhyrat.market',null,null),
  ('nfdaff8a2a4de','مطعم وشاورما الهنا السوري','food','شاورما','khy','البلد','كراج رفح','0599790930','https://www.facebook.com/alhana2014',null,null),
  ('nfd45b4962388','Bm.fashion','fashion','ملابس نسائية','khy',null,'شارع جلال، بجوار البنك الإسلامي العربي',null,'https://www.facebook.com/basil.shyrup',null,null),
  ('nfd5885bd2f52','حكاية 5','fashion','ملابس نسائية','khy',null,'شارع جمال عبد الناصر، نهاية شارع جلال، مقابل موقف غزة','082052985','https://www.facebook.com/Hikaya5',null,null),
  ('nfd6572d59826','مركز سنفور لملابس الأطفال','fashion','ملابس أطفال','khy',null,'شارع البحر، بجوار بلال عودة للذهب','0567599334','https://www.facebook.com/sanfoorkids',null,null),
  ('nfd0c8cf83a4b','بوتيك سيلينا','fashion','ملابس أطفال','khy','المعسكر','شرق عيادة الوكالة، مقابل مركز البطش التجاري',null,'https://www.facebook.com/Selena.boutique2021',null,null),
  ('nfd29e8653273','أبو الريش سنتر Resh Center','fashion',null,'khy',null,'غرب عمارة جاسر',null,'https://www.facebook.com/RESH.CENTER',null,null),
  ('nfdbacd262d73','صيدلية البلد','health','صيدليات','khy',null,null,null,'https://www.facebook.com/albald.pharmacy',null,null),
  ('nfd8c4d4a4846','صيدلية طيبة','health','صيدليات','khy','البلد','بجوار المسجد الكبير',null,'https://www.facebook.com/Teeba.pharm',null,null),
  ('nfd66b97e47bf','صيدلية ميشيل','health','صيدليات','khy',null,null,null,'https://www.facebook.com/micheelpharma',null,null),
  ('nfde15c98ed22','مجموعة صيدليات محمد ديب','health','صيدليات','khy',null,'شارع جمال عبد الناصر','0595929992','https://www.facebook.com/people/%D9%85%D8%AC%D9%85%D9%88%D8%B9%D8%A9-%D8%B5%D9%8A%D8%AF%D9%84%D9%8A%D8%A7%D8%AA-%D9%85%D8%AD%D9%85%D8%AF-%D8%AF%D9%8A%D8%A8/61569157745561',null,null),
  ('nfdb7de7d662c','صيدلية حجازي','health','صيدليات','khy',null,null,null,'https://www.facebook.com/hijazipharmacy',null,null),
  ('nfd7f60bf9ff8','صيدلية الفرسان','health','صيدليات','khy',null,null,null,'https://www.facebook.com/Forsan.Pharm',null,null),
  ('nfd4741923513','صيدلية القرارة المركزية','health','صيدليات','khy','القرارة','بجوار مخبز سنابل',null,'https://www.facebook.com/people/%D8%B5%D9%8A%D8%AF%D9%84%D9%8A%D8%A9-%D8%A7%D9%84%D9%82%D8%B1%D8%A7%D8%B1%D8%A9-%D8%A7%D9%84%D9%85%D8%B1%D9%83%D8%B2%D9%8A%D8%A9/100059985126692',null,null),
  ('nfda5335daaca','صيدلية الوتين المركزية','health','صيدليات','khy',null,null,null,'https://www.facebook.com/people/%D8%B5%D9%8A%D8%AF%D9%84%D9%8A%D8%A9-%D8%A7%D9%84%D9%88%D8%AA%D9%8A%D9%86-%D8%A7%D9%84%D9%85%D8%B1%D9%83%D8%B2%D9%8A%D8%A9-Al-Wateen-Pharmacy/100086997865149',null,null),
  ('nfd4d8fa4e245','صيدلية الأندلس','health','صيدليات','khy',null,null,null,'https://www.facebook.com/alandaluspharma',null,null),
  ('nfd1ee73f194d','بكري فارم وكوزمتك','health','صيدليات','khy',null,'أول شارع البحر','0595882222','https://www.facebook.com/BakriPharmacy',null,null),
  ('nfde7d2839db6','ون موبايل One Mobile','mobile','جوالات جديدة','khy',null,'دوار السنية، خلف مخبز الشام، مقابل مدخل العائلات لمطعم سنابل 2','0593121616','https://www.facebook.com/one.moob',null,null),
  ('nfda17fba6f79','الباشا فون النصيرات','mobile','جوالات جديدة','mid','النصيرات',null,'0597111131','https://www.facebook.com/p/%D8%A7%D9%84%D8%A8%D8%A7%D8%B4%D8%A7-%D9%81%D9%88%D9%86-%D8%A7%D9%84%D9%86%D8%B5%D9%8A%D8%B1%D8%A7%D8%AA-100064175672746',null,null),
  ('nfd4b2741e1e7','معرض ديور للإكسسوارات','fashion','إكسسوارات وموضة','mid','النصيرات','شارع عيادة الوكالة، مقابل العيادة، بجوار برج أبو بطيحان','0567291442','https://www.facebook.com/dior.sm',null,null),
  ('nfdc2d498f8d6','العصار للمفروشات','home','مفروشات وستائر','mid','دير البلح',null,null,'https://www.facebook.com/assarfurniture',null,null),
  ('nfd5235f7d665','مطعم على كيفك للمأكولات الشعبية','food','مطاعم','mid','دير البلح','المحطة، بالقرب من عميد الرياضة',null,'https://www.facebook.com/3ala.kifak',null,null),
  ('nfdc106ac2a6a','ريست كافيه Rest Cafe','food','كافيهات','mid','دير البلح','كلية فلسطين التقنية',null,'https://www.facebook.com/Rest.Caffe.e',null,null),
  ('nfdfd9da4a957','عيادة د. حسام العايدي لطب الأسنان','health','عيادات أسنان','khy',null,null,null,'https://www.facebook.com/dental.clinc.drhussamaydi',null,null),
  ('nfd356c5cafbd','عيادة د. باسل عبد الغني أبو دقة لطب الأسنان','health','عيادات أسنان','khy',null,'شارع جمال عبد الناصر',null,'https://www.facebook.com/p/%D8%B9%D9%8A%D8%A7%D8%AF%D8%A9-%D8%AF-%D8%A8%D8%A7%D8%B3%D9%84-%D8%B9%D8%A8%D8%AF-%D8%A7%D9%84%D8%BA%D9%86%D9%8A-%D8%A3%D8%A8%D9%88-%D8%AF%D9%82%D8%A9-100070317513574',null,null),
  ('nfde68b836a11','معرض سالم سنتر','elec',null,'north','مخيم جباليا','مقابل بريد المخيم','0599025634','https://www.facebook.com/salmsntr',null,null),
  ('nfdd87626375d','هايبر موبايل Hyper Mobile','mobile','جوالات جديدة','north','معسكر جباليا','الفالوجا، مقابل مدرسة شادية أبو غزالة','0598142000','https://www.facebook.com/HyperMobile.rayan',null,null),
  ('nfdfcb43a17d7','معارض حجازي للجوالات','mobile','جوالات جديدة','gaza','الرمال','أول الجندي، بجوار مطعم بلدنا','0567777060','https://www.facebook.com/HijaziMobiles2',null,null),
  ('nfdddd2199af0','معرض البدرساوي للاتصالات','mobile','جوالات جديدة','gaza','الساحة','شارع فهمي بيك','0598866619','https://www.facebook.com/p/%D9%85%D8%B9%D8%B1%D8%B6-%D8%A7%D9%84%D8%A8%D8%AF%D8%B1%D8%B3%D8%A7%D9%88%D9%8A-%D9%84%D9%84%D8%A7%D8%AA%D8%B5%D8%A7%D9%84%D8%A7%D8%AA-100032848194233',null,null),
  ('nfd37b07d3e54','وينكي شوز Winky Shoes (أوكازيون)','fashion','أحذية','gaza',null,'شارع الجلاء، مول الرحاب، بجوار شركة جوال',null,'https://www.facebook.com/awkaziun',null,null),
  ('nfd09e75919c3','Miss classy','fashion','ملابس نسائية','gaza','الرمال','تقاطع شارع أحمد عبد العزيز، غرب شركة جوال',null,'https://www.facebook.com/missclassygaza',null,null),
  ('nfd812bf5e742','كريم فون للاتصالات','mobile','صيانة جوالات','north','جباليا البلد',null,null,'https://www.facebook.com/KariemPhone',null,null),
  ('nfd63de10dcb0','معرض صلاح الدين للاتصالات','mobile','جوالات جديدة','gaza',null,null,null,'https://www.facebook.com/people/%D9%85%D8%B9%D8%B1%D8%B6-%D8%B5%D9%84%D8%A7%D8%AD-%D8%A7%D9%84%D8%AF%D9%8A%D9%86-%D9%84%D9%84%D8%A7%D8%AA%D8%B5%D8%A7%D9%84%D8%A7%D8%AA/100063756094758',null,null),
  ('nfd9829c5f6f9','شركة الشروق للطاقة البديلة','power','طاقة شمسية','khy','القرارة','شارع صلاح الدين',null,'https://www.facebook.com/sun84rise',null,null),
  ('nfd4e1c1d9a37','يارا بيوتي صالون','beauty','صالونات تجميل نسائية','mid','دير البلح','الشارع العام، بجوار شركة جوال',null,'https://www.facebook.com/yarabeautysalo0n',null,null),
  ('nfdc7e72f3369','صالون تالين','beauty','صالونات تجميل نسائية','mid','دير البلح','مقابل سنتر كريم','0592097212','https://www.facebook.com/talen.saloon',null,null),
  ('nfd9f3e95c6e2','صالون جوليانا','beauty','صالونات تجميل نسائية','khy','جورة العقاد','بجانب مسجد الخلفاء الراشدين','0597541373','https://www.facebook.com/julianasalonn',null,null),
  ('nfd974ee44e71','شركة الفجر للكمبيوتر وتكنولوجيا المعلومات','mobile','لابتوب وكمبيوتر','gaza',null,'شارع الكنز','0562155567','https://www.facebook.com/fajr.pal',null,null),
  ('nfd6e7dddebda','عالم الكمبيوتر (رامي أبو العون)','mobile','لابتوب وكمبيوتر','gaza',null,'الكنز، عمارة الزبدة، جنوب مسجد الكنز','0567717000','https://www.facebook.com/pcworld.pal',null,null),
  ('nfdb72b3ecbbc','البدر للكمبيوتر','mobile','لابتوب وكمبيوتر','gaza','الرمال','شارع سعيد العاص، بجوار مسجد الكنز، عمارة الزبدة','0595666717','https://www.facebook.com/albaderforpc',null,null),
  ('nfdb66d5726c8','شركة القدس لتكنولوجيا المعلومات','mobile','لابتوب وكمبيوتر','gaza','الرمال','بجانب مسجد الكنز','0598342927','https://www.facebook.com/Alqudsit.pal',null,null),
  ('nfdd7c4c78619','Gazatech محمود اليازجي وأولاده','mobile','لابتوب وكمبيوتر','gaza',null,null,null,'https://www.facebook.com/gazatech.co',null,null),
  ('nfdaeecfba2f1','زين ديليفري للخدمات اللوجستية','move','ديلفري','gaza',null,null,null,'https://www.facebook.com/ZienDelivery',null,null),
  ('nfde008a43200','مستر ديليفري رفح','move','ديلفري','rafah',null,null,'0592415524','https://www.facebook.com/Mr.delirafah',null,null),
  ('nfd7f28af4d01','ديلفري رفح','move','ديلفري','rafah',null,null,null,'https://www.facebook.com/rafahdel',null,null),
  ('nfd1aa7f4a327','ديليفري رفح للتوصيل السريع','move','ديلفري','rafah',null,null,null,'https://www.facebook.com/DelevaryRafah2018',null,null);

create temp table _new on commit drop as
select f.* from _in f
where not exists (
  select 1 from public.directory_businesses b
  where b.id = f.id
     or (f.phone is not null and right(regexp_replace(coalesce(b.phone, ''), '\D', '', 'g'), 8) = right(f.phone, 8))
     or (f.facebook is not null and rtrim(lower(coalesce(b.facebook, '')), '/') = lower(f.facebook))
     or (b.gov = f.gov and not b.hidden and regexp_replace(translate(b.name, 'أإآىة', 'ااايه'), '\s+', ' ', 'g') = regexp_replace(translate(f.name, 'أإآىة', 'ااايه'), '\s+', ' ', 'g')));

insert into public.directory_businesses (id, name, cat, sub, gov, area, street, phone, hours, facebook, lat, lng, sample, example_group, hidden, plan, paid_until)
select id, name, cat, sub, gov, area, street, phone, '9:00 ص – 10:00 م', facebook, lat, lng, true, 5, false, 'full', date '2027-02-15' from _new;


insert into public.directory_log (staff, business_id, business_name, action)
select (select p.id from public.profiles p where translate(p.full_name, 'أإآى', 'اااي') ~ 'اشرف' order by (translate(p.full_name, 'أإآى', 'اااي') ~ 'العبسي') desc, public.staff_level(p.id) nulls last limit 1),
       id, name, 'add' from _new;
commit;

-- النتيجة
select (select count(*) from public.directory_businesses where id like 'nfd%') as "مثال 5 من فيسبوك",
       53 - (select count(*) from public.directory_businesses where id like 'nfd%') as "تم تخطيها لأنها موجودة",
       (select p.full_name from public.directory_log l join public.profiles p on p.id = l.staff where l.business_id like 'nfd%' limit 1) as "المدخل";
