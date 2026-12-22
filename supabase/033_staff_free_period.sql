-- 033: كل محل جديد يضيفه أي موظف يأخذ الاشتراك الكامل المجاني تلقائياً حتى 15/2/2027 (فترة التجهيز)
-- بعد هذا التاريخ ترجع القاعدة كما كانت: الاشتراك لمدير الموقع فقط. آمن للتشغيل أكثر من مرة.
create or replace function public.directory_guard_paid()
returns trigger language plpgsql security definer set search_path = public as $$
declare v_changed boolean; v_free constant date := date '2027-02-15';
begin
  if auth.uid() is null or public.can_site('gaza-directory', true) then return new; end if;
  if tg_op = 'INSERT' then
    -- محل جديد من نموذج الإضافة. عند تعديل محل قائم لا تُحفظ هاتان القيمتان، فيبقى اشتراكه كما هو.
    if new.id like 'n%' and (now() at time zone 'Asia/Gaza')::date <= v_free then
      new.plan := 'full'; new.paid_until := v_free;
      return new;
    end if;
    v_changed := new.paid_until is not null or coalesce(new.plan, 'regular') <> 'regular'
                 or (new.marketer is not null and new.id not like 'n%');
  else
    v_changed := new.paid_until is distinct from old.paid_until or new.plan is distinct from old.plan
                 or new.marketer is distinct from old.marketer;
  end if;
  if v_changed then raise exception 'الاشتراكات وتغيير المسوق لمدير الموقع فقط'; end if;
  return new;
end $$;

-- محلات أضافها الموظفون قبل هذا الملف وبقيت بدون اشتراك: تأخذ الاشتراك المجاني نفسه (المحل الذي عليه «مثال» لا يدخل)
begin;
select set_config('beonline.sync', 'on', true);
update public.directory_businesses set plan = 'full', paid_until = date '2027-02-15', updated_at = now()
where paid_until is null and not hidden and not sample
  and id in ('nmx9982u32n4i', 'nmxeis46c2ct3', 'nmxhzpt574tls', 'nmxxkq2b2e6f7', 'nmxyph6wwxx00',
             'nmxymxy84bypy', 'nmxyphfyae3xe', 'nmxypleko0op0', 'nmxypnbn2d4cb', 'nmxw1il9vkhf3');
commit;

-- النتيجة
select (select count(*) from public.directory_businesses where id like 'n%' and not hidden and not sample and paid_until is null) as "محلات أضافها الفريق بدون اشتراك",
       (select count(*) from public.directory_businesses where not hidden and paid_until = date '2027-02-15') as "اشتراكات حتى 15/2/2027",
       (select pg_get_functiondef('public.directory_guard_paid()'::regprocedure) like '%v_free%') as "التفعيل التلقائي يعمل";
