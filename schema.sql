-- Money Tracker: single-user private finance schema.
-- Run once in the Supabase SQL Editor for a NEW project.
create extension if not exists pgcrypto;
do $$ begin
  create type public.tx_type as enum ('income','expense');
exception when duplicate_object then null; end $$;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  created_at timestamptz not null default now()
);

create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  date date not null,
  description text not null,
  category text not null default 'Other',
  type public.tx_type not null,
  amount numeric(14,2) not null check (amount > 0),
  account_name text not null default 'Cash on Hand',
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.receipts (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  receipt_no text not null,
  receipt_date date not null,
  payer text not null,
  payee text not null,
  purpose text not null,
  amount numeric(14,2) not null check (amount > 0),
  payment_method text not null,
  notes text,
  family_label text default 'Personal',
  created_at timestamptz not null default now(),
  unique(owner_id, receipt_no)
);

create table if not exists public.accounts (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null,
  institution text,
  account_type text not null default 'cash',
  opening_balance numeric(14,2) not null default 0,
  archived boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.savings_goals (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null,
  target_amount numeric(14,2) not null check (target_amount > 0),
  target_date date,
  created_at timestamptz not null default now()
);
create table if not exists public.savings_entries (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  goal_id uuid not null references public.savings_goals(id) on delete cascade,
  entry_type text not null check (entry_type in ('deposit','withdrawal')),
  amount numeric(14,2) not null check (amount > 0),
  entry_date date not null,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.debts (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  creditor text not null,
  category text not null,
  original_amount numeric(14,2) not null check (original_amount > 0),
  interest_rate numeric(7,4) not null default 0,
  due_date date,
  notes text,
  created_at timestamptz not null default now()
);
create table if not exists public.debt_payments (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  debt_id uuid not null references public.debts(id) on delete cascade,
  payment_date date not null,
  principal numeric(14,2) not null default 0,
  interest numeric(14,2) not null default 0,
  fees numeric(14,2) not null default 0,
  notes text,
  created_at timestamptz not null default now(),
  check (principal >= 0 and interest >= 0 and fees >= 0)
);

create table if not exists public.budgets (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  category text not null,
  period_start date not null,
  period_end date not null,
  amount numeric(14,2) not null check (amount > 0),
  created_at timestamptz not null default now(),
  check (period_end >= period_start)
);
create table if not exists public.paydays (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  payday_date date not null,
  description text not null default 'Payday',
  expected_amount numeric(14,2) not null default 0,
  actual_amount numeric(14,2),
  status text not null default 'planned',
  created_at timestamptz not null default now()
);
create table if not exists public.payday_allocations (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  payday_id uuid not null references public.paydays(id) on delete cascade,
  category text not null,
  amount numeric(14,2) not null check (amount >= 0),
  created_at timestamptz not null default now()
);
create table if not exists public.recurring_rules (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  description text not null,
  type public.tx_type not null,
  amount numeric(14,2) not null check (amount > 0),
  category text not null,
  frequency text not null,
  next_occurrence date not null,
  end_date date,
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.recurring_occurrences (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  rule_id uuid not null references public.recurring_rules(id) on delete cascade,
  occurrence_date date not null,
  transaction_id uuid references public.transactions(id),
  created_at timestamptz not null default now(),
  unique(rule_id, occurrence_date)
);
create table if not exists public.bills (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null,
  provider text,
  amount numeric(14,2) not null default 0,
  due_date date not null,
  frequency text not null default 'monthly',
  status text not null default 'upcoming',
  created_at timestamptz not null default now()
);
create table if not exists public.reminders (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  title text not null,
  remind_at timestamptz not null,
  related_bill_id uuid references public.bills(id) on delete cascade,
  completed boolean not null default false,
  created_at timestamptz not null default now()
);
create table if not exists public.activity_logs (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  action text not null,
  entity_type text not null,
  entity_id uuid,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- Every user can access only their own records. Enable RLS on all personal tables.
do $$ declare t text; begin
  foreach t in array array['profiles','transactions','receipts','accounts','savings_goals','savings_entries','debts','debt_payments','budgets','paydays','payday_allocations','recurring_rules','recurring_occurrences','bills','reminders','activity_logs'] loop
    execute format('alter table public.%I enable row level security', t);
  end loop;
end $$;

drop policy if exists profiles_select_own on public.profiles;
create policy profiles_select_own on public.profiles for select using (id = auth.uid());
drop policy if exists profiles_insert_own on public.profiles;
create policy profiles_insert_own on public.profiles for insert with check (id = auth.uid());
drop policy if exists profiles_update_own on public.profiles;
create policy profiles_update_own on public.profiles for update using (id = auth.uid()) with check (id = auth.uid());

do $$ declare t text; begin
  foreach t in array array['transactions','receipts','accounts','savings_goals','savings_entries','debts','debt_payments','budgets','paydays','payday_allocations','recurring_rules','recurring_occurrences','bills','reminders','activity_logs'] loop
    execute format('drop policy if exists %I on public.%I', t || '_select_own', t);
    execute format('create policy %I on public.%I for select using (owner_id = auth.uid())', t || '_select_own', t);
    execute format('drop policy if exists %I on public.%I', t || '_insert_own', t);
    execute format('create policy %I on public.%I for insert with check (owner_id = auth.uid())', t || '_insert_own', t);
    execute format('drop policy if exists %I on public.%I', t || '_update_own', t);
    execute format('create policy %I on public.%I for update using (owner_id = auth.uid()) with check (owner_id = auth.uid())', t || '_update_own', t);
    execute format('drop policy if exists %I on public.%I', t || '_delete_own', t);
    execute format('create policy %I on public.%I for delete using (owner_id = auth.uid())', t || '_delete_own', t);
  end loop;
end $$;

create index if not exists transactions_owner_date_idx on public.transactions(owner_id, date desc);
create index if not exists receipts_owner_created_idx on public.receipts(owner_id, created_at desc);
create index if not exists bills_owner_due_date_idx on public.bills(owner_id, due_date);

-- Note: this starter schema secures single-user ownership. Full scheduled jobs,
-- ledger-based balances, and the remaining UI workflows still require implementation.
