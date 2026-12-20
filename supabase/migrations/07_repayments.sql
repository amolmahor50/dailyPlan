-- 7. Repayments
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
