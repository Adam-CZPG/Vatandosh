-- Vatandosh: boshlang'ich ma'lumotlar bazasi tuzilmasi
-- Jadvallar: profiles, experiences, educations, posts, opportunities

-- ============ PROFILLAR ============
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null default '',
  headline text not null default '',
  about text not null default '',
  country text not null default '',
  city text not null default '',
  origin_region text not null default '',
  skills text[] not null default '{}',
  languages text[] not null default '{}',
  open_to_mentoring boolean not null default false,
  open_to_consulting boolean not null default false,
  open_to_return boolean not null default false,
  is_verified boolean not null default false,
  is_admin boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ============ ISH TAJRIBASI ============
create table public.experiences (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles (id) on delete cascade,
  title text not null,
  company text not null,
  location text not null default '',
  start_year int not null check (start_year between 1950 and 2100),
  end_year int check (end_year between 1950 and 2100),
  description text not null default '',
  created_at timestamptz not null default now()
);
create index experiences_profile_idx on public.experiences (profile_id);

-- ============ TA'LIM ============
create table public.educations (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles (id) on delete cascade,
  school text not null,
  degree text not null default '',
  field text not null default '',
  start_year int check (start_year between 1950 and 2100),
  end_year int check (end_year between 1950 and 2100),
  created_at timestamptz not null default now()
);
create index educations_profile_idx on public.educations (profile_id);

-- ============ LENTA ============
create table public.posts (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references public.profiles (id) on delete cascade,
  body text not null check (char_length(body) between 1 and 3000),
  created_at timestamptz not null default now()
);
create index posts_created_idx on public.posts (created_at desc);

-- ============ IMKONIYATLAR ============
create table public.opportunities (
  id uuid primary key default gen_random_uuid(),
  kind text not null check (kind in ('job', 'mentorship', 'project')),
  title text not null,
  organization text not null default '',
  location text not null default '',
  description text not null default '',
  contact text not null default '',
  deadline date,
  created_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now()
);

-- ============ YORDAMCHI FUNKSIYALAR ============
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select p.is_admin from public.profiles p where p.id = auth.uid()), false);
$$;

-- Yangi foydalanuvchi ro'yxatdan o'tganda profil avtomatik yaratiladi
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'full_name', ''));
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

create or replace function public.touch_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger profiles_touch
  before update on public.profiles
  for each row execute function public.touch_updated_at();

-- ============ KIRISH HUQUQLARI (RLS) ============
alter table public.profiles enable row level security;
alter table public.experiences enable row level security;
alter table public.educations enable row level security;
alter table public.posts enable row level security;
alter table public.opportunities enable row level security;

-- Faqat tizimga kirgan a'zolar ma'lumotlarni ko'radi
create policy "a'zolar profillarni ko'radi" on public.profiles
  for select to authenticated using (true);
create policy "o'z profilini tahrirlaydi" on public.profiles
  for update to authenticated using ((select auth.uid()) = id) with check ((select auth.uid()) = id);

-- "Tasdiqlangan" va "admin" belgilarini foydalanuvchi o'zi o'zgartira olmaydi
revoke update on public.profiles from authenticated, anon;
grant update (full_name, headline, about, country, city, origin_region, skills, languages,
              open_to_mentoring, open_to_consulting, open_to_return)
  on public.profiles to authenticated;

create policy "a'zolar tajribani ko'radi" on public.experiences
  for select to authenticated using (true);
create policy "o'z tajribasini qo'shadi" on public.experiences
  for insert to authenticated with check ((select auth.uid()) = profile_id);
create policy "o'z tajribasini tahrirlaydi" on public.experiences
  for update to authenticated using ((select auth.uid()) = profile_id) with check ((select auth.uid()) = profile_id);
create policy "o'z tajribasini o'chiradi" on public.experiences
  for delete to authenticated using ((select auth.uid()) = profile_id);

create policy "a'zolar ta'limni ko'radi" on public.educations
  for select to authenticated using (true);
create policy "o'z ta'limini qo'shadi" on public.educations
  for insert to authenticated with check ((select auth.uid()) = profile_id);
create policy "o'z ta'limini tahrirlaydi" on public.educations
  for update to authenticated using ((select auth.uid()) = profile_id) with check ((select auth.uid()) = profile_id);
create policy "o'z ta'limini o'chiradi" on public.educations
  for delete to authenticated using ((select auth.uid()) = profile_id);

create policy "a'zolar lentani ko'radi" on public.posts
  for select to authenticated using (true);
create policy "o'z nomidan yozadi" on public.posts
  for insert to authenticated with check ((select auth.uid()) = author_id);
create policy "o'z postini yoki admin o'chiradi" on public.posts
  for delete to authenticated using ((select auth.uid()) = author_id or (select public.is_admin()));

create policy "a'zolar imkoniyatlarni ko'radi" on public.opportunities
  for select to authenticated using (true);
create policy "faqat admin qo'shadi" on public.opportunities
  for insert to authenticated with check ((select public.is_admin()));
create policy "faqat admin tahrirlaydi" on public.opportunities
  for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));
create policy "faqat admin o'chiradi" on public.opportunities
  for delete to authenticated using ((select public.is_admin()));

create index opportunities_created_by_idx on public.opportunities (created_by);
create index posts_author_idx on public.posts (author_id);
