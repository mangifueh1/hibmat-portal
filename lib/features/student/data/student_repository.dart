import '../../../core/config/supabase_config.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

class StudentRepository {
  Future<List<Map<String, dynamic>>> results({
    required String academicYearId,
    required String semesterId,
    required String matricule,
  }) async {
    final response = await SupabaseConfig.client
        .from('student_results')
        .select(
          '*, courses(course_code,course_title,credit_value), academic_years(name), semesters(name)',
        )
        .eq('academic_year_id', academicYearId)
        .eq('semester_id', semesterId)
        .eq('matricule', matricule.trim().toUpperCase())
        .order('created_at', ascending: false);
    return (response as List).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> academicYears() async {
    final response = await SupabaseConfig.client
        .from('academic_years')
        .select('*')
        .order('name');
    return (response as List).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> semesters() async {
    final response = await SupabaseConfig.client
        .from('semesters')
        .select('*')
        .order('name');
    return (response as List).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> faculties() async {
    final response = await SupabaseConfig.client
        .from('faculties')
        .select('id, name')
        .order('name');
    return (response as List).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> departments(String facultyId) async {
    final response = await SupabaseConfig.client
        .from('departments')
        .select('id, name')
        .eq('faculty_id', facultyId)
        .order('name');
    return (response as List).cast<Map<String, dynamic>>();
  }

  Future<void> saveAcademicProfile({
    required String matricule,
    required String facultyId,
    required String departmentId,
  }) async {
    await SupabaseConfig.client.rpc(
      'complete_student_account',
      params: {
        'p_matricule': matricule,
        'p_faculty_id': facultyId,
        'p_department_id': departmentId,
      },
    );
  }

  Future<void> changePassword(String password) async {
    await SupabaseConfig.client.auth.updateUser(
      UserAttributes(password: password),
    );
  }
}
