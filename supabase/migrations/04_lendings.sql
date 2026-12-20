-- 4. Lendings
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
