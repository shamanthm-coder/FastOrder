-- FastOrder core schema (menu, orders, bills) + RLS for single-venue MVP.

-- Menu
create table if not exists public.menu_items (
  id text primary key,
  name text not null,
  kannada_name text not null default '',
  menu_section text not null,
  category text not null,
  description text not null default '',
  asset_image text not null,
  is_available boolean not null default true,
  stock_remaining int not null default 99,
  sort_order int not null default 0,
  updated_at timestamptz not null default now()
);

create table if not exists public.price_options (
  id uuid primary key default gen_random_uuid(),
  menu_item_id text not null references public.menu_items(id) on delete cascade,
  label text not null default '',
  amount int,
  display_text text,
  sort_order int not null default 0
);

create index if not exists price_options_menu_item_id_idx
  on public.price_options(menu_item_id);

-- Kitchen orders
create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  table_number int not null check (table_number between 1 and 99),
  order_number int not null,
  placed_at timestamptz not null default now(),
  is_served boolean not null default false,
  prep_minutes int,
  prep_started_at timestamptz
);

create table if not exists public.order_lines (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  line_key text not null,
  name text not null,
  qty int not null check (qty > 0),
  unit_price int not null default 0,
  customization text
);

create index if not exists orders_table_number_idx on public.orders(table_number);
create index if not exists orders_placed_at_idx on public.orders(placed_at desc);
create index if not exists order_lines_order_id_idx on public.order_lines(order_id);

-- Table bills
create table if not exists public.table_bills (
  id uuid primary key default gen_random_uuid(),
  table_number int not null check (table_number between 1 and 99),
  order_number int not null,
  created_at timestamptz not null default now(),
  is_paid boolean not null default false,
  paid_at timestamptz
);

create table if not exists public.bill_lines (
  id uuid primary key default gen_random_uuid(),
  bill_id uuid not null references public.table_bills(id) on delete cascade,
  line_key text not null,
  name text not null,
  qty int not null check (qty > 0),
  unit_price int not null default 0,
  customization text
);

create index if not exists table_bills_table_number_idx on public.table_bills(table_number);
create index if not exists table_bills_is_paid_idx on public.table_bills(is_paid);
create index if not exists bill_lines_bill_id_idx on public.bill_lines(bill_id);

-- RLS
alter table public.menu_items enable row level security;
alter table public.price_options enable row level security;
alter table public.orders enable row level security;
alter table public.order_lines enable row level security;
alter table public.table_bills enable row level security;
alter table public.bill_lines enable row level security;

-- Single-venue MVP: anon role can read/write (tighten with auth later).
do $$
declare
  t text;
begin
  foreach t in array array[
    'menu_items', 'price_options', 'orders', 'order_lines', 'table_bills', 'bill_lines'
  ]
  loop
    execute format('drop policy if exists "fast_order_anon_all" on public.%I', t);
    execute format(
      'create policy "fast_order_anon_all" on public.%I for all to anon, authenticated using (true) with check (true)',
      t
    );
  end loop;
end $$;

-- Realtime
do $$
begin
  alter publication supabase_realtime add table public.menu_items;
exception when duplicate_object then null;
end $$;

do $$
begin
  alter publication supabase_realtime add table public.price_options;
exception when duplicate_object then null;
end $$;

do $$
begin
  alter publication supabase_realtime add table public.orders;
exception when duplicate_object then null;
end $$;

do $$
begin
  alter publication supabase_realtime add table public.order_lines;
exception when duplicate_object then null;
end $$;

do $$
begin
  alter publication supabase_realtime add table public.table_bills;
exception when duplicate_object then null;
end $$;

do $$
begin
  alter publication supabase_realtime add table public.bill_lines;
exception when duplicate_object then null;
end $$;
