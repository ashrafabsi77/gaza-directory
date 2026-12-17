-- Subscriptions: the shop's photos, map and social links show until this date (empty = free listing).
alter table public.directory_businesses add column if not exists paid_until date;

-- Only managers (site manager and above) may start, extend or end a subscription.
create or replace function public.directory_guard_paid()
returns trigger language plpgsql security definer set search_path = public as $$
declare v_old date;
begin
  if tg_op = 'UPDATE' then v_old := old.paid_until; end if;
  if new.paid_until is distinct from v_old and auth.uid() is not null and not public.can_site('gaza-directory', true) then
    raise exception 'الاشتراكات لمدير الموقع فقط';
  end if;
  return new;
end $$;
drop trigger if exists directory_businesses_guard_paid on public.directory_businesses;
create trigger directory_businesses_guard_paid before insert or update on public.directory_businesses
  for each row execute function public.directory_guard_paid();

notify pgrst, 'reload schema';
