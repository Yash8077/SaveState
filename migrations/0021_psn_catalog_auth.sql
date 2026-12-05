-- One global row for the GitHub Action's PSN catalog session.
-- The app never stores the NPSSO. minted_at is when this server first
-- saw the current credential fingerprint.

create table if not exists psn_catalog_auth (
  id boolean primary key default true check (id),
  status text not null check (status in ('ok', 'failed')),
  credential_fingerprint text,
  minted_at timestamptz,
  expires_at timestamptz,
  last_ok_at timestamptz,
  last_checked_at timestamptz not null default now(),
  last_error_at timestamptz,
  last_error text,
  updated_at timestamptz not null default now()
);
