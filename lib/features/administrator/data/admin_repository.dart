import '../../../core/config/supabase_config.dart';

class AdminRepository {
  Future<List<Map<String, dynamic>>> list(
    String table, {
    String select = '*',
  }) async {
    final response = await SupabaseConfig.client
        .from(table)
        .select(select)
        .order('created_at', ascending: false);
    return (response as List).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> faculties() => list('faculties');
  Future<List<Map<String, dynamic>>> departments() =>
      list('departments', select: '*, faculties(name,code)');
  Future<List<Map<String, dynamic>>> courses() => list(
    'courses',
    select: '*, departments(name,code, faculties(name,code))',
  );

  Future<void> insertFaculty(
    String name,
    String code,
    String description,
  ) async {
    await SupabaseConfig.client.from('faculties').insert({
      'name': name,
      'code': code,
      'description': description,
    });
  }

  Future<void> insertDepartment(
    String facultyId,
    String name,
    String code,
    String description,
  ) async {
    await SupabaseConfig.client.from('departments').insert({
      'faculty_id': facultyId,
      'name': name,
      'code': code,
      'description': description,
    });
  }

  Future<void> insertCourse(
    String departmentId,
    String code,
    String title,
    int credits,
  ) async {
    await SupabaseConfig.client.from('courses').insert({
      'department_id': departmentId,
      'course_code': code,
      'course_title': title,
      'credit_value': credits,
    });
  }

  Future<void> delete(String table, String id) async {
    await SupabaseConfig.client.from(table).delete().eq('id', id);
  }

  Future<int> count(String table) async {
    final rows = await list(table);
    return rows.length;
  }

  Future<List<Map<String, dynamic>>> profiles(String role) async {
    final response = await SupabaseConfig.client
        .from('profiles')
        .select('*, faculties(name,code), departments(name,code)')
        .eq('role', role)
        .order('full_name');
    return (response as List).cast<Map<String, dynamic>>();
  }

  Future<void> approveTeacher(String teacherId) async {
    await SupabaseConfig.client.rpc(
      'approve_teacher',
      params: {'p_teacher_id': teacherId},
    );
  }

  Future<List<Map<String, dynamic>>> uploads() async {
    final response = await SupabaseConfig.client
        .from('result_uploads')
        .select(
          '*, profiles:profiles!result_uploads_teacher_id_fkey(full_name,email), courses(course_code,course_title), faculties(name), departments(name), academic_years(name), semesters(name)',
        )
        .order('created_at', ascending: false);
    return (response as List).cast<Map<String, dynamic>>();
  }
}
