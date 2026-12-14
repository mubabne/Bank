# Mailance

Mailance is a Flutter personal-finance dashboard that reads bank-notification
emails through the Gmail API with read-only permission.

See [guide.md](guide.md) for Android testing, Google OAuth setup, the recommended
Supabase schema, row-level security policies, and release notes.

## Bank accounts

Apply the [bank account migration](supabase/migrations/20261214_bank_account_configs.sql)
to the app’s Supabase database before using **Accounts → Add bank account**.
Golomt’s alert sender is prefilled. For other banks, copy the sender’s email
address from a transaction alert. When two accounts share a sender, enter the
last four account digits shown in each account’s alerts.

After you add accounts, **Sync inbox** uses the accounts enabled for Gmail sync.
The first sync looks back up to 90 days and links matching alerts to their account.
Other-bank alerts need a labeled MNT transaction amount and a clear income or
expense indicator.
