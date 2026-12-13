-- Synthetic faculty academic-record values for local development and demos. LOCAL ONLY.
--
-- Apply AFTER `npm run seed:university:local`, which creates the 10 synthetic faculty accounts and
-- their faculty_academic_records rows. Same session guard as supabase/seed/04_university_accounts.sql:
-- this file refuses to run unless the local runner sets app.synthetic_seed_allowed=local-only.
--
-- Run it with:
--   psql "$DB_URL" -X -v ON_ERROR_STOP=1 \
--     -c "select set_config('app.synthetic_seed_allowed','local-only',false)" \
--     -f supabase/seed/05_faculty_academic_record_fields.sql
--
-- Idempotent: a plain update keyed by the seeded phone numbers. Display data only, never a claim of
-- institutional verification.

begin;

do $guard$ begin
  if current_setting('app.synthetic_seed_allowed', true) is distinct from 'local-only' then
    raise exception 'SYNTHETIC_ACADEMIC_RECORD_SEED_REQUIRES_LOCAL_GUARD';
  end if;
end $guard$;

update public.faculty_academic_records f
   set college = v.college,
       degree = v.degree,
       hired_year = v.hired_year::smallint
  from (values
    ('+12125550120', 'كلية الحاسبات والمعلومات', 'PhD', 2009),
    ('+12125550121', 'كلية الحاسبات والمعلومات', 'PhD', 2014),
    ('+12125550122', 'كلية الحاسبات والمعلومات', 'PhD', 2019),
    ('+12125550123', 'كلية الحاسبات والمعلومات', 'MSc', 2017),
    ('+12125550124', 'كلية الحاسبات والمعلومات', 'MSc', 2021),
    ('+12125550125', 'كلية الحاسبات والمعلومات', 'PhD', 2018),
    ('+12125550126', 'كلية الهندسة', 'PhD', 2013),
    ('+12125550127', 'كلية نظم المعلومات', 'PhD', 2007),
    ('+12125550128', 'كلية الحاسبات والمعلومات', 'MSc', 2023),
    ('+12125550129', 'كلية الحاسبات والمعلومات', 'PhD', 2020)
  ) as v(phone, college, degree, hired_year)
  join public.profiles p on p.phone = v.phone
 where f.profile_id = p.id;

do $require_university_seed$ begin
  if (select count(*) from public.faculty_academic_records where college is not null) < 10 then
    raise exception 'ACADEMIC_RECORD_SEED_REQUIRES_UNIVERSITY_SEED: run npm run seed:university:local first';
  end if;
end $require_university_seed$;

commit;
