-- 040: تصحيح رابط فيسبوك تكرر بالخطأ عند اللصق في نحو 20 محلاً. الرابط (61585693956348) هو صفحة «صالة أشواق للأفراح» وحدها.
-- 8 محلات تأخذ رابطها الصحيح، والباقي يُفرَّغ رابطها ليبحث عنه الموظف. يصحح المنصات المرتبطة أيضاً. لا يغيّر أي شيء آخر. آمن للتشغيل أكثر من مرة.
begin;
select set_config('beonline.sync', 'on', true), set_config('ronaq.bypass', 'on', true);
create temp table _fix (id text primary key, link text) on commit drop;
insert into _fix values
  ('nmxwbc6d1ajky', 'https://www.facebook.com/437300583026863'),               -- برايت باور للطاقة الشمسية (نفس الهاتف)
  ('nmxwbx4lltfwx', 'https://www.facebook.com/101779381884026'),               -- عادل مرتجى Amtic (نفس الاسم)
  ('nmxwc2ic1cwt1', 'https://www.facebook.com/profile.php?id=100093166359207'), -- مكتب تاكسيات دهب (مسجل عندنا بالهاتف نفسه)
  ('nmxxk9e4bcjl0', 'https://www.facebook.com/110611470454013'),               -- الكرم للبصريات (نفس الاسم)
  ('nmxxnrcot5qwn', 'https://www.facebook.com/645419748925360'),               -- عيادة د. هاني حبيب (نفس الهاتف)
  ('nmxxsdne2uil6', 'https://www.facebook.com/1641786569438352'),              -- صيدلية تونس فارم (نفس الاسم)
  ('nmxxsl1ipt19w', 'https://www.facebook.com/579466465417817'),               -- شركة أبومطير (نفس الهاتف)
  ('nmxykax0thky9', 'https://www.facebook.com/478095369359342');               -- معرض الشام للأجهزة (نفس الهاتف)

create temp table _bad on commit drop as
select b.id, b.vendor_id, f.link from public.directory_businesses b left join _fix f on f.id = b.id
where b.facebook like '%61585693956348%' and translate(b.name, 'أإآ', 'ااا') !~ 'اشواق';

update public.directory_businesses b set facebook = x.link, updated_at = now() from _bad x where b.id = x.id;

update public.vendors v
set social_links = case when x.link is null then v.social_links - 'facebook' else v.social_links || jsonb_build_object('facebook', x.link) end
from _bad x
where v.social_links ->> 'facebook' like '%61585693956348%'
  and (v.id = x.vendor_id or v.directory_id = x.id
       or exists (select 1 from public.directory_vendor_links k where k.business_id = x.id and k.vendor_id = v.id));
commit;

-- النتيجة: المحلات التي أضافها الفريق وتحتاج رابط فيسبوك (القائمة للموظفين)
select name as "المحل", phone as "الهاتف",
       case when facebook is null then 'ابحث عن رابطه' when facebook like '%61585693956348%' then 'ما زال خطأ' else 'تم تصحيحه' end as "الرابط"
from public.directory_businesses
where not hidden and id in ('nmxwbc6d1ajky','nmxwbks9ce1cl','nmxwbq57d7s8w','nmxwbx4lltfwx','nmxwc2ic1cwt1','nmxwcj9tl5v90','nmxxj14khh7kw','nmxxk9e4bcjl0','nmxxkhibu13g2','nmxxkw5wh1qpl','nmxxmlm84sf08','nmxxn49u507m9','nmxxn9oh1qfty','nmxxnjwlrrvku','nmxxnrcot5qwn','nmxxoizce4256','nmxxsdne2uil6','nmxxsl1ipt19w','nmxxsu4btocct','nmxykax0thky9','b14')
order by facebook is not null, name;
