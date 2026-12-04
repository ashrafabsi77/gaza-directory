-- 016: مواقع بسياسة خاصة (مثل دليل قطاع غزة التجاري 2027)
-- تظهر ضمن أعمال الشركة في قسم مستقل، ولا تعمل بكود العضوية الموحّد.
alter table public.network_sites add column if not exists kind text not null default 'site';
alter table public.network_sites drop constraint if exists network_sites_kind_check;
alter table public.network_sites add constraint network_sites_kind_check check (kind in ('site','special'));

insert into public.network_sites (slug, name, url, description, member_benefit, accent_color, sort_order, kind)
values ('gaza-directory', 'دليل قطاع غزة التجاري 2027', 'https://daleel-gaza-2027.vercel.app',
        'كل محل وشركة وحرفة في المحافظات الخمس في دليل واحد',
        'عرض المتجر باشتراك 1 ₪ في اليوم، والإعلانات بالاتفاق مع الإدارة', '#E8590C', 50, 'special')
on conflict (slug) do update set kind = 'special', url = excluded.url, name = excluded.name,
  description = excluded.description, member_benefit = excluded.member_benefit;

-- لا عضويات في المواقع الخاصة: أي محاولة لإضافة عضوية فيها تُتجاهل بهدوء.
create or replace function public.skip_special_membership()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if exists (select 1 from public.network_sites where slug = new.site_slug and kind = 'special') then
    return null;
  end if;
  return new;
end $$;
drop trigger if exists site_memberships_skip_special on public.site_memberships;
create trigger site_memberships_skip_special before insert on public.site_memberships
  for each row execute function public.skip_special_membership();
