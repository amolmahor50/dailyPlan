-- 10. Make due_date optional on lendings, borrowings, and splits
alter table public.lendings alter column due_date drop not null;
alter table public.borrowings alter column due_date drop not null;
alter table public.splits alter column due_date drop not null;
