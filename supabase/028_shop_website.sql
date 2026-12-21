-- 028: رابط موقع المحل الخاص
alter table public.directory_businesses add column if not exists website text;
