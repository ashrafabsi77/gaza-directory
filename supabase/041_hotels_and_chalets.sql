-- 041: قسم فرعي جديد «فنادق وشاليهات» داخل «ترفيه ورياضة»، ونقل الفنادق والشاليهات والمنتجعات إليه.
-- ينقل من «ترفيه ورياضة» فقط. لا يحذف محلاً ولا يغيّر اشتراكاً. آمن للتشغيل أكثر من مرة.
begin;
select set_config('beonline.sync', 'on', true), set_config('ronaq.bypass', 'on', true);

insert into public.directory_categories (id, name, color, sort, subs)
values ('fun', 'ترفيه ورياضة', '#7c3aed', 23,
        '["فنادق وشاليهات","صالات ألعاب وبلايستيشن","صالات رياضية","ملاعب","أدوات رياضية","حدائق ومتنزهات"]')
on conflict (id) do update
  set subs = case when directory_categories.subs is null then excluded.subs
                  when directory_categories.subs @> '["فنادق وشاليهات"]' then directory_categories.subs
                  else '["فنادق وشاليهات"]'::jsonb || directory_categories.subs end,
      updated_at = now();

insert into public.master_subsections (section_key, name, sort)
select 'fun', 'فنادق وشاليهات', 6
where not exists (select 1 from public.master_subsections where section_key = 'fun' and name = 'فنادق وشاليهات');

update public.directory_businesses set sub = 'فنادق وشاليهات', updated_at = now()
where cat = 'fun' and coalesce(sub, '') in ('', 'حدائق ومتنزهات')
  and name ~* '(فندق|فنادق|hotel|شال[يى][هة]|chalet|منتجع|resort)';
commit;

-- النتيجة
select coalesce(sub, 'بدون قسم فرعي') as "القسم الفرعي", count(*) as "عدد المحلات"
from public.directory_businesses where cat = 'fun' and not hidden group by 1 order by 2 desc;
