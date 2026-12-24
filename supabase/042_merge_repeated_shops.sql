-- 042: دمج 17 محلاً تكررت بين القديم و«مثال 6» لاختلاف كتابة الاسم (مثل Cupresso وكابريسو).
-- يبقى المحل القديم كما هو، ويأخذ ما ينقصه فقط (رابط فيسبوك أو الهاتف أو الموقع)، وتُخفى النسخة المكررة. آمن للتشغيل أكثر من مرة.
begin;
select set_config('beonline.sync', 'on', true), set_config('ronaq.bypass', 'on', true);
create temp table _m (new_id text, old_id text) on commit drop;
insert into _m values

  ('nov1eefbff469f', 'gm042'),
  ('nov625e6e85f0', 'nfdfd9da4a957'),
  ('nov809b565f41', 'nfb3c15993754'),
  ('novffd53c95ee', 'gm090'),
  ('nov1a4823444d', 'nfc03487da5f2'),
  ('nov40f7c3223c', 'nfdd7c4c78619'),
  ('nov71177a86ab', 'nfcb8cf6c4910'),
  ('nov61dee7f06b', 'gm113'),
  ('nov3bcd28b157', 'nfc7f60d1e51f'),
  ('novfc8c37c893', 'nfc987aa6da48'),
  ('nov8115f56fa8', 'gm162'),
  ('nov7efc1ea27d', 'nfb185e87c1d7'),
  ('noveffc7df486', 'nos47f0ceca1d'),
  ('novc5de12c83b', 'gm067'),
  ('nov4f31802f48', 'gm008'),
  ('novc4dc4a5ae6', 'gm116'),
  ('nov3156f66479', 'nfcd80769156f');

insert into public.directory_businesses (id, name, cat, sub, gov, area, phone, sample, hidden) values

  ('gm008', 'مطعم سنونو', 'food', 'مطاعم', 'gaza', 'تل الهوا، شارع بيروت', '0599468542', false, false),
  ('gm067', 'سوبرماركت العبدساوي', 'market', 'سوبرماركت', 'khy', null, null, false, false),
  ('gm090', 'عيادة روتس لطب وتجميل الأسنان — د. محمد حرزالله', 'health', 'عيادات أسنان', 'gaza', 'الوحدة', null, false, false),
  ('gm113', 'Medical City', 'health', 'عيادات أطباء', 'gaza', 'الوحدة مقابل الشفاء', '082884222', false, false),
  ('gm116', 'عيادة د. أيمن السحباني', 'health', 'عيادات أطباء', 'gaza', 'الرمال، شارع الشهداء', '0599465778', false, false),
  ('gm162', 'مركز سكيك التعليمي', 'edu', 'مراكز تقوية وتوجيهي', 'gaza', 'الرمال', '0599667604', false, false)
on conflict (id) do nothing;

update public.directory_businesses o
set facebook = coalesce(nullif(trim(o.facebook), ''), n.facebook), phone = coalesce(nullif(trim(o.phone), ''), n.phone),
    street = coalesce(nullif(trim(o.street), ''), case when nullif(trim(o.area), '') is null then n.street end),
    lat = coalesce(o.lat, n.lat), lng = coalesce(o.lng, n.lng), updated_at = now()
from _m m join public.directory_businesses n on n.id = m.new_id
where o.id = m.old_id and not o.hidden and not n.hidden;

update public.directory_businesses n set hidden = true, updated_at = now()
from _m m join public.directory_businesses o on o.id = m.old_id
where n.id = m.new_id and n.sample and not n.hidden and not o.hidden;
commit;

-- النتيجة
select count(*) filter (where hidden) as "نسخ مكررة أُخفيت", count(*) as "من أصل"
from public.directory_businesses where id in ('nov1eefbff469f', 'nov625e6e85f0', 'nov809b565f41', 'novffd53c95ee', 'nov1a4823444d', 'nov40f7c3223c', 'nov71177a86ab', 'nov61dee7f06b', 'nov3bcd28b157', 'novfc8c37c893', 'nov8115f56fa8', 'nov7efc1ea27d', 'noveffc7df486', 'novc5de12c83b', 'nov4f31802f48', 'novc4dc4a5ae6', 'nov3156f66479');
