alter table public.directory_ads add column if not exists images text[] not null default '{}';
alter table public.directory_ads add column if not exists layout text not null default 'classic';
notify pgrst, 'reload schema';
