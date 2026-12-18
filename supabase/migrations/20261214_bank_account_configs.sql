alter table public.accounts
  add column bank_code text,
  add column gmail_sender text,
  add column account_suffix text,
  add column bank_sync_enabled boolean not null default true,
  add column balance_observed_at timestamptz,
  add constraint accounts_bank_config_check check (
    (bank_code is null and gmail_sender is null and account_suffix is null)
    or (
      bank_code is not null
      and bank_code in ('golomt', 'khan', 'tdb', 'xac', 'state', 'other')
      and name <> 'Gmail imports'
      and char_length(btrim(name)) between 1 and 60
      and currency = 'MNT'
      and gmail_sender is not null
      and gmail_sender ~ '^[a-z0-9][a-z0-9._+%-]{0,63}@([a-z0-9-]+\.)+[a-z0-9-]+$'
      and char_length(gmail_sender) <= 254
      and (account_suffix is null or account_suffix ~ '^[0-9]{4}$')
    )
  );

create unique index accounts_bank_email_match_key
  on public.accounts (user_id, gmail_sender, coalesce(account_suffix, ''))
  where bank_code is not null;

create function public.save_configured_gmail_sync(
  p_user_id uuid,
  p_started_at timestamptz,
  p_gmail_email text,
  p_query text,
  p_messages_scanned integer,
  p_accounts jsonb,
  p_transactions jsonb
)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  account_count integer;
begin
  if auth.uid() is null or p_user_id is distinct from auth.uid() then
    raise exception 'The signed-in user changed during sync.';
  end if;

  perform a.id from public.accounts a
  where a.user_id = p_user_id and a.bank_code is not null and a.bank_sync_enabled
  order by a.id for update;
  get diagnostics account_count = row_count;

  if account_count = 0 or account_count <> jsonb_array_length(p_accounts)
    or account_count <> (
      select count(distinct a.id)
      from jsonb_to_recordset(p_accounts) as scanned(id uuid, revision timestamptz)
      join public.accounts a on a.id = scanned.id and a.updated_at = scanned.revision
      where a.user_id = p_user_id and a.bank_code is not null and a.bank_sync_enabled
    ) then
    raise exception 'Bank accounts changed during sync. Sync again.';
  end if;

  if exists (
    select 1 from jsonb_to_recordset(p_transactions) as tx(account_id uuid)
    where not exists (
      select 1 from jsonb_to_recordset(p_accounts) as scanned(id uuid)
      where scanned.id = tx.account_id
    )
  ) then
    raise exception 'The import contains a transaction for an account outside this sync.';
  end if;

  insert into public.transactions as existing (
    user_id, account_id, gmail_message_id, merchant_name, description,
    amount, currency, category, transacted_at, source, email_subject,
    email_sender, email_snippet
  )
  select p_user_id, tx.account_id, tx.gmail_message_id, tx.merchant_name,
    tx.description, tx.amount, 'MNT', tx.category, tx.transacted_at,
    'gmail', tx.email_subject, tx.email_sender, tx.email_snippet
  from jsonb_to_recordset(p_transactions) as tx(
    account_id uuid, gmail_message_id text, merchant_name text, description text,
    amount numeric, category text, transacted_at timestamptz, email_subject text,
    email_sender text, email_snippet text
  )
  order by tx.gmail_message_id
  on conflict (user_id, gmail_message_id) do update set
    account_id = excluded.account_id,
    merchant_name = excluded.merchant_name,
    description = excluded.description,
    amount = excluded.amount,
    currency = excluded.currency,
    category = excluded.category,
    transacted_at = excluded.transacted_at,
    email_subject = excluded.email_subject,
    email_sender = excluded.email_sender,
    email_snippet = excluded.email_snippet
  where existing.source = 'gmail';

  update public.accounts a
  set current_balance = case
        when scanned.observed_at is not null and scanned.balance is not null
          and (a.balance_observed_at is null or scanned.observed_at > a.balance_observed_at)
        then scanned.balance else a.current_balance end,
      balance_observed_at = case when scanned.balance is not null
        then greatest(scanned.observed_at, a.balance_observed_at)
        else a.balance_observed_at end,
      last_synced_at = greatest(a.last_synced_at, p_started_at)
  from jsonb_to_recordset(p_accounts) as scanned(
    id uuid, balance numeric, observed_at timestamptz
  )
  where a.id = scanned.id and a.user_id = p_user_id;

  insert into public.sync_state as existing (
    user_id, gmail_email, search_query, last_sync_at, sync_status,
    last_error, messages_scanned, updated_at
  )
  values (p_user_id, p_gmail_email, p_query, p_started_at, 'success', null,
    p_messages_scanned, now())
  on conflict (user_id) do update set
    gmail_email = excluded.gmail_email,
    search_query = excluded.search_query,
    last_sync_at = excluded.last_sync_at,
    sync_status = excluded.sync_status,
    last_error = excluded.last_error,
    messages_scanned = excluded.messages_scanned,
    updated_at = excluded.updated_at
  where existing.last_sync_at is null or existing.last_sync_at <= p_started_at;
end;
$$;

revoke execute on function public.save_configured_gmail_sync(
  uuid, timestamptz, text, text, integer, jsonb, jsonb
) from public, anon;
grant execute on function public.save_configured_gmail_sync(
  uuid, timestamptz, text, text, integer, jsonb, jsonb
) to authenticated;

notify pgrst, 'reload schema';
