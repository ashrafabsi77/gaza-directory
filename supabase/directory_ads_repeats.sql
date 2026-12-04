alter table public.directory_ads add column if not exists repeats int not null default 1;
alter table public.directory_ads drop constraint if exists directory_ads_repeats_check;
alter table public.directory_ads add constraint directory_ads_repeats_check check (repeats between 1 and 20);
notify pgrst, 'reload schema';
