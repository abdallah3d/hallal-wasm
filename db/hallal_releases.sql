-- سجل تحديثات وسم (للقراءة العامة، والكتابة من لوحة Supabase فقط)
create table if not exists public.hallal_releases (
  version     text primary key,
  released_on date not null,
  title       text not null,
  notes       text[] not null default '{}'
);

alter table public.hallal_releases enable row level security;

drop policy if exists "read releases" on public.hallal_releases;
create policy "read releases" on public.hallal_releases
  for select to anon, authenticated using (true);

grant select on public.hallal_releases to anon, authenticated;

insert into public.hallal_releases (version, released_on, title, notes) values
('2.1.0', '2026-12-31', 'رقم النسخة', array['عرض رقم النسخة في شاشة الترحيب والإعدادات']),
('2.1.1', '2026-12-31', 'إزالة Google وتحسين التجاوب', array['إزالة تسجيل الدخول بـ Google','تجاوب أفضل لكل الشاشات: آيفون، جلكسي، آيباد، لابتوب','دعم منطقة الكاميرا (النتش) في الآيفون']),
('2.2.0', '2026-12-31', 'تصميم جديد', array['أيقونات حديثة','شريط تنقل سفلي جديد','بطاقات وألوان محدّثة']),
('2.3.0', '2026-12-31', 'راحة أكبر وسجل التحديثات', array['مؤشر المزامنة صار نقطة خضراء','قوائم أخف وشريط سفلي ثابت','قسم "ما الجديد" في الإعدادات']),
('2.4.0', '2026-12-31', 'قسم الحساب', array['شيلنا الشريط العلوي للمزامنة وتسجيل الخروج','قسم جديد اسمه الحساب فيه الإيميل والمزامنة وكلمة المرور والخروج']),
('2.4.1', '2026-12-31', 'ترتيب سجل التحديثات', array['ترتيب الإصدارات صار حسب التاريخ ثم رقم الإصدار']),
('2.5.0', '2026-12-31', 'قسم الحساب والخروج', array['قسم الحساب صار تبويب في الشريط السفلي','كل ما يخص الحساب في مكان واحد: الإيميل والمزامنة وكلمة المرور والخروج','رسالة تسجيل الخروج صارت مرتبة']),
('2.6.0', '2026-12-31', 'نماذج أوضح وسلالات مرنة', array['السلالة تقدر تختارها أو تكتب واحدة جديدة وتنحفظ','شكل النماذج والتواريخ أوضح']),
('2.7.0', '2026-12-31', 'تنبيه التطعيمات', array['بانر تنبيه للتطعيمات المتأخرة والقريبة','رنة قصيرة عند كل تغيير في العدد']),
('2.8.0', '2026-12-31', 'عرض الحلال من الباركود', array['الباركود يفتح بيانات الحلال مباشرة بدون تسجيل دخول','الصفحة للعرض فقط ولا تظهر الملاحظات'])
on conflict (version) do nothing;

-- دالة عرض حلال واحد للباركود (بدون ملاحظات)، آمنة للقراءة العامة
create or replace function public.hallal_public_animal(p_user uuid, p_no text)
returns jsonb
language sql
stable
security definer
set search_path = public
as $$
  select (d.data - 'notes')
  from public.hallal_docs d
  where d.user_id = p_user
    and d.coll = 'animals'
    and (d.data->>'no') = p_no
  limit 1;
$$;

grant execute on function public.hallal_public_animal(uuid, text) to anon, authenticated;
