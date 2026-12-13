-- Synthetic company profile sector and city for local demos. LOCAL ONLY.
--
-- The company profile screen reads name, sector, city, website, description. No company seed exists in
-- this repo: companies are created at runtime through create_company(), so this file fills the two new
-- 0054 columns on whatever demo companies already exist. It never inserts a company.
--
-- Same session guard as supabase/seed/04_university_accounts.sql: it refuses to run unless the local
-- runner sets app.synthetic_seed_allowed=local-only, and it refuses to run before any company exists.
--
-- Run it with:
--   psql "$DB_URL" -X -v ON_ERROR_STOP=1 \
--     -c "select set_config('app.synthetic_seed_allowed','local-only',false)" \
--     -f supabase/seed/06_company_profile_sector_and_city.sql
--
-- Idempotent: only null columns are written, so a second run changes nothing. Display data only.

do $guard$ begin
  if current_setting('app.synthetic_seed_allowed', true) is distinct from 'local-only' then
    raise exception 'SYNTHETIC_COMPANY_PROFILE_SEED_REQUIRES_LOCAL_GUARD';
  end if;
  if not exists (select 1 from public.companies) then
    raise exception 'COMPANY_PROFILE_SEED_REQUIRES_A_COMPANY: create a demo company first (create_company)';
  end if;
end $guard$;

begin;

-- Name-aware values so a demo reads sensibly, with a deterministic hash fallback for other names.
update public.companies c
   set sector = coalesce(c.sector, v.sector),
       city = coalesce(c.city, v.city)
  from (
    select id,
           case
             when name ilike '%bank%' then 'Banking'
             when name ilike '%health%' or name ilike '%clinic%' or name ilike '%medical%'
               or name ilike '%pharma%' then 'Healthcare'
             when name ilike '%logistic%' or name ilike '%shipping%' or name ilike '%transport%' then 'Logistics'
             when name ilike '%school%' or name ilike '%academy%' or name ilike '%university%'
               or name ilike '%learning%' then 'Education'
             when name ilike '%software%' or name ilike '%tech%' or name ilike '%digital%'
               or name ilike '%labs%' or name ilike '%systems%' then 'Technology'
             else (array['Technology','Banking','Healthcare','Logistics','Education'])
                    [1 + ((hashtext(name)::bigint % 5 + 5) % 5)]
           end as sector,
           case
             when name ilike '%cairo%' then 'Cairo'
             when name ilike '%alex%' then 'Alexandria'
             when name ilike '%giza%' then 'Giza'
             else (array['Cairo','Alexandria','Giza','New Cairo','6th of October'])
                    [1 + ((hashtext(name || ':city')::bigint % 5 + 5) % 5)]
           end as city
      from public.companies
  ) v
 where c.id = v.id
   and (c.sector is null or c.city is null);

do $verify$ begin
  if exists (select 1 from public.companies where sector is null or city is null) then
    raise exception 'COMPANY_PROFILE_SEED_LEFT_NULLS';
  end if;
end $verify$;

commit;
