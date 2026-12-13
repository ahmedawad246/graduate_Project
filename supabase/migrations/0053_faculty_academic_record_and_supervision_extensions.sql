-- 0053: faculty academic-record fields the Faculty screen already has slots for (forward-only).
--
-- Scope is deliberately narrow. 0047 already owns graduation_projects and graduation_project_students,
-- and nothing here touches them, their policies, their triggers or their seed rows.
--
-- The only gap left from the faculty-screen split is the academic record: the app has empty slots for
-- college, degree and hired year, and faculty_academic_records has had no columns for them since 0034.
-- All three are added nullable, so every existing row (including the synthetic cohort) stays valid and
-- the read contract from 0034 is unchanged: service-role writes, and a doctor still reads only her own row.

alter table public.faculty_academic_records
  add column if not exists college text,
  add column if not exists degree text,
  add column if not exists hired_year smallint;

alter table public.faculty_academic_records
  drop constraint if exists faculty_academic_records_college_check,
  drop constraint if exists faculty_academic_records_degree_check,
  drop constraint if exists faculty_academic_records_hired_year_check;

alter table public.faculty_academic_records
  add constraint faculty_academic_records_college_check
    check (college is null or length(btrim(college)) between 1 and 120),
  add constraint faculty_academic_records_degree_check
    check (degree is null or length(btrim(degree)) between 1 and 120),
  add constraint faculty_academic_records_hired_year_check
    check (hired_year is null or hired_year between 1970 and 2100);

comment on column public.faculty_academic_records.college is
  'Faculty college as displayed by the faculty screen. Nullable until an institution provider or an administrator supplies it.';
comment on column public.faculty_academic_records.degree is
  'Highest academic degree label (for example PhD, MSc). Free text, display only.';
comment on column public.faculty_academic_records.hired_year is
  'Calendar year the faculty member joined the institution. Display only, not a verification claim.';
