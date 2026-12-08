-- Optional: run in Supabase SQL Editor to enable full app health probe.
create table if not exists public.health_check (
  id int primary key default 1,
  ok boolean not null default true,
  checked_at timestamptz not null default now()
);

insert into public.health_check (id, ok)
values (1, true)
on conflict (id) do nothing;

alter table public.health_check enable row level security;

drop policy if exists "health_check_read_anon" on public.health_check;
create policy "health_check_read_anon"
  on public.health_check
  for select
  to anon, authenticated
  using (true);
