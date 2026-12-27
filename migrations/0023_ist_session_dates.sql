-- Align PS5 session date boundaries (started_at) to Asia/Kolkata (IST).
-- Preserves migration 0020: finished_at (beaten date) is never overwritten.

create or replace function savestate_ist_date(raw text)
returns date
language sql
stable
as $$
  select case
    when raw ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}[T ]'
      then (raw::timestamptz at time zone 'Asia/Kolkata')::date
    when raw ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
      then raw::date
    else null
  end
$$;

create or replace function savestate_sync_ps5_session_dates()
returns trigger
language plpgsql
as $$
begin
  with matched_library as (
    select ge.id
      from game_entries ge
      join lateral (
        select t.name
          from playstation_titles t
         where t.platform = case
           when new.title_id like 'PPSA%' then 'ps5'
           when new.title_id like 'CUSA%' then 'ps4'
           else ''
         end
           and t.title_id = new.title_id
           and t.is_game = true
         order by case t.region
           when 'IN' then 0 when 'AS' then 1 when 'EP' then 2
           when 'UP' then 3 when 'JP' then 4 when 'HP' then 5 else 6
         end
         limit 1
      ) t on regexp_replace(lower(ge.title), '[^a-z0-9]+', '', 'g') =
             regexp_replace(lower(t.name), '[^a-z0-9]+', '', 'g')
     where ge.user_id = new.user_id
     limit 1
  ), session_bounds as (
    select min(savestate_ist_date(e.created_date)) as first_session
      from ps5_activity_events e
     where e.user_id = new.user_id
       and e.title_id = new.title_id
  )
  update game_entries ge
     set started_at = session_bounds.first_session,
         updated_at = now()
    from matched_library, session_bounds
   where ge.id = matched_library.id
     and session_bounds.first_session is not null;

  return new;
end;
$$;

create or replace function savestate_sync_library_entry_ps5_dates()
returns trigger
language plpgsql
as $$
begin
  if pg_trigger_depth() > 1 then
    return new;
  end if;

  with matched_activity as (
    select min(savestate_ist_date(e.created_date)) as first_session
      from ps5_activity_events e
      join lateral (
        select t.name
          from playstation_titles t
         where t.platform = case
           when e.title_id like 'PPSA%' then 'ps5'
           when e.title_id like 'CUSA%' then 'ps4'
           else ''
         end
           and t.title_id = e.title_id
           and t.is_game = true
         order by case t.region
           when 'IN' then 0 when 'AS' then 1 when 'EP' then 2
           when 'UP' then 3 when 'JP' then 4 when 'HP' then 5 else 6
         end
         limit 1
      ) t on regexp_replace(lower(new.title), '[^a-z0-9]+', '', 'g') =
             regexp_replace(lower(t.name), '[^a-z0-9]+', '', 'g')
     where e.user_id = new.user_id
  )
  update game_entries ge
     set started_at = matched_activity.first_session,
         updated_at = now()
    from matched_activity
   where ge.id = new.id
     and matched_activity.first_session is not null;

  return new;
end;
$$;

-- Backfill started_at in IST for existing matched games (leaves finished_at untouched).
with matches as (
  select ge.id,
         min(savestate_ist_date(e.created_date)) as first_session
    from game_entries ge
    join ps5_activity_events e
      on e.user_id = ge.user_id
    join lateral (
      select t.name
        from playstation_titles t
       where t.platform = case
         when e.title_id like 'PPSA%' then 'ps5'
         when e.title_id like 'CUSA%' then 'ps4'
         else ''
       end
         and t.title_id = e.title_id
         and t.is_game = true
       order by case t.region
         when 'IN' then 0 when 'AS' then 1 when 'EP' then 2
         when 'UP' then 3 when 'JP' then 4 when 'HP' then 5 else 6
       end
       limit 1
    ) t on regexp_replace(lower(ge.title), '[^a-z0-9]+', '', 'g') =
           regexp_replace(lower(t.name), '[^a-z0-9]+', '', 'g')
   group by ge.id
)
update game_entries ge
   set started_at = matches.first_session,
       updated_at = now()
  from matches
 where ge.id = matches.id
   and matches.first_session is not null
   and ge.started_at is distinct from matches.first_session;
