alter table public.profiles
  add column if not exists teacher_approved boolean not null default false;

update public.profiles
set teacher_approved = true
where role = 'teacher';

create or replace function public.handle_new_auth_user()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  supplied_role text;
begin
  supplied_role := coalesce(new.raw_user_meta_data->>'role', 'student');
  if supplied_role not in ('student', 'teacher') then
    supplied_role := 'student';
  end if;

  insert into public.profiles (
    id, full_name, email, matricule, role, teacher_approved
  )
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', split_part(new.email, '@', 1)),
    new.email,
    upper(nullif(trim(coalesce(new.raw_user_meta_data->>'matricule', '')), '')),
    supplied_role::public.user_role,
    supplied_role <> 'teacher'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

create or replace function public.current_user_is_approved_teacher()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles
    where id = auth.uid()
      and role = 'teacher'
      and teacher_approved
  );
$$;

create or replace function public.approve_teacher(p_teacher_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if coalesce(public.current_user_role(), '') <> 'administrator' then
    raise exception 'Only administrators can approve teacher accounts';
  end if;

  update public.profiles
  set teacher_approved = true
  where id = p_teacher_id and role = 'teacher';

  if not found then
    raise exception 'Teacher account not found';
  end if;
end;
$$;

revoke all on function public.approve_teacher(uuid) from public, anon;
grant execute on function public.approve_teacher(uuid) to authenticated;

drop policy if exists profiles_own_update on public.profiles;
create policy profiles_own_update on public.profiles for update
using (id = auth.uid())
with check (
  id = auth.uid()
  and role = (select role from public.profiles where id = auth.uid())
  and matricule = (select matricule from public.profiles where id = auth.uid())
  and teacher_approved = (
    select teacher_approved from public.profiles where id = auth.uid()
  )
);

drop policy if exists courses_teacher_insert on public.courses;
create policy courses_teacher_insert on public.courses for insert
with check (public.current_user_is_approved_teacher());

drop policy if exists uploads_teacher_read on public.result_uploads;
create policy uploads_teacher_read on public.result_uploads for select
using (
  public.current_user_role() = 'administrator'
  or (
    public.current_user_is_approved_teacher()
    and teacher_id = auth.uid()
  )
);

drop policy if exists uploads_teacher_insert on public.result_uploads;
create policy uploads_teacher_insert on public.result_uploads for insert
with check (
  public.current_user_is_approved_teacher()
  and teacher_id = auth.uid()
);

drop policy if exists uploads_teacher_update on public.result_uploads;
create policy uploads_teacher_update on public.result_uploads for update
using (
  public.current_user_is_approved_teacher()
  and teacher_id = auth.uid()
)
with check (
  public.current_user_is_approved_teacher()
  and teacher_id = auth.uid()
);

drop policy if exists student_results_read on public.student_results;
create policy student_results_read on public.student_results for select
using (
  public.current_user_role() = 'administrator'
  or (
    public.current_user_role() = 'student'
    and student_id = auth.uid()
  )
  or (
    public.current_user_is_approved_teacher()
    and exists (
      select 1 from public.result_uploads u
      where u.id = student_results.result_upload_id
        and u.teacher_id = auth.uid()
    )
  )
);
