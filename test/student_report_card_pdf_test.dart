import 'package:flutter_test/flutter_test.dart';
import 'package:hibmat_portal/features/student/data/student_report_card_pdf.dart';

void main() {
  test('generates a PDF report card with student results', () async {
    final bytes = await StudentReportCardPdf.generate(
      profile: {'full_name': 'Alex Student', 'matricule': 'HIB-2026-001'},
      results: [
        {
          'score': 87,
          'grade': 'A',
          'result_status': 'pass',
          'courses': {
            'course_code': 'CSC101',
            'course_title': 'Introduction to Computing',
            'credit_value': 3,
          },
          'academic_years': {'name': '2025/2026'},
          'semesters': {'name': 'Semester 1'},
        },
      ],
    );

    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(1000));
  });

  test('rejects an empty result list', () {
    expect(
      () => StudentReportCardPdf.generate(profile: {}, results: []),
      throwsArgumentError,
    );
  });
}
