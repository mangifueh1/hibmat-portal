-- HIBMAT Portal initial schema
create extension if not exists "pgcrypto";

do $$ begin
  create type user_role as enum ('student', 'teacher', 'administrator');
exception when duplicate_object then null;
end $$;

do $$ begin
  create type upload_status as enum ('draft', 'published', 'failed');
exception when duplicate_object then null;
end $$;

do $$ begin
  create type result_status as enum ('pass', 'fail');
exception when duplicate_object then null;
end $$;

create table if not exists public.faculties (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  code text not null unique,
  description text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.departments (
  id uuid primary key default gen_random_uuid(),
  faculty_id uuid not null references public.faculties(id) on delete restrict,
  name text not null,
  code text not null,
  description text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (faculty_id, code)
);
create index if not exists idx_departments_faculty on public.departments(faculty_id);

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text not null,
  matricule text,
  role user_role not null default 'student',
  faculty_id uuid references public.faculties(id) on delete set null,
  department_id uuid references public.departments(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (matricule)
);
create index if not exists idx_profiles_role on public.profiles(role);
create index if not exists idx_profiles_matricule on public.profiles(matricule);

create table if not exists public.courses (
  id uuid primary key default gen_random_uuid(),
  department_id uuid not null references public.departments(id) on delete restrict,
  course_code text not null,
  course_title text not null,
  credit_value integer not null default 0 check (credit_value >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (department_id, course_code)
);
create index if not exists idx_courses_department on public.courses(department_id);

create table if not exists public.academic_years (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  is_current boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.semesters (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  created_at timestamptz not null default now()
);

create table if not exists public.result_uploads (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid not null default auth.uid() references public.profiles(id) on delete restrict,
  course_id uuid not null references public.courses(id) on delete restrict,
  faculty_id uuid not null references public.faculties(id) on delete restrict,
  department_id uuid not null references public.departments(id) on delete restrict,
  academic_year_id uuid not null references public.academic_years(id) on delete restrict,
  semester_id uuid not null references public.semesters(id) on delete restrict,
  file_name text not null,
  total_records integer not null default 0 check (total_records >= 0),
  valid_records integer not null default 0 check (valid_records >= 0),
  invalid_records integer not null default 0 check (invalid_records >= 0),
  status upload_status not null default 'draft',
  published_at timestamptz,
  created_at timestamptz not null default now()
);
create index if not exists idx_uploads_teacher on public.result_uploads(teacher_id);
create index if not exists idx_uploads_course on public.result_uploads(course_id);
create index if not exists idx_uploads_status on public.result_uploads(status);

create table if not exists public.student_results (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id) on delete restrict,
  matricule text not null,
  course_id uuid not null references public.courses(id) on delete restrict,
  result_upload_id uuid not null references public.result_uploads(id) on delete cascade,
  academic_year_id uuid not null references public.academic_years(id) on delete restrict,
  semester_id uuid not null references public.semesters(id) on delete restrict,
  examination_type text not null default 'regular',
  score numeric(5,2) not null check (score between 0 and 100),
  grade text,
  result_status result_status not null,
  created_at timestamptz not null default now()
);
create unique index if not exists uq_regular_student_result
  on public.student_results(student_id, course_id, academic_year_id, semester_id)
  where examination_type = 'regular';
create index if not exists idx_student_results_student on public.student_results(student_id);
create index if not exists idx_student_results_lookup
  on public.student_results(course_id, academic_year_id, semester_id);

create table if not exists public.result_upload_errors (
  id uuid primary key default gen_random_uuid(),
  upload_id uuid not null references public.result_uploads(id) on delete cascade,
  row_number integer not null,
  matricule text,
  error_message text not null,
  created_at timestamptz not null default now()
);
create index if not exists idx_upload_errors_upload on public.result_upload_errors(upload_id);

create or replace function public.handle_updated_at()
returns trigger language plpgsql security invoker as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists set_faculties_updated_at on public.faculties;
create trigger set_faculties_updated_at before update on public.faculties
for each row execute function public.handle_updated_at();

drop trigger if exists set_departments_updated_at on public.departments;
create trigger set_departments_updated_at before update on public.departments
for each row execute function public.handle_updated_at();

drop trigger if exists set_courses_updated_at on public.courses;
create trigger set_courses_updated_at before update on public.courses
for each row execute function public.handle_updated_at();

drop trigger if exists set_profiles_updated_at on public.profiles;
create trigger set_profiles_updated_at before update on public.profiles
for each row execute function public.handle_updated_at();

create or replace function public.current_user_role()
returns text language sql stable security definer set search_path = public as $$
  select role::text from public.profiles where id = auth.uid();
$$;

create or replace function public.handle_new_auth_user()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  supplied_role text;
begin
  supplied_role := coalesce(new.raw_user_meta_data->>'role', 'student');
  if supplied_role <> 'student' then
    supplied_role := 'student';
  end if;
  insert into public.profiles (id, full_name, email, matricule, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', split_part(new.email, '@', 1)),
    new.email,
    upper(nullif(trim(coalesce(new.raw_user_meta_data->>'matricule', '')), '')),
    'student'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_auth_user();

alter table public.faculties enable row level security;
alter table public.departments enable row level security;
alter table public.profiles enable row level security;
alter table public.courses enable row level security;
alter table public.academic_years enable row level security;
alter table public.semesters enable row level security;
alter table public.result_uploads enable row level security;
alter table public.student_results enable row level security;
alter table public.result_upload_errors enable row level security;

drop policy if exists faculties_read on public.faculties;
create policy faculties_read on public.faculties for select using (auth.uid() is not null);
drop policy if exists faculties_admin_manage on public.faculties;
create policy faculties_admin_manage on public.faculties for all
using (public.current_user_role() = 'administrator')
with check (public.current_user_role() = 'administrator');

drop policy if exists departments_read on public.departments;
create policy departments_read on public.departments for select using (auth.uid() is not null);
drop policy if exists departments_admin_manage on public.departments;
create policy departments_admin_manage on public.departments for all
using (public.current_user_role() = 'administrator')
with check (public.current_user_role() = 'administrator');

drop policy if exists courses_read on public.courses;
create policy courses_read on public.courses for select using (auth.uid() is not null);
drop policy if exists courses_admin_manage on public.courses;
create policy courses_admin_manage on public.courses for all
using (public.current_user_role() = 'administrator')
with check (public.current_user_role() = 'administrator');

drop policy if exists academic_years_read on public.academic_years;
create policy academic_years_read on public.academic_years for select using (auth.uid() is not null);
drop policy if exists academic_years_admin_manage on public.academic_years;
create policy academic_years_admin_manage on public.academic_years for all
using (public.current_user_role() = 'administrator')
with check (public.current_user_role() = 'administrator');

drop policy if exists semesters_read on public.semesters;
create policy semesters_read on public.semesters for select using (auth.uid() is not null);
drop policy if exists semesters_admin_manage on public.semesters;
create policy semesters_admin_manage on public.semesters for all
using (public.current_user_role() = 'administrator')
with check (public.current_user_role() = 'administrator');

drop policy if exists profiles_own_read on public.profiles;
create policy profiles_own_read on public.profiles for select
using (id = auth.uid() or public.current_user_role() = 'administrator');

drop policy if exists profiles_own_update on public.profiles;
create policy profiles_own_update on public.profiles for update
using (id = auth.uid())
with check (
  id = auth.uid()
  and role = (select role from public.profiles where id = auth.uid())
  and matricule = (select matricule from public.profiles where id = auth.uid())
);

drop policy if exists uploads_teacher_read on public.result_uploads;
create policy uploads_teacher_read on public.result_uploads for select
using (
  public.current_user_role() = 'administrator'
  or (public.current_user_role() = 'teacher' and teacher_id = auth.uid())
);

drop policy if exists uploads_teacher_insert on public.result_uploads;
create policy uploads_teacher_insert on public.result_uploads for insert
with check (public.current_user_role() = 'teacher' and teacher_id = auth.uid());

drop policy if exists uploads_teacher_update on public.result_uploads;
create policy uploads_teacher_update on public.result_uploads for update
using (public.current_user_role() = 'teacher' and teacher_id = auth.uid())
with check (public.current_user_role() = 'teacher' and teacher_id = auth.uid());

drop policy if exists student_results_own_published on public.student_results;
create policy student_results_own_published on public.student_results for select
using (
  public.current_user_role() = 'administrator'
  or (
    student_id = auth.uid()
    and exists (
      select 1 from public.result_uploads u
      where u.id = student_results.result_upload_id and u.status = 'published'
    )
  )
  or (public.current_user_role() = 'teacher'
      and exists (
        select 1 from public.result_uploads u
        where u.id = student_results.result_upload_id and u.teacher_id = auth.uid()
      ))
);

drop policy if exists upload_errors_teacher_admin on public.result_upload_errors;
create policy upload_errors_teacher_admin on public.result_upload_errors for all
using (
  public.current_user_role() = 'administrator'
  or exists (
    select 1 from public.result_uploads u
    where u.id = result_upload_errors.upload_id and u.teacher_id = auth.uid()
  )
)
with check (
  public.current_user_role() = 'administrator'
  or exists (
    select 1 from public.result_uploads u
    where u.id = result_upload_errors.upload_id and u.teacher_id = auth.uid()
  )
);

create or replace function public.publish_result_batch(
  p_upload_id uuid,
  p_faculty_id uuid,
  p_department_id uuid,
  p_course_id uuid,
  p_academic_year_id uuid,
  p_semester_id uuid,
  p_rows jsonb
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_upload public.result_uploads%rowtype;
  v_row jsonb;
  v_profile public.profiles%rowtype;
  v_matricule text;
  v_score numeric;
  v_grade text;
  v_status public.result_status;
  v_inserted integer := 0;
begin
  if public.current_user_role() <> 'teacher' then
    raise exception 'Only teachers can publish results';
  end if;

  select * into v_upload from public.result_uploads
  where id = p_upload_id and teacher_id = auth.uid();
  if not found then raise exception 'Upload not found or not owned by this teacher'; end if;
  if v_upload.status = 'published' then raise exception 'This upload is already published'; end if;

  if p_faculty_id <> v_upload.faculty_id
     or p_department_id <> v_upload.department_id
     or p_course_id <> v_upload.course_id
     or p_academic_year_id <> v_upload.academic_year_id
     or p_semester_id <> v_upload.semester_id then
    raise exception 'Academic information does not match the upload';
  end if;

  if p_rows is null or jsonb_array_length(p_rows) = 0 then
    raise exception 'No valid result rows supplied';
  end if;

  for v_row in select * from jsonb_array_elements(p_rows)
  loop
    v_matricule := upper(trim(coalesce(v_row->>'matricule', '')));
    v_score := nullif(v_row->>'score', '')::numeric;
    if v_matricule = '' then raise exception 'Missing matricule'; end if;
    if v_score is null or v_score < 0 or v_score > 100 then
      raise exception 'Invalid score for matricule %', v_matricule;
    end if;

    select * into v_profile
    from public.profiles
    where matricule = v_matricule and role = 'student';
    if not found then raise exception 'Unknown student matricule: %', v_matricule; end if;

    if exists (
      select 1 from public.student_results
      where student_id = v_profile.id
        and course_id = p_course_id
        and academic_year_id = p_academic_year_id
        and semester_id = p_semester_id
        and examination_type = 'regular'
    ) then
      raise exception 'Duplicate regular result for matricule %', v_matricule;
    end if;

    v_grade :=
      case
        when v_score >= 80 then 'A'
        when v_score >= 70 then 'B'
        when v_score >= 60 then 'C'
        when v_score >= 50 then 'D'
        else 'F'
      end;
    v_status := case when v_score >= 50 then 'pass'::public.result_status else 'fail'::public.result_status end;

    insert into public.student_results (
      student_id, matricule, course_id, result_upload_id,
      academic_year_id, semester_id, examination_type, score, grade, result_status
    ) values (
      v_profile.id, v_matricule, p_course_id, p_upload_id,
      p_academic_year_id, p_semester_id, 'regular', v_score, v_grade, v_status
    );
    v_inserted := v_inserted + 1;
  end loop;

  update public.result_uploads
  set status = 'published',
      valid_records = v_inserted,
      invalid_records = total_records - v_inserted,
      published_at = now()
  where id = p_upload_id;

  return jsonb_build_object(
    'upload_id', p_upload_id,
    'valid_records', v_inserted,
    'status', 'published'
  );
end;
$$;

revoke all on function public.publish_result_batch(uuid,uuid,uuid,uuid,uuid,uuid,jsonb) from public;
grant execute on function public.publish_result_batch(uuid,uuid,uuid,uuid,uuid,uuid,jsonb) to authenticated;

-- Secure initial administrator provisioning is manual.
-- Run in Supabase SQL editor after creating an account through Supabase Auth:
-- update public.profiles set role = 'administrator' where email = 'admin@example.com';
