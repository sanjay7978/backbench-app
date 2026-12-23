-- Course syllabi, one row per VIT course code. Every student's app downloads
-- the ones in their own timetable, read-only.
--
-- How to use: paste this whole file into the Supabase dashboard's SQL editor
-- and run it once. Fill it with tools/syllabi/publish.py.
--
-- Who can do what: as in academic_calendars.sql. Anyone can read; nobody can
-- write through the API except the admin's publish command, which uses the
-- service-role key. Keep that key on your Mac only.

create table if not exists public.course_syllabi (
  course_code  text        primary key check (course_code ~ '^[A-Z]{4}[0-9]{3}[A-Z]$'),
  -- Goes up when the text changes, so apps know to download it again.
  version      int         not null default 1,
  -- The text of the syllabus PDF; the app finds the modules and topics in it.
  syllabus     text        not null check (length(syllabus) between 1 and 20000),
  published_at timestamptz not null default now()
);

alter table public.course_syllabi enable row level security;

drop policy if exists "syllabi are readable by everyone" on public.course_syllabi;
create policy "syllabi are readable by everyone"
  on public.course_syllabi
  for select
  to anon, authenticated
  using (true);

revoke all on public.course_syllabi from anon, authenticated;
grant select on public.course_syllabi to anon, authenticated;
grant select, insert, update on public.course_syllabi to service_role;
