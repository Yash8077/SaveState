-- User-chosen overrides mapping a PlayStation title (platform, title_id) to a
-- catalog game, so mis-linked PS5 activity or trophy entries can be corrected.
create table if not exists ps5_title_links (
  user_id text not null references "user" ("id") on delete cascade,
  platform text not null check (platform in ('ps4', 'ps5')),
  title_id text not null,
  catalog_id text not null,
  title text not null,
  cover_url text,
  header_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (user_id, platform, title_id)
);

create index if not exists ps5_title_links_user_catalog_idx
  on ps5_title_links (user_id, catalog_id);
