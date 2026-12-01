drop policy if exists student_results_own_published on public.student_results;
drop policy if exists student_results_read on public.student_results;

create policy student_results_read on public.student_results for select
using (
  public.current_user_role() = 'administrator'
  or (
    public.current_user_role() = 'student'
    and student_id = auth.uid()
  )
  or (
    public.current_user_role() = 'teacher'
    and exists (
      select 1 from public.result_uploads u
      where u.id = student_results.result_upload_id
        and u.teacher_id = auth.uid()
    )
  )
);
