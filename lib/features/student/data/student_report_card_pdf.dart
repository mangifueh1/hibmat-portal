import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class StudentReportCardPdf {
  static Future<Uint8List> generate({
    required Map<String, dynamic> profile,
    required List<Map<String, dynamic>> results,
  }) async {
    if (results.isEmpty) {
      throw ArgumentError.value(results, 'results', 'must not be empty');
    }

    final document = pw.Document();
    final fullName = _value(profile['full_name'], fallback: 'Student');
    final matricule = _value(profile['matricule'], fallback: '-');
    final faculty = profile['faculties'] as Map<String, dynamic>?;
    final department = profile['departments'] as Map<String, dynamic>?;
    final firstResult = results.first;
    final academicYear =
        firstResult['academic_years'] as Map<String, dynamic>?;
    final semester = firstResult['semesters'] as Map<String, dynamic>?;

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(34),
        header: (_) => pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 12),
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              bottom: pw.BorderSide(color: PdfColors.red800, width: 2),
            ),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'HIBMAT INSTITUTE',
                    style: pw.TextStyle(
                      color: PdfColors.red800,
                      fontSize: 17,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 3),
                  pw.Text(
                    'ACADEMIC RECORDS',
                    style: const pw.TextStyle(
                      color: PdfColors.blueGrey700,
                      fontSize: 8,
                    ),
                  ),
                ],
              ),
              pw.Text(
                'STUDENT REPORT CARD',
                style: pw.TextStyle(
                  color: PdfColors.blueGrey900,
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          padding: const pw.EdgeInsets.only(top: 8),
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              top: pw.BorderSide(color: PdfColors.grey300),
            ),
          ),
          child: pw.Text(
            'Page ${context.pageNumber} of ${context.pagesCount}',
            style: const pw.TextStyle(
              color: PdfColors.grey700,
              fontSize: 8,
            ),
          ),
        ),
        build: (_) => [
          pw.SizedBox(height: 18),
          pw.Center(
            child: pw.Text(
              'SEMESTER RESULTS',
              style: pw.TextStyle(
                color: PdfColors.blueGrey900,
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Center(
            child: pw.Text(
              '${_value(academicYear?['name'], fallback: '-')}  |  '
              '${_value(semester?['name'], fallback: '-')}',
              style: const pw.TextStyle(
                color: PdfColors.blueGrey700,
                fontSize: 10,
              ),
            ),
          ),
          pw.SizedBox(height: 18),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              border: pw.Border.all(color: PdfColors.grey300),
            ),
            child: pw.Column(
              children: [
                _infoRow('Student name', fullName, 'Matricule', matricule),
                pw.SizedBox(height: 10),
                _infoRow(
                  'Faculty',
                  _value(faculty?['name'], fallback: 'Not assigned'),
                  'Department',
                  _value(department?['name'], fallback: 'Not assigned'),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 18),
          pw.TableHelper.fromTextArray(
            headers: const [
              'Course code',
              'Course title',
              'Score',
              'Grade',
              'Credits',
              'Status',
            ],
            data: results.map((row) {
              final course = row['courses'] as Map<String, dynamic>?;
              return [
                _value(course?['course_code'], fallback: '-'),
                _value(course?['course_title'], fallback: '-'),
                _value(row['score'], fallback: '-'),
                _value(row['grade'], fallback: '-'),
                _value(course?['credit_value'], fallback: '-'),
                _value(row['result_status'], fallback: '-').toUpperCase(),
              ];
            }).toList(),
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
            ),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.blueGrey800,
            ),
            cellStyle: const pw.TextStyle(fontSize: 8),
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 5,
              vertical: 7,
            ),
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
            columnWidths: {
              0: const pw.FlexColumnWidth(1.2),
              1: const pw.FlexColumnWidth(2.8),
              2: const pw.FlexColumnWidth(0.8),
              3: const pw.FlexColumnWidth(0.8),
              4: const pw.FlexColumnWidth(0.8),
              5: const pw.FlexColumnWidth(1),
            },
          ),
          pw.SizedBox(height: 28),
          pw.Text(
            'SCHOOL VALIDATION',
            style: pw.TextStyle(
              color: PdfColors.blueGrey900,
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.SizedBox(height: 34),
                    pw.Container(height: 0.7, color: PdfColors.grey700),
                    pw.SizedBox(height: 5),
                    pw.Text(
                      'Authorized signature and date',
                      style: const pw.TextStyle(
                        color: PdfColors.grey700,
                        fontSize: 8,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(width: 24),
              pw.Container(
                width: 112,
                height: 92,
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey500),
                ),
                alignment: pw.Alignment.center,
                child: pw.Text(
                  'OFFICIAL\nSCHOOL STAMP',
                  textAlign: pw.TextAlign.center,
                  style: const pw.TextStyle(
                    color: PdfColors.grey600,
                    fontSize: 8,
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(9),
            color: PdfColors.amber50,
            child: pw.Text(
              'Printable copy for school validation. Present this report card '
              'to the school for an authorized signature and official stamp.',
              style: const pw.TextStyle(
                color: PdfColors.blueGrey800,
                fontSize: 8,
              ),
            ),
          ),
        ],
      ),
    );

    return document.save();
  }

  static pw.Widget _infoRow(
    String firstLabel,
    String firstValue,
    String secondLabel,
    String secondValue,
  ) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _infoCell(firstLabel, firstValue),
        pw.SizedBox(width: 16),
        _infoCell(secondLabel, secondValue),
      ],
    );
  }

  static pw.Widget _infoCell(String label, String value) {
    return pw.Expanded(
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label.toUpperCase(),
            style: const pw.TextStyle(
              color: PdfColors.grey700,
              fontSize: 7,
            ),
          ),
          pw.SizedBox(height: 3),
          pw.Text(
            value,
            style: pw.TextStyle(
              color: PdfColors.blueGrey900,
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  static String _value(dynamic value, {required String fallback}) {
    if (value == null || value.toString().trim().isEmpty) return fallback;
    return value.toString();
  }
}
