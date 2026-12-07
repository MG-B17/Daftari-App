-- Phase 17 — Account Deletion: ensure deleting auth.users cascades cleanly
-- through all cloud backup tables regardless of trigger firing order, and add
-- a private server-only confirmation table (without PII) for idempotent
-- lost-response recovery.

alter table public.backup_customers
  drop constraint if exists fk_backup_customers_batch,
  add constraint fk_backup_customers_batch
    foreign key (user_id, last_batch_id)
    references public.backup_batches (user_id, batch_id)
    on delete cascade;

alter table public.backup_transactions
  drop constraint if exists fk_backup_transactions_customer,
  add constraint fk_backup_transactions_customer
    foreign key (customer_id, user_id)
    references public.backup_customers (id, user_id)
    on delete cascade,
  drop constraint if exists fk_backup_transactions_batch,
  add constraint fk_backup_transactions_batch
    foreign key (user_id, last_batch_id)
    references public.backup_batches (user_id, batch_id)
    on delete cascade;

alter table public.backup_transaction_audit_logs
  drop constraint if exists fk_backup_audit_logs_transaction,
  add constraint fk_backup_audit_logs_transaction
    foreign key (transaction_id, user_id)
    references public.backup_transactions (id, user_id)
    on delete cascade,
  drop constraint if exists fk_backup_audit_logs_batch,
  add constraint fk_backup_audit_logs_batch
    foreign key (user_id, last_batch_id)
    references public.backup_batches (user_id, batch_id)
    on delete cascade;

-- Private server-only confirmation ledger for lost-response recovery after
-- auth.admin.deleteUser succeeds. Stores only the client-generated request_id
-- and a SHA-256 hash of a one-time high-entropy confirmation token (zero PII)
-- with automatic 24-hour expiration. Clients have zero direct access.
create table if not exists public.deleted_account_confirmations (
  request_id uuid primary key,
  token_hash text not null check (pg_catalog.length(token_hash) = 64),
  deleted_at timestamptz not null default pg_catalog.now(),
  expires_at timestamptz not null default (pg_catalog.now() + interval '24 hours')
);

create index if not exists idx_deleted_account_confirmations_expires_at
  on public.deleted_account_confirmations (expires_at);

alter table public.deleted_account_confirmations enable row level security;
alter table public.deleted_account_confirmations force row level security;

revoke all on table public.deleted_account_confirmations from public, anon, authenticated;
