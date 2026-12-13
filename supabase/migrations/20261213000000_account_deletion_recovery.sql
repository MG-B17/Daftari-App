-- Release blocker R2/R3: Two-phase durable account deletion recovery receipts,
-- strict expiry enforcement, scheduled pg_cron cleanup, and health monitoring.
--
-- Apply manually in the Supabase Dashboard SQL Editor or via Supabase CLI.
-- Fully idempotent: safe to run multiple times without duplicating constraints
-- or cron jobs.

-- 1. Extend public.deleted_account_confirmations for two-phase receipts
--    (pending written BEFORE auth.admin.deleteUser, then marked completed with
--    target_user_id cleared to NULL immediately after deletion succeeds).
alter table public.deleted_account_confirmations
  add column if not exists status text not null default 'completed',
  add column if not exists created_at timestamptz not null default pg_catalog.now(),
  add column if not exists target_user_id uuid;

alter table public.deleted_account_confirmations
  alter column deleted_at drop not null,
  alter column deleted_at drop default;

alter table public.deleted_account_confirmations
  drop constraint if exists chk_deleted_account_confirmations_status,
  add constraint chk_deleted_account_confirmations_status
    check (status in ('pending', 'completed')),
  drop constraint if exists chk_deleted_account_confirmations_lifecycle,
  add constraint chk_deleted_account_confirmations_lifecycle
    check (
      (status = 'pending' and deleted_at is null and target_user_id is not null)
      or
      (status = 'completed' and deleted_at is not null and target_user_id is null)
    );

-- Ensure RLS stays enabled and forced with zero client access.
alter table public.deleted_account_confirmations enable row level security;
alter table public.deleted_account_confirmations force row level security;
revoke all on table public.deleted_account_confirmations from public, anon, authenticated;

-- 2. Server-only pruning function executed by pg_cron (deletes expired rows
--    even with zero incoming Edge Function traffic).
create or replace function public.prune_expired_deleted_account_confirmations()
returns bigint
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_deleted_count bigint;
begin
  delete from public.deleted_account_confirmations
  where expires_at <= pg_catalog.now();

  get diagnostics v_deleted_count = row_count;
  return v_deleted_count;
end;
$$;

revoke all on function public.prune_expired_deleted_account_confirmations()
  from public, anon, authenticated;

-- 3. Server-only monitoring function for operators (SQL Editor / service_role)
--    returning receipt backlog and expiry health without exposing any PII.
create or replace function public.deleted_account_confirmations_health()
returns table (
  total_count bigint,
  pending_count bigint,
  completed_count bigint,
  expired_count bigint,
  oldest_expired_at timestamptz
)
language sql
security definer
set search_path = pg_catalog, public
as $$
  select
    pg_catalog.count(*)::bigint as total_count,
    pg_catalog.count(*) filter (where status = 'pending')::bigint as pending_count,
    pg_catalog.count(*) filter (where status = 'completed')::bigint as completed_count,
    pg_catalog.count(*) filter (where expires_at <= pg_catalog.now())::bigint as expired_count,
    pg_catalog.min(expires_at) filter (where expires_at <= pg_catalog.now()) as oldest_expired_at
  from public.deleted_account_confirmations;
$$;

revoke all on function public.deleted_account_confirmations_health()
  from public, anon, authenticated;

-- 4. Idempotent pg_cron job running every 15 minutes to delete expired receipts.
do $$
declare
  v_existing_job_id bigint;
begin
  if exists (
    select 1
    from pg_catalog.pg_available_extensions
    where name = 'pg_cron'
  ) then
    create extension if not exists pg_cron;

    for v_existing_job_id in
      select jobid
      from cron.job
      where jobname = 'prune-expired-deleted-account-confirmations'
    loop
      perform cron.unschedule(v_existing_job_id);
    end loop;

    perform cron.schedule(
      'prune-expired-deleted-account-confirmations',
      '*/15 * * * *',
      'select public.prune_expired_deleted_account_confirmations();'
    );
  end if;
end;
$$;
