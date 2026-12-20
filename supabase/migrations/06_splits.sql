-- 6. Splits (Shared Expenses)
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
