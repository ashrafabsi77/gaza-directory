-- Subscriptions: the shop's photos, map and social links show until this date (empty = free listing).
alter table public.directory_businesses add column if not exists paid_until date;
notify pgrst, 'reload schema';
