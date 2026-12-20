-- 3. People (Contacts)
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
