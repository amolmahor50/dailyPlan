-- 8. Auto-provision Profile & Settings on User Signup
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
