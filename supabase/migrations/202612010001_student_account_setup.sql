create or replace function public.complete_student_account(
  p_matricule text,
  p_faculty_id uuid,
  p_department_id uuid
)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_profile public.profiles%rowtype;
  v_matricule text;
begin
  if auth.uid() is null then
    raise exception 'You must be signed in to complete your account';
  end if;

  select * into v_profile
  from public.profiles
  where id = auth.uid()
  for update;

  if not found or v_profile.role <> 'student' then
    raise exception 'Student profile not found';
  end if;

  v_matricule := upper(trim(coalesce(p_matricule, '')));
  if v_matricule = '' then
    raise exception 'Matricule is required';
  end if;

  if v_profile.matricule is not null
     and upper(v_profile.matricule) <> v_matricule then
    raise exception 'Matricule cannot be changed after it has been set';
  end if;

  if exists (
    select 1
    from public.profiles
    where matricule = v_matricule
      and id <> auth.uid()
  ) then
    raise exception 'This matricule is already registered';
  end if;

  if not exists (
    select 1
    from public.departments
    where id = p_department_id
      and faculty_id = p_faculty_id
  ) then
    raise exception 'Selected department does not belong to the selected faculty';
  end if;

  update public.profiles
  set matricule = coalesce(v_profile.matricule, v_matricule),
      faculty_id = p_faculty_id,
      department_id = p_department_id
  where id = auth.uid();
end;
$$;

revoke all on function public.complete_student_account(text, uuid, uuid)
  from public, anon;
grant execute on function public.complete_student_account(text, uuid, uuid)
  to authenticated;
