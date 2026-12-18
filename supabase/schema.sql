-- BEYOND | Supabase foundation
-- Apply only to a new/verified Supabase project after taking a backup.
-- This schema intentionally contains no production users, vendors, prices or festival claims.
create extension if not exists pgcrypto;

create type public.app_role as enum ('visitor','business','youth','staff','admin');
create type public.review_state as enum ('draft','pending','approved','rejected','archived');
create type public.opportunity_state as enum ('draft','pending','open','closed','rejected');

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  preferred_locale text not null default 'en' check (preferred_locale in ('en','ar')),
  is_minor boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.profile_roles (
  profile_id uuid not null references public.profiles(id) on delete cascade,
  role public.app_role not null,
  state public.review_state not null default 'pending',
  approved_by uuid references public.profiles(id),
  approved_at timestamptz,
  primary key(profile_id, role)
);
create table if not exists public.destinations (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  name_en text not null,
  name_ar text not null,
  area_en text not null,
  area_ar text not null,
  summary_en text not null,
  summary_ar text not null,
  category text not null,
  image_url text,
  latitude double precision,
  longitude double precision,
  source_url text,
  source_label text,
  status public.review_state not null default 'approved',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.businesses (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete restrict,
  name_en text not null,
  name_ar text not null,
  category text not null,
  area text not null,
  description_en text not null default '',
  description_ar text not null default '',
  image_urls text[] not null default '{}',
  contact_phone text,
  contact_email text,
  website_url text,
  maps_url text,
  hours jsonb not null default '{}'::jsonb,
  youth_led boolean not null default false,
  status public.review_state not null default 'pending',
  approved_by uuid references public.profiles(id),
  approved_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.offerings (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  name_en text not null,
  name_ar text not null,
  description_en text not null default '',
  description_ar text not null default '',
  offering_type text not null check (offering_type in ('product','menu','service','experience')),
  price_label text,
  image_url text,
  status public.review_state not null default 'pending',
  created_at timestamptz not null default now()
);
create table if not exists public.experiences (
  id uuid primary key default gen_random_uuid(),
  destination_id uuid references public.destinations(id) on delete set null,
  business_id uuid references public.businesses(id) on delete set null,
  title_en text not null,
  title_ar text not null,
  description_en text not null default '',
  description_ar text not null default '',
  starts_at timestamptz,
  ends_at timestamptz,
  booking_url text,
  status public.review_state not null default 'pending',
  created_at timestamptz not null default now(),
  check (destination_id is not null or business_id is not null)
);
create table if not exists public.stamp_templates (
  id uuid primary key default gen_random_uuid(),
  destination_id uuid references public.destinations(id) on delete cascade,
  business_id uuid references public.businesses(id) on delete cascade,
  title_en text not null,
  title_ar text not null,
  story_en text not null default '',
  story_ar text not null default '',
  shape text not null default 'circle' check (shape in ('circle','oval','rect','post','triangle')),
  ink text not null default '#713c45',
  status public.review_state not null default 'pending',
  created_at timestamptz not null default now(),
  check (destination_id is not null or business_id is not null)
);
create table if not exists public.passport_stamps (
  id uuid primary key default gen_random_uuid(),
  visitor_id uuid not null references public.profiles(id) on delete cascade,
  template_id uuid not null references public.stamp_templates(id) on delete restrict,
  issued_by uuid not null references public.profiles(id) on delete restrict,
  issued_at timestamptz not null default now(),
  visit_note text,
  unique(visitor_id, template_id)
);
create table if not exists public.scan_tokens (
  id uuid primary key default gen_random_uuid(),
  visitor_id uuid not null references public.profiles(id) on delete cascade,
  token_hash text not null unique,
  expires_at timestamptz not null,
  redeemed_at timestamptz,
  created_at timestamptz not null default now()
);
create table if not exists public.opportunities (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete restrict,
  title_en text not null,
  title_ar text not null,
  category text not null,
  area text not null,
  description_en text not null,
  description_ar text not null,
  eligibility text not null default '',
  skills text[] not null default '{}',
  starts_at timestamptz,
  ends_at timestamptz,
  supervisor_name text,
  supervisor_contact text,
  compensation_label text,
  guardian_consent_required boolean not null default true,
  safeguarding_plan text,
  status public.opportunity_state not null default 'draft',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.opportunity_applications (
  id uuid primary key default gen_random_uuid(),
  opportunity_id uuid not null references public.opportunities(id) on delete cascade,
  applicant_id uuid not null references public.profiles(id) on delete cascade,
  status public.review_state not null default 'pending',
  guardian_consent_recorded_at timestamptz,
  created_at timestamptz not null default now(),
  unique(opportunity_id, applicant_id)
);
create table if not exists public.business_feedback (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  visitor_id uuid not null references public.profiles(id) on delete cascade,
  passport_stamp_id uuid not null references public.passport_stamps(id) on delete restrict,
  rating smallint not null check (rating between 1 and 5),
  message text not null check (char_length(message) between 2 and 1000),
  allow_contact boolean not null default false,
  created_at timestamptz not null default now(),
  unique(visitor_id, passport_stamp_id)
);
create table if not exists public.admin_audit (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references public.profiles(id) on delete set null,
  action text not null,
  entity_type text not null,
  entity_id uuid,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create or replace function public.has_role(_role public.app_role)
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.profile_roles pr where pr.profile_id=auth.uid() and pr.role=_role and pr.state='approved') $$;
create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path=public
as $$ select public.has_role('admin') $$;

alter table public.profiles enable row level security;
alter table public.profile_roles enable row level security;
alter table public.destinations enable row level security;
alter table public.businesses enable row level security;
alter table public.offerings enable row level security;
alter table public.experiences enable row level security;
alter table public.stamp_templates enable row level security;
alter table public.passport_stamps enable row level security;
alter table public.scan_tokens enable row level security;
alter table public.opportunities enable row level security;
alter table public.opportunity_applications enable row level security;
alter table public.business_feedback enable row level security;
alter table public.admin_audit enable row level security;

create policy "profiles read self or admin" on public.profiles for select using (id=auth.uid() or public.is_admin());
create policy "profiles update self" on public.profiles for update using (id=auth.uid()) with check (id=auth.uid());
create policy "profiles insert self" on public.profiles for insert with check (id=auth.uid());
create policy "roles read self or admin" on public.profile_roles for select using (profile_id=auth.uid() or public.is_admin());
create policy "role requests self" on public.profile_roles for insert with check (profile_id=auth.uid() and role<>'admin' and state='pending');
create policy "admin manages roles" on public.profile_roles for all using (public.is_admin()) with check (public.is_admin());
create policy "approved destinations public read" on public.destinations for select using (status='approved' or public.is_admin());
create policy "admin manages destinations" on public.destinations for all using (public.is_admin()) with check (public.is_admin());
create policy "approved businesses public read" on public.businesses for select using (status='approved' or owner_id=auth.uid() or public.is_admin());
create policy "business owner create" on public.businesses for insert with check (owner_id=auth.uid() and public.has_role('business'));
create policy "business owner update" on public.businesses for update using (owner_id=auth.uid() or public.is_admin()) with check (owner_id=auth.uid() or public.is_admin());
create policy "offerings read approved or owner" on public.offerings for select using (status='approved' or exists(select 1 from public.businesses b where b.id=business_id and b.owner_id=auth.uid()) or public.is_admin());
create policy "offerings owner insert" on public.offerings for insert with check (exists(select 1 from public.businesses b where b.id=business_id and b.owner_id=auth.uid()));
create policy "offerings owner update" on public.offerings for update using (exists(select 1 from public.businesses b where b.id=business_id and b.owner_id=auth.uid()) or public.is_admin()) with check (exists(select 1 from public.businesses b where b.id=business_id and b.owner_id=auth.uid()) or public.is_admin());
create policy "experiences public read approved" on public.experiences for select using (status='approved' or public.is_admin());
create policy "admin manages experiences" on public.experiences for all using (public.is_admin()) with check (public.is_admin());
create policy "stamp templates public read approved" on public.stamp_templates for select using (status='approved' or public.is_admin());
create policy "admin manages stamp templates" on public.stamp_templates for all using (public.is_admin()) with check (public.is_admin());
create policy "passport stamps visitor or issuer or admin read" on public.passport_stamps for select using (visitor_id=auth.uid() or issued_by=auth.uid() or public.is_admin());
create policy "staff issue stamps" on public.passport_stamps for insert with check (issued_by=auth.uid() and public.has_role('staff'));
create policy "visitor manages own short tokens" on public.scan_tokens for select using (visitor_id=auth.uid());
create policy "visitor creates own short tokens" on public.scan_tokens for insert with check (visitor_id=auth.uid());
create policy "admin can inspect tokens" on public.scan_tokens for select using (public.is_admin());
create policy "open opportunities public read" on public.opportunities for select using (status='open' or owner_id=auth.uid() or public.is_admin());
create policy "approved youth or business owners create opportunities" on public.opportunities for insert with check (owner_id=auth.uid() and (public.has_role('youth') or public.has_role('business')));
create policy "owner or admin updates opportunities" on public.opportunities for update using (owner_id=auth.uid() or public.is_admin()) with check (owner_id=auth.uid() or public.is_admin());
create policy "applicant reads own application" on public.opportunity_applications for select using (applicant_id=auth.uid() or public.is_admin() or exists(select 1 from public.opportunities o where o.id=opportunity_id and o.owner_id=auth.uid()));
create policy "applicant creates own application" on public.opportunity_applications for insert with check (applicant_id=auth.uid() and not public.has_role('admin'));
create policy "admin or opportunity owner reviews applications" on public.opportunity_applications for update using (public.is_admin() or exists(select 1 from public.opportunities o where o.id=opportunity_id and o.owner_id=auth.uid())) with check (public.is_admin() or exists(select 1 from public.opportunities o where o.id=opportunity_id and o.owner_id=auth.uid()));
create policy "feedback visitor reads own" on public.business_feedback for select using (visitor_id=auth.uid() or public.is_admin());
create policy "business reads aggregate only via secure view" on public.business_feedback for select using (public.is_admin());
create policy "stamped visitor leaves feedback" on public.business_feedback for insert with check (visitor_id=auth.uid() and exists(select 1 from public.passport_stamps ps join public.stamp_templates st on st.id=ps.template_id where ps.id=passport_stamp_id and ps.visitor_id=auth.uid() and st.business_id=business_feedback.business_id));
create policy "admin audit read" on public.admin_audit for select using (public.is_admin());
create policy "admin audit insert" on public.admin_audit for insert with check (public.is_admin() and actor_id=auth.uid());

-- A public-facing aggregate view intentionally excludes visitor identity and raw contact data.
create or replace view public.business_feedback_summary with (security_invoker=true) as
select business_id, count(*)::bigint as response_count, round(avg(rating)::numeric,2) as average_rating,
       max(created_at) as latest_response
from public.business_feedback group by business_id;

-- Profile bootstrap: new auth users receive a profile and a visitor role only.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path=public
as $$ begin
  insert into public.profiles(id,display_name,preferred_locale,is_minor)
  values(new.id,coalesce(new.raw_user_meta_data->>'display_name',''),coalesce(new.raw_user_meta_data->>'preferred_locale','en'),coalesce((new.raw_user_meta_data->>'is_minor')::boolean,false));
  insert into public.profile_roles(profile_id,role,state) values(new.id,'visitor','approved');
  return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();

-- Seed only region-level editorial destinations. Vendor listings and opportunities are intentionally not seeded.
insert into public.destinations(slug,name_en,name_ar,area_en,area_ar,summary_en,summary_ar,category,source_url,source_label)
values
('liwa-oasis','Liwa Oasis','واحة ليوا','Liwa','ليوا','An oasis landscape at the northern edge of the Rub’ al Khali, associated with date cultivation and generations of desert life.','مشهد واحة على الحافة الشمالية للربع الخالي، ارتبط بزراعة النخيل وحياة الصحراء عبر الأجيال.','Oasis','https://visitabudhabi.ae/en/where-to-go/regions/al-dhafra','Experience Abu Dhabi — Al Dhafra'),
('tal-moreeb','Tal Moreeb','تل مرعب','Mahader Liwa','محاضر ليوا','A landmark dune rising more than 300 metres, associated with the Liwa International Festival’s motorsport programme.','كثيب بارز يرتفع أكثر من 300 متر ويرتبط ببرنامج رياضة المحركات في مهرجان ليوا الدولي.','Desert','https://visitabudhabi.ae/things-to-do/nature-and-wildlife/natural-wonders/tel-moreeb','Experience Abu Dhabi — Tel Moreeb'),
('sir-bani-yas','Sir Bani Yas Island','جزيرة صير بني ياس','Jebel Dhanna','جبل الظنة','An island nature destination known for protected wildlife and heritage.','وجهة طبيعية جزيرية تشتهر بالحياة البرية المحمية والتراث.','Nature','https://visitabudhabi.ae/en/where-to-go/regions/al-dhafra','Experience Abu Dhabi — Al Dhafra'),
('delma-island','Delma Island','جزيرة دلما','Delma','دلما','An island with a long history connected to pearling and settlement in the Gulf.','جزيرة ذات تاريخ طويل يرتبط باللؤلؤ والاستقرار البشري في الخليج.','Island','https://visitabudhabi.ae/en/where-to-go/regions/al-dhafra','Experience Abu Dhabi — Al Dhafra'),
('al-mirfa','Al Mirfa','المرفأ','Al Mirfa','المرفأ','A west-coast town in Al Dhafra, associated with coastal life and maritime traditions.','بلدة على الساحل الغربي للظفرة ترتبط بالحياة الساحلية والتقاليد البحرية.','Coast','https://visitabudhabi.ae/en/where-to-go/regions/al-dhafra','Experience Abu Dhabi — Al Dhafra'),
('madinat-zayed','Madinat Zayed','مدينة زايد','Madinat Zayed','مدينة زايد','A regional town and a centre for community life and seasonal heritage events.','مدينة إقليمية ومركز للحياة المجتمعية والفعاليات التراثية الموسمية.','Town','https://www.abudhabi.gov.ae/en/about-abu-dhabi/','Abu Dhabi Government')
on conflict(slug) do nothing;

-- Business owners can read a privacy-preserving aggregate for their own listings.
create or replace function public.get_my_business_feedback_summary()
returns table(business_id uuid, response_count bigint, average_rating numeric, latest_response timestamptz)
language sql stable security definer set search_path=public
as $$
  select f.business_id, count(*)::bigint, round(avg(f.rating)::numeric,2), max(f.created_at)
  from public.business_feedback f
  join public.businesses b on b.id=f.business_id
  where b.owner_id=auth.uid() and b.status='approved'
  group by f.business_id
$$;
revoke all on function public.get_my_business_feedback_summary() from public;
grant execute on function public.get_my_business_feedback_summary() to authenticated;
