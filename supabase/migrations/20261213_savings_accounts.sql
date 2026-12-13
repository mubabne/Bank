create table if not exists public.savings_accounts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  name text not null check (char_length(btrim(name)) between 1 and 60),
  goal_type text not null check (goal_type in ('amount', 'percent')),
  goal_amount numeric(18, 2) check (goal_amount is null or goal_amount > 0),
  goal_percent numeric(5, 2)
    check (goal_percent is null or (goal_percent > 0 and goal_percent <= 100)),
  target_date date,
  currency text not null default 'MNT' check (char_length(currency) = 3),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, user_id),
  check (
    (goal_type = 'amount' and goal_amount is not null)
    or (goal_type = 'percent' and goal_percent is not null)
  )
);

create table if not exists public.savings_entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  savings_account_id uuid not null,
  amount numeric(18, 2) not null check (amount <> 0),
  note text check (note is null or char_length(note) <= 120),
  created_at timestamptz not null default now(),
  foreign key (savings_account_id, user_id)
    references public.savings_accounts (id, user_id) on delete cascade
);

create index if not exists savings_accounts_user_id_idx
  on public.savings_accounts (user_id);

create index if not exists savings_entries_account_idx
  on public.savings_entries (savings_account_id, user_id, created_at desc);

create index if not exists savings_entries_user_id_idx
  on public.savings_entries (user_id);

alter table public.savings_accounts enable row level security;
alter table public.savings_entries enable row level security;

drop policy if exists "users manage their savings accounts"
  on public.savings_accounts;
create policy "users manage their savings accounts"
on public.savings_accounts
for all
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

drop policy if exists "users manage their savings entries"
  on public.savings_entries;
create policy "users manage their savings entries"
on public.savings_entries
for all
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

revoke all on public.savings_accounts from anon;
revoke all on public.savings_entries from anon;

grant select, insert, update, delete on public.savings_accounts to authenticated;
grant select, insert, update, delete on public.savings_entries to authenticated;

notify pgrst, 'reload schema';
