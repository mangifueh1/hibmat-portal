import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/network_error_dialog.dart';
import '../../../shared/widgets/page_widgets.dart';
import '../data/excel_validator.dart';
import '../data/teacher_repository.dart';

class UploadResultsScreen extends StatefulWidget {
  const UploadResultsScreen({super.key});

  @override
  State<UploadResultsScreen> createState() => _UploadResultsScreenState();
}

class _UploadResultsScreenState extends State<UploadResultsScreen> {
  final _repo = TeacherRepository();
  List<Map<String, dynamic>> _faculties = [];
  List<Map<String, dynamic>> _departments = [];
  List<Map<String, dynamic>> _years = [];
  List<Map<String, dynamic>> _semesters = [];
  String? _facultyId;
  String? _departmentId;
  final _course = TextEditingController();
  String? _yearId;
  String? _semesterId;
  PlatformFile? _file;
  ExcelValidationResult? _validation;
  bool _loading = true;
  bool _publishing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _course.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final values = await Future.wait([
        _repo.faculties(),
        _repo.academicYears(),
        _repo.semesters(),
      ]);
      _faculties = values[0];
      _years = values[1];
      _semesters = values[2];
    } catch (error) {
      _error = error.toString();
      if (mounted) showNetworkErrorDialogIfNeeded(context, error);
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _facultyChanged(String? value) async {
    setState(() {
      _facultyId = value;
      _departmentId = null;
      _departments = [];
    });
    if (value != null) {
      try {
        _departments = await _repo.departments(value);
      } catch (error) {
        _error = error.toString();
        if (mounted) showNetworkErrorDialogIfNeeded(context, error);
      }
    }
    if (mounted) setState(() {});
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
      withData: true,
    );
    if (result == null || result.files.single.bytes == null) return;
    setState(() {
      _file = result.files.single;
      _validation = null;
      _error = null;
    });
  }

  void _validate() {
    if (_file?.bytes == null) {
      setState(() => _error = 'Select an Excel .xlsx file first.');
      return;
    }
    try {
      setState(() {
        _validation = parseAndValidate(_file!.bytes!);
        _error = null;
      });
    } catch (error) {
      setState(() => _error = 'Unable to parse the Excel file: $error');
    }
  }

  Future<void> _publish() async {
    final courseParts = _course.text.trim().split(RegExp(r'\s[-–—]\s'));
    if (courseParts.length < 2 ||
        courseParts.first.trim().isEmpty ||
        courseParts.skip(1).join(' - ').trim().isEmpty) {
      setState(() {
        _error = 'Enter the course as a code and title, e.g. CSC211 - Mathematical Fundamentals.';
      });
      return;
    }
    if (_validation == null ||
        _validation!.validCount == 0 ||
        _validation!.invalidCount > 0 ||
        _facultyId == null ||
        _departmentId == null ||
        _yearId == null ||
        _semesterId == null) {
      setState(
        () => _error = 'Complete academic information and resolve all validation errors first.',
      );
      return;
    }
    setState(() => _publishing = true);
    try {
      final course = await _repo.ensureCourse(
        departmentId: _departmentId!,
        code: courseParts.first.trim(),
        title: courseParts.skip(1).join(' - ').trim(),
      );
      final courseId = course['id'] as String;
      final upload = await _repo.createUpload(
        facultyId: _facultyId!,
        departmentId: _departmentId!,
        courseId: courseId,
        yearId: _yearId!,
        semesterId: _semesterId!,
        fileName: _file!.name,
        totalRecords: _validation!.rows.length,
      );
      final validRows = _validation!.rows
          .where((row) => row.valid)
          .map((row) => {'matricule': row.matricule, 'score': row.score})
          .toList();
      await _repo.publish(
        uploadId: upload['id'] as String,
        facultyId: _facultyId!,
        departmentId: _departmentId!,
        courseId: courseId,
        yearId: _yearId!,
        semesterId: _semesterId!,
        rows: validRows,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Result batch published successfully')),
        );
        setState(() {
          _file = null;
          _validation = null;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = error.toString());
        showNetworkErrorDialogIfNeeded(context, error);
      }
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  Future<void> _confirmPublish() async {
    final year = _years.firstWhere((item) => item['id'] == _yearId);
    final semester = _semesters.firstWhere((item) => item['id'] == _semesterId);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Publish result batch'),
        content: Text(
          'Publish ${_validation?.validCount ?? 0} valid records for '
          '${_course.text.trim()} '
          '(${year['name']}, ${semester['name']})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Publish'),
          ),
        ],
      ),
    );
    if (confirmed == true) await _publish();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final fieldWidth = constraints.maxWidth < 620
            ? constraints.maxWidth - 64
            : constraints.maxWidth < 1000
            ? (constraints.maxWidth - 92) / 2
            : 300.0;
        return ListView(
          children: [
            const PageHeader(
              title: 'Upload Results',
              subtitle: 'Choose the class, check your workbook, then publish.',
            ),
            DataPanel(
              child: _loading
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _UploadProgress(
                          fileSelected: _file != null,
                          validated: _validation != null,
                          publishing: _publishing,
                        ),
                        const SizedBox(height: 22),
                        Text(
                          '1. Academic details',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            SizedBox(
                              width: fieldWidth,
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: _facultyId,
                                decoration: const InputDecoration(
                                  labelText: 'Faculty',
                                ),
                                items: _faculties
                                    .map(
                                      (v) => DropdownMenuItem(
                                        value: v['id'] as String,
                                        child: Text(
                                          v['name'] as String,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: _facultyChanged,
                              ),
                            ),
                            SizedBox(
                              width: fieldWidth,
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: _departmentId,
                                decoration: const InputDecoration(
                                  labelText: 'Department',
                                ),
                                items: _departments
                                    .map(
                                      (v) => DropdownMenuItem(
                                        value: v['id'] as String,
                                        child: Text(
                                          v['name'] as String,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) =>
                                    setState(() => _departmentId = value),
                              ),
                            ),
                            SizedBox(
                              width: fieldWidth,
                              child: TextField(
                                controller: _course,
                                decoration: const InputDecoration(
                                  labelText: 'Course',
                                  hintText:
                                      'CSC211 - Mathematical Fundamentals',
                                  helperText:
                                      'Enter course code - course title',
                                ),
                              ),
                            ),
                            SizedBox(
                              width: fieldWidth,
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: _yearId,
                                decoration: const InputDecoration(
                                  labelText: 'Academic year',
                                ),
                                items: _years
                                    .map(
                                      (v) => DropdownMenuItem(
                                        value: v['id'] as String,
                                        child: Text(v['name'] as String),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) => setState(() => _yearId = v),
                              ),
                            ),
                            SizedBox(
                              width: fieldWidth,
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: _semesterId,
                                decoration: const InputDecoration(
                                  labelText: 'Semester',
                                ),
                                items: _semesters
                                    .map(
                                      (v) => DropdownMenuItem(
                                        value: v['id'] as String,
                                        child: Text(v['name'] as String),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) =>
                                    setState(() => _semesterId = v),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Text(
                          '2. Select workbook',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 10),
                        if (_file == null)
                          OutlinedButton.icon(
                            onPressed: _pickFile,
                            icon: const Icon(Icons.upload_file_outlined),
                            label: const Text('Choose Excel workbook (.xlsx)'),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.lightBlue,
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(
                                color: const Color(0xFFD8E5F6),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.description_outlined,
                                  color: AppColors.blue,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _file!.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        '${_file!.size} bytes',
                                        style: const TextStyle(
                                          color: AppColors.muted,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                TextButton(
                                  onPressed: _pickFile,
                                  child: const Text('Replace'),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 22),
                        Text(
                          '3. Validate and publish',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _publishing ? null : _validate,
                              icon: const Icon(Icons.fact_check_outlined),
                              label: const Text('Validate workbook'),
                            ),
                            if (_validation != null)
                              FilledButton.icon(
                                onPressed: _publishing ? null : _confirmPublish,
                                icon: _publishing
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.publish_outlined),
                                label: Text(
                                  _publishing
                                      ? 'Publishing…'
                                      : 'Publish results',
                                ),
                              ),
                          ],
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 14),
                          _UploadError(message: _error!),
                        ],
                      ],
                    ),
            ),
            if (_validation != null) ...[
              const SizedBox(height: 16),
              DataPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Workbook review',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _ValidationPill(
                          label: '${_validation!.rows.length} rows',
                          color: AppColors.lightBlue,
                          foreground: AppColors.blue,
                        ),
                        _ValidationPill(
                          label: '${_validation!.validCount} valid',
                          color: const Color(0xFFEAF5EF),
                          foreground: AppColors.success,
                        ),
                        _ValidationPill(
                          label: '${_validation!.invalidCount} invalid',
                          color: _validation!.invalidCount == 0
                              ? const Color(0xFFEAF5EF)
                              : const Color(0xFFFCEDEE),
                          foreground: _validation!.invalidCount == 0
                              ? AppColors.success
                              : AppColors.darkRed,
                        ),
                      ],
                    ),
                    if (_validation!.fileErrors.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      ..._validation!.fileErrors.map(
                        (error) => Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Text(
                            error,
                            style: const TextStyle(color: AppColors.darkRed),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    if (_validation!.rows.isEmpty)
                      const EmptyState(
                        icon: Icons.table_rows_outlined,
                        title: 'No data rows',
                        message: 'The workbook contains no result records.',
                      )
                    else
                      LayoutBuilder(
                        builder: (context, constraints) {
                          if (constraints.maxWidth < 620) {
                            return Column(
                              children: _validation!.rows
                                  .map(_ValidationRowCard.new)
                                  .toList(),
                            );
                          }
                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columns: const [
                                DataColumn(label: Text('Row')),
                                DataColumn(label: Text('Matricule')),
                                DataColumn(label: Text('Score')),
                                DataColumn(label: Text('Validation')),
                              ],
                              rows: _validation!.rows
                                  .map(
                                    (row) => DataRow(
                                      cells: [
                                        DataCell(Text('${row.rowNumber}')),
                                        DataCell(Text(row.matricule)),
                                        DataCell(
                                          Text(
                                            row.score?.toStringAsFixed(1) ??
                                                '-',
                                          ),
                                        ),
                                        DataCell(
                                          Text(
                                            row.errors.isEmpty
                                                ? 'Valid'
                                                : row.errors.join(', '),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                  .toList(),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}

class _UploadProgress extends StatelessWidget {
  final bool fileSelected;
  final bool validated;
  final bool publishing;

  const _UploadProgress({
    required this.fileSelected,
    required this.validated,
    required this.publishing,
  });

  @override
  Widget build(BuildContext context) {
    final activeStep = publishing
        ? 2
        : validated
        ? 2
        : fileSelected
        ? 1
        : 0;
    const labels = ['Details', 'Workbook', 'Publish'];
    return Row(
      children: List.generate(labels.length, (index) {
        final complete = index < activeStep;
        final active = index == activeStep;
        final color = complete || active ? AppColors.red : AppColors.border;
        return Expanded(
          child: Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: complete || active ? color : Colors.white,
                  border: Border.all(color: color),
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: complete
                    ? const Icon(Icons.check, color: Colors.white, size: 15)
                    : Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: active ? Colors.white : AppColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  labels[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: active || complete
                        ? AppColors.text
                        : AppColors.muted,
                    fontSize: 12,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              if (index != labels.length - 1)
                Expanded(
                  child: Container(
                    height: 1,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    color: complete ? AppColors.red : AppColors.border,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}

class _ValidationPill extends StatelessWidget {
  final String label;
  final Color color;
  final Color foreground;

  const _ValidationPill({
    required this.label,
    required this.color,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _UploadError extends StatelessWidget {
  final String message;
  const _UploadError({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFCEDEE),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: AppColors.darkRed, size: 19),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.darkRed, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _ValidationRowCard extends StatelessWidget {
  final ExcelValidationRow row;
  const _ValidationRowCard(this.row);

  @override
  Widget build(BuildContext context) {
    final valid = row.errors.isEmpty;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Row ${row.rowNumber} · ${row.matricule}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  row.errors.isEmpty
                      ? 'Score ${row.score?.toStringAsFixed(1) ?? '-'}'
                      : row.errors.join(', '),
                  style: TextStyle(
                    color: valid ? AppColors.muted : AppColors.darkRed,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            valid ? Icons.check_circle_outline : Icons.error_outline,
            color: valid ? AppColors.success : AppColors.darkRed,
            size: 20,
          ),
        ],
      ),
    );
  }
}
