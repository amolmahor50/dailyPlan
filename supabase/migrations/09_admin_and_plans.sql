-- 9. Upgrade existing profiles table for Roles & Plans and promote amolmahor50@gmail.com to Admin
alter table public.profiles
  add column if not exists app_role text not null default 'user' check (app_role in ('admin', 'user')),
  add column if not exists plan text not null default 'free' check (plan in ('free', 'pro', 'enterprise')),
  add column if not exists is_active boolean not null default true;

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
