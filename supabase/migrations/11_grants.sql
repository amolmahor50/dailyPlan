-- 11. Grant schema, table, and function privileges to authenticated users (RLS still enforces row-level isolation)
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;
grant usage, select on all sequences in schema public to authenticated;
grant execute on function public.is_admin() to authenticated;

alter default privileges in schema public
  grant select, insert, update, delete on tables to authenticated;
