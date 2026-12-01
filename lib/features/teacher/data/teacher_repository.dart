import '../../../core/config/supabase_config.dart';

class TeacherRepository {
  Future<List<Map<String, dynamic>>> faculties() async {
    final rows = await SupabaseConfig.client
        .from('faculties')
        .select('*')
        .order('name');
    return (rows as List).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> departments(String facultyId) async {
    final rows = await SupabaseConfig.client
        .from('departments')
        .select('*')
        .eq('faculty_id', facultyId)
        .order('name');
    return (rows as List).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> ensureCourse({
    required String departmentId,
    required String code,
    required String title,
  }) async {
    final client = SupabaseConfig.client;
    try {
      return await client
          .from('courses')
          .insert({
            'department_id': departmentId,
            'course_code': code,
            'course_title': title,
          })
          .select()
          .single();
    } catch (_) {
      final existing = await client
          .from('courses')
          .select()
          .eq('department_id', departmentId)
          .eq('course_code', code)
          .maybeSingle();
      if (existing != null) return existing;
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> academicYears() async {
    final rows = await SupabaseConfig.client
        .from('academic_years')
        .select('*')
        .order('name');
    return (rows as List).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> semesters() async {
    final rows = await SupabaseConfig.client
        .from('semesters')
        .select('*')
        .order('name');
    return (rows as List).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> uploads() async {
    final rows = await SupabaseConfig.client
        .from('result_uploads')
        .select(
          '*, courses(course_code,course_title), academic_years(name), semesters(name)',
        )
        .order('created_at', ascending: false);
    return (rows as List).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> createUpload({
    required String facultyId,
    required String departmentId,
    required String courseId,
    required String yearId,
    required String semesterId,
    required String fileName,
    required int totalRecords,
  }) async {
    final row = await SupabaseConfig.client
        .from('result_uploads')
        .insert({
          'course_id': courseId,
          'faculty_id': facultyId,
          'department_id': departmentId,
          'academic_year_id': yearId,
          'semester_id': semesterId,
          'file_name': fileName,
          'total_records': totalRecords,
          'valid_records': 0,
          'invalid_records': totalRecords,
          'status': 'draft',
        })
        .select()
        .single();
    return row;
  }

  Future<Map<String, dynamic>> publish({
    required String uploadId,
    required String facultyId,
    required String departmentId,
    required String courseId,
    required String yearId,
    required String semesterId,
    required List<Map<String, dynamic>> rows,
  }) async {
    final result = await SupabaseConfig.client.rpc(
      'publish_result_batch',
      params: {
        'p_upload_id': uploadId,
        'p_faculty_id': facultyId,
        'p_department_id': departmentId,
        'p_course_id': courseId,
        'p_academic_year_id': yearId,
        'p_semester_id': semesterId,
        'p_rows': rows,
      },
    );
    return (result as Map).cast<String, dynamic>();
  }
}
