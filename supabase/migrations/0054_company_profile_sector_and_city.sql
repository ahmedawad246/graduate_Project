-- 0054: company profile sector and city (forward-only).
--
-- The company profile screen reads name, sector, city, website, description, role and verification
-- history. Everything but sector and city already exists on public.companies; the app derives the
-- avatar initial from name, and the history comes from company_verification_history.
--
-- This adds the two missing nullable columns and nothing else: no logo, no size, no contact fields,
-- and no new endpoint (the dashboard's four numbers are computed in the app from existing tables).
-- Existing rows, grants and policies are unchanged: members and platform admins still read the row
-- through companies_select_members, and writes remain service-role only.

alter table public.companies
  add column if not exists sector text,
  add column if not exists city text;

alter table public.companies
  drop constraint if exists companies_sector_check,
  drop constraint if exists companies_city_check;

alter table public.companies
  add constraint companies_sector_check
    check (sector is null or length(btrim(sector)) between 2 and 80),
  add constraint companies_city_check
    check (city is null or length(btrim(city)) between 2 and 80);

comment on column public.companies.sector is
  'Company sector as displayed on the company profile screen (for example Technology, Banking). Free text, display only.';
comment on column public.companies.city is
  'City the company is based in, as displayed on the company profile screen. Free text, display only.';
