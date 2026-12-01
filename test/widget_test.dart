import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibmat_portal/features/teacher/data/excel_validator.dart';

void main() {
  test('Excel parser detects missing matricule and invalid score', () {
    final excel = Excel.createExcel();
    final sheet = excel['Results'];
    sheet.appendRow([
      TextCellValue('Matricule'),
      TextCellValue('Student Name'),
      TextCellValue('Score'),
    ]);
    sheet.appendRow([
      TextCellValue('STU-001'),
      TextCellValue('Example Student'),
      IntCellValue(75),
    ]);
    sheet.appendRow([
      TextCellValue(''),
      TextCellValue('Missing Matricule'),
      TextCellValue('not-a-score'),
    ]);

    final bytes = excel.save();
    expect(bytes, isNotNull);
    final result = parseAndValidate(bytes!);
    expect(result.rows.length, 2);
    expect(result.validCount, 1);
    expect(result.invalidCount, 1);
  });

  test('Excel parser detects duplicate matricules', () {
    final excel = Excel.createExcel();
    final sheet = excel['Results'];
    sheet.appendRow([
      TextCellValue('Matricule'),
      TextCellValue('Score'),
    ]);
    sheet.appendRow([TextCellValue('STU-001'), IntCellValue(70)]);
    sheet.appendRow([TextCellValue('STU-001'), IntCellValue(65)]);

    final result = parseAndValidate(excel.save()!);
    expect(result.rows[1].errors, contains('Duplicate matricule'));
  });
}
