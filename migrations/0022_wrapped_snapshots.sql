-- Immutable/provisional per-user, per-year Wrapped snapshots.
-- Open & updating 15 Dec Y..7 Jan Y+1 (IST); locked at 00:00 IST on 8 Jan Y+1.
-- Late new sessions recalculate playtime-derived stats while keeping theme & saved art/names.
create table if not exists wrapped_snapshots (
  user_id text not null references "user" ("id") on delete cascade,
  year integer not null check (year >= 2000 and year <= 2100),
  schema_version integer not null default 2,
  theme_id text not null,
  status text not null check (status in ('provisional', 'locked')),
  payload jsonb not null,
  computed_at timestamptz not null default now(),
  locked_at timestamptz,
  primary key (user_id, year)
);

create index if not exists wrapped_snapshots_user_year_idx
  on wrapped_snapshots (user_id, year desc);
