-- Academic calendars published by the Backbench admin, one row per
-- (campus, semester). Every student's app downloads these read-only.
--
-- How to use: paste this whole file into the Supabase dashboard's SQL editor
-- and run it once.
--
-- Who can do what:
--   * Anyone (the app's public "anon" key, or a signed-in user) can only READ.
--   * Nobody can insert, update or delete through the API: there are no write
--     policies, and with Row Level Security on, no policy means no access.
--   * The admin's publish command (tools/calendar/publish.dart) uses the
--     service-role key, which bypasses Row Level Security, so it can write.
--     Keep that key on your Mac only; never put it in the app or in git.

create table if not exists public.academic_calendars (
  id           bigint generated always as identity primary key,
  campus       text        not null,
  semester     text        not null,
  version      int         not null,
  start_date   date        not null,
  end_date     date        not null,
  -- The full PublishedCalendar JSON (events etc.).
  data         jsonb       not null,
  published_at timestamptz not null default now(),
  unique (campus, semester)
);

alter table public.academic_calendars enable row level security;

drop policy if exists "calendars are readable by everyone" on public.academic_calendars;
create policy "calendars are readable by everyone"
  on public.academic_calendars
  for select
  to anon, authenticated
  using (true);
