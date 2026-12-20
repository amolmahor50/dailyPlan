-- 2. App Settings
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
