-- Schedule when a menu item becomes orderable.

alter table public.menu_items
  add column if not exists available_at timestamptz;
