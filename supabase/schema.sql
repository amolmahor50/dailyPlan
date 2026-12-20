-- LendLedger Supabase Schema & Row Level Security (RLS)
-- Run this script in your Supabase Project -> SQL Editor.

-- ---------------------------------------------------------------------------
-- 1. Profiles
-- ---------------------------------------------------------------------------
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null default '',
  email text not null default '',
  phone text not null default '',
  role text not null default 'Personal Finance & Lending',
  app_role text not null default 'user' check (app_role in ('admin', 'user')),
  plan text not null default 'free' check (plan in ('free', 'pro', 'enterprise')),
  is_active boolean not null default true,
  bio text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and app_role = 'admin'
  );
$$;

drop policy if exists "Users can view own profile" on public.profiles;
create policy "Users can view own profile"
  on public.profiles for select
  using (auth.uid() = id or public.is_admin());

drop policy if exists "Users can insert own profile" on public.profiles;
create policy "Users can insert own profile"
  on public.profiles for insert
  with check (auth.uid() = id);

drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile"
  on public.profiles for update
  using (auth.uid() = id or public.is_admin())
  with check (auth.uid() = id or public.is_admin());

-- ---------------------------------------------------------------------------
-- 2. App Settings
-- ---------------------------------------------------------------------------
create table if not exists public.app_settings (
  user_id uuid primary key references auth.users(id) on delete cascade,
  currency_code text not null default 'INR',
  date_format text not null default 'dd/MM/yyyy',
  theme_mode text not null default 'system',
  show_overdue_alerts boolean not null default true,
  default_interest_type text not null default 'simple',
  default_interest_rate double precision not null default 10.0,
  updated_at timestamptz not null default now()
);

alter table public.app_settings enable row level security;

drop policy if exists "Users can manage own settings" on public.app_settings;
create policy "Users can manage own settings"
  on public.app_settings for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------------
-- 3. People (Contacts)
-- ---------------------------------------------------------------------------
create table if not exists public.people (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null,
  phone text not null default '',
  email text not null default '',
  relation text not null default 'other',
  notes text not null default '',
  avatar_color_value bigint not null,
  created_at timestamptz not null default now()
);

create index if not exists people_user_id_idx on public.people(user_id);

alter table public.people enable row level security;

drop policy if exists "Users can manage own people" on public.people;
create policy "Users can manage own people"
  on public.people for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------------
-- 4. Lendings
-- ---------------------------------------------------------------------------
create table if not exists public.lendings (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  person_id text not null references public.people(id) on delete cascade,
  title text not null,
  principal_amount numeric(18, 4) not null,
  interest_rate numeric(10, 4) not null default 0,
  interest_type text not null default 'simple',
  interest_frequency text not null default 'yearly',
  start_date timestamptz not null,
  due_date timestamptz,
  status text not null default 'active',
  notes text not null default '',
  created_at timestamptz not null default now()
);

create index if not exists lendings_user_id_idx on public.lendings(user_id);
create index if not exists lendings_person_id_idx on public.lendings(person_id);

alter table public.lendings enable row level security;

drop policy if exists "Users can manage own lendings" on public.lendings;
create policy "Users can manage own lendings"
  on public.lendings for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------------
-- 5. Borrowings
-- ---------------------------------------------------------------------------
create table if not exists public.borrowings (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  person_id text not null references public.people(id) on delete cascade,
  title text not null,
  principal_amount numeric(18, 4) not null,
  interest_rate numeric(10, 4) not null default 0,
  interest_type text not null default 'simple',
  interest_frequency text not null default 'yearly',
  start_date timestamptz not null,
  due_date timestamptz,
  status text not null default 'active',
  notes text not null default '',
  created_at timestamptz not null default now()
);

create index if not exists borrowings_user_id_idx on public.borrowings(user_id);
create index if not exists borrowings_person_id_idx on public.borrowings(person_id);

alter table public.borrowings enable row level security;

drop policy if exists "Users can manage own borrowings" on public.borrowings;
create policy "Users can manage own borrowings"
  on public.borrowings for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------------
-- 6. Splits (Shared Expenses)
-- ---------------------------------------------------------------------------
create table if not exists public.splits (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  title text not null,
  total_amount numeric(18, 4) not null,
  retained_amount numeric(18, 4) not null default 0,
  split_method text not null default 'equal',
  date timestamptz not null,
  due_date timestamptz,
  participants jsonb not null default '[]'::jsonb,
  entries jsonb not null default '[]'::jsonb,
  notes text not null default '',
  created_at timestamptz not null default now()
);

create index if not exists splits_user_id_idx on public.splits(user_id);

alter table public.splits enable row level security;

drop policy if exists "Users can manage own splits" on public.splits;
create policy "Users can manage own splits"
  on public.splits for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------------
-- 7. Repayments
-- ---------------------------------------------------------------------------
create table if not exists public.repayments (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  target_type text not null,
  target_id text not null,
  person_id text not null,
  participant_id text,
  principal_paid numeric(18, 4) not null default 0,
  interest_paid numeric(18, 4) not null default 0,
  total_paid numeric(18, 4) not null,
  allocation_type text not null,
  payment_method text not null,
  payment_date timestamptz not null,
  reference_note text not null default '',
  created_at timestamptz not null default now()
);

create index if not exists repayments_user_id_idx on public.repayments(user_id);
create index if not exists repayments_target_id_idx on public.repayments(target_id);

alter table public.repayments enable row level security;

drop policy if exists "Users can manage own repayments" on public.repayments;
create policy "Users can manage own repayments"
  on public.repayments for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------------
-- 8. Auto-provision Profile & Settings on User Signup
-- ---------------------------------------------------------------------------
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
declare
  assigned_role text := case
    when lower(coalesce(new.email, '')) = 'amolmahor50@gmail.com' then 'admin'
    else 'user'
  end;
  assigned_plan text := case
    when lower(coalesce(new.email, '')) = 'amolmahor50@gmail.com' then 'enterprise'
    else 'free'
  end;
begin
  insert into public.profiles (id, name, email, app_role, plan, is_active)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'name', split_part(coalesce(new.email, ''), '@', 1)),
    coalesce(new.email, ''),
    assigned_role,
    assigned_plan,
    true
  )
  on conflict (id) do nothing;

  insert into public.app_settings (user_id)
  values (new.id)
  on conflict (user_id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- ---------------------------------------------------------------------------
-- 9. Backfill existing auth.users into profiles & promote admin
-- ---------------------------------------------------------------------------
insert into public.profiles (id, name, email, app_role, plan, is_active)
select
  u.id,
  coalesce(u.raw_user_meta_data->>'name', split_part(coalesce(u.email, ''), '@', 1)),
  coalesce(u.email, ''),
  case when lower(coalesce(u.email, '')) = 'amolmahor50@gmail.com' then 'admin' else 'user' end,
  case when lower(coalesce(u.email, '')) = 'amolmahor50@gmail.com' then 'enterprise' else 'free' end,
  true
from auth.users u
on conflict (id) do update
set
  app_role = case
    when lower(excluded.email) = 'amolmahor50@gmail.com' then 'admin'
    else public.profiles.app_role
  end,
  plan = case
    when lower(excluded.email) = 'amolmahor50@gmail.com' then 'enterprise'
    else public.profiles.plan
  end;

insert into public.app_settings (user_id)
select u.id from auth.users u
on conflict (user_id) do nothing;

-- ---------------------------------------------------------------------------
-- 10. Grant table & schema permissions (RLS enforces row-level isolation)
-- ---------------------------------------------------------------------------
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;
grant usage, select on all sequences in schema public to authenticated;
grant execute on function public.is_admin() to authenticated;

alter default privileges in schema public
  grant select, insert, update, delete on tables to authenticated;
