import 'package:excel/excel.dart';

class ExcelValidationRow {
  final int rowNumber;
  final String matricule;
  final String name;
  final double? score;
  final List<String> errors;

  const ExcelValidationRow({
    required this.rowNumber,
    required this.matricule,
    required this.name,
    required this.score,
    required this.errors,
  });

  bool get valid => errors.isEmpty && score != null;
}

class ExcelValidationResult {
  final List<ExcelValidationRow> rows;
  final List<String> fileErrors;

  const ExcelValidationResult(this.rows, this.fileErrors);
  int get validCount => rows.where((row) => row.valid).length;
  int get invalidCount => rows.length - validCount;
}

ExcelValidationResult parseAndValidate(List<int> bytes) {
  final fileErrors = <String>[];
  final excel = Excel.decodeBytes(bytes);
  if (excel.tables.isEmpty) {
    return ExcelValidationResult([], ['The workbook contains no worksheets.']);
  }
  final sheet = excel.tables.values.firstWhere(
    (candidate) {
      if (candidate.rows.isEmpty) return false;
      return candidate.rows.first.any((cell) {
        final text = cell?.value.toString().toLowerCase() ?? '';
        return text.contains('matricule') || text.contains('score');
      });
    },
    orElse: () => excel.tables.values.first,
  );
  if (sheet.maxColumns < 2) {
    return ExcelValidationResult([], ['Required columns: Matricule, Student Name (optional), Score.']);
  }

  final header = sheet.rows.first.map((cell) => cell?.value.toString().trim().toLowerCase()).toList();
  int findHeader(List<String> names) {
    for (var i = 0; i < header.length; i++) {
      if (names.contains(header[i])) return i;
    }
    return -1;
  }

  final matriculeIndex = findHeader(['matricule', 'matricule number', 'matriculation']);
  final nameIndex = findHeader(['student name', 'name']);
  final scoreIndex = findHeader(['score', 'total score']);
  if (matriculeIndex < 0) fileErrors.add('Missing required Matricule column.');
  if (scoreIndex < 0) fileErrors.add('Missing required Score column.');
  if (fileErrors.isNotEmpty) return ExcelValidationResult([], fileErrors);

  final seen = <String>{};
  final rows = <ExcelValidationRow>[];
  for (var r = 1; r < sheet.rows.length; r++) {
    final row = sheet.rows[r];
    String valueAt(int i) => i >= row.length || row[i] == null ? '' : row[i]!.value.toString().trim();
    final matricule = valueAt(matriculeIndex).toUpperCase();
    final name = nameIndex >= 0 ? valueAt(nameIndex) : '';
    final scoreText = valueAt(scoreIndex);
    final score = double.tryParse(scoreText);
    final errors = <String>[];

    if (matricule.isEmpty) errors.add('Missing matricule');
    if (matricule.isNotEmpty && seen.contains(matricule)) errors.add('Duplicate matricule');
    if (matricule.isNotEmpty) seen.add(matricule);
    if (scoreText.isEmpty) {
      errors.add('Missing score');
    } else if (score == null) {
      errors.add('Score is not numeric');
    } else if (score < 0 || score > 100) {
      errors.add('Score must be between 0 and 100');
    }
    rows.add(ExcelValidationRow(
      rowNumber: r + 1,
      matricule: matricule,
      name: name,
      score: score,
      errors: errors,
    ));
  }
  return ExcelValidationResult(rows, fileErrors);
}
