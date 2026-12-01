-- Optional labelled demonstration data.
-- Run after applying the HIBMAT migration.

insert into public.faculties (name, code, description)
values ('Faculty of Science and Technology', 'FST', 'Demonstration faculty')
on conflict (code) do nothing;

insert into public.departments (faculty_id, name, code, description)
select f.id, 'Computer Science', 'CS', 'Demonstration department'
from public.faculties f
where f.code = 'FST'
on conflict (faculty_id, code) do nothing;

insert into public.courses (department_id, course_code, course_title, credit_value)
select d.id, 'CSC401', 'Software Engineering', 3
from public.departments d
where d.code = 'CS'
on conflict (department_id, course_code) do nothing;

insert into public.academic_years (name, is_current)
values ('2026/2027', true)
on conflict (name) do update set is_current = excluded.is_current;

insert into public.semesters (name)
values ('Semester 1'), ('Semester 2')
on conflict (name) do nothing;
