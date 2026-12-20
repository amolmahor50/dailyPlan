-- 5. Borrowings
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
