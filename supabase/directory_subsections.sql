-- القسم الفرعي لكل محل في دليل قطاع غزة التجاري 2027
alter table public.directory_businesses add column if not exists sub text;
notify pgrst, 'reload schema';
