import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/network_error_dialog.dart';
import '../../../shared/widgets/page_widgets.dart';
import '../data/student_repository.dart';
import '../data/student_report_card_pdf.dart';

class StudentDashboardScreen extends StatefulWidget {
  final Map<String, dynamic>? profile;
  const StudentDashboardScreen({super.key, this.profile});

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> {
  final _repo = StudentRepository();
  List<Map<String, dynamic>> _years = [];
  List<Map<String, dynamic>> _semesters = [];
  List<Map<String, dynamic>> _results = [];
  String? _yearId;
  String? _semesterId;
  bool _loadingOptions = true;
  bool _loadingResults = false;
  bool _exportingPdf = false;
  bool _hasSearched = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  Future<void> _loadOptions() async {
    try {
      final values = await Future.wait([
        _repo.academicYears(),
        _repo.semesters(),
      ]);
      _years = values[0];
      _semesters = values[1];
    } catch (error) {
      _loadError = error.toString();
      if (mounted) showNetworkErrorDialogIfNeeded(context, error);
    }
    if (mounted) setState(() => _loadingOptions = false);
  }

  Future<void> _getResults() async {
    final yearId = _yearId;
    final semesterId = _semesterId;
    final matricule = widget.profile?['matricule'] as String?;
    if (yearId == null ||
        semesterId == null ||
        matricule == null ||
        matricule.trim().isEmpty) {
      return;
    }
    setState(() {
      _loadingResults = true;
      _loadError = null;
      _hasSearched = true;
    });
    try {
      _results = await _repo.results(
        academicYearId: yearId,
        semesterId: semesterId,
        matricule: matricule,
      );
    } catch (error) {
      _loadError = error.toString();
      if (mounted) showNetworkErrorDialogIfNeeded(context, error);
    }
    if (mounted) setState(() => _loadingResults = false);
  }

  Future<void> _exportReportCard() async {
    setState(() => _exportingPdf = true);
    try {
      final bytes = await StudentReportCardPdf.generate(
        profile: widget.profile ?? const {},
        results: _results,
      );
      final matricule = '${widget.profile?['matricule'] ?? 'student'}'
          .replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'hibmat_report_card_$matricule.pdf',
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not create the PDF: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _exportingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final matricule = widget.profile?['matricule'] as String?;
    return ListView(
      children: [
        PageHeader(
          title: 'Good day, ${widget.profile?['full_name'] ?? 'Student'}',
          subtitle: 'Select an academic year and semester to view your results',
        ),
        DataPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _yearId,
                decoration: const InputDecoration(
                  labelText: 'Select academic year',
                ),
                items: _years
                    .map(
                      (v) => DropdownMenuItem(
                        value: v['id'] as String,
                        child: Text(v['name'] as String),
                      ),
                    )
                    .toList(),
                onChanged: _loadingOptions
                    ? null
                    : (value) => setState(() {
                        _yearId = value;
                        _hasSearched = false;
                      }),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _semesterId,
                decoration: const InputDecoration(labelText: 'Select semester'),
                items: _semesters
                    .map(
                      (v) => DropdownMenuItem(
                        value: v['id'] as String,
                        child: Text(v['name'] as String),
                      ),
                    )
                    .toList(),
                onChanged: _loadingOptions
                    ? null
                    : (value) => setState(() {
                        _semesterId = value;
                        _hasSearched = false;
                      }),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  onPressed:
                      _loadingOptions ||
                          _loadingResults ||
                          _yearId == null ||
                          _semesterId == null ||
                          matricule == null ||
                          matricule.trim().isEmpty
                      ? null
                      : _getResults,
                  child: const Text('Get results'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        DataPanel(
          child: _loadingOptions
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              : _loadError != null
              ? LoadErrorState(message: _loadError!)
              : _loadingResults
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              : !_hasSearched
              ? const EmptyState(
                  icon: Icons.filter_alt_outlined,
                  title: 'Choose a period',
                  message:
                      'Select an academic year and semester, then get results.',
                )
              : _results.isEmpty
              ? const EmptyState(
                  icon: Icons.table_rows_outlined,
                  title: 'No results found',
                  message: 'There are no published results for this period.',
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.icon(
                            onPressed: _exportingPdf ? null : _exportReportCard,
                            icon: _exportingPdf
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.download_outlined),
                            label: Text(
                              _exportingPdf
                                  ? 'Preparing PDF...'
                                  : 'Download report card',
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (constraints.maxWidth < 620)
                          Column(
                            children: _results.map(_ResultCard.new).toList(),
                          )
                        else
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minWidth: constraints.maxWidth,
                              ),
                              child: DataTable(
                                columns: const [
                                  DataColumn(label: Text('Course')),
                                  DataColumn(label: Text('Title')),
                                  DataColumn(label: Text('Score')),
                                  DataColumn(label: Text('Grade')),
                                  DataColumn(label: Text('Credits')),
                                  DataColumn(label: Text('Status')),
                                ],
                                rows: _results.map((row) {
                                  final course =
                                      row['courses'] as Map<String, dynamic>?;
                                  return DataRow(
                                    cells: [
                                      DataCell(
                                        Text(
                                          '${course?['course_code'] ?? '-'}',
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          '${course?['course_title'] ?? '-'}',
                                        ),
                                      ),
                                      DataCell(Text('${row['score']}')),
                                      DataCell(Text('${row['grade'] ?? '-'}')),
                                      DataCell(
                                        Text(
                                          '${course?['credit_value'] ?? '-'}',
                                        ),
                                      ),
                                      DataCell(Text('${row['result_status']}')),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  final Map<String, dynamic> row;
  const _ResultCard(this.row);

  @override
  Widget build(BuildContext context) {
    final course = row['courses'] as Map<String, dynamic>?;
    final year = row['academic_years'] as Map<String, dynamic>?;
    final status = '${row['result_status'] ?? 'Published'}';
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${course?['course_code'] ?? '-'}',
            style: const TextStyle(
              color: AppColors.blue,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${course?['course_title'] ?? '-'}',
            style: const TextStyle(
              color: AppColors.text,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (year != null) ...[
            const SizedBox(height: 4),
            Text(
              '${year['name']}',
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1),
          ),
          Row(
            children: [
              _ResultValue(label: 'Score', value: '${row['score']}'),
              _ResultValue(label: 'Grade', value: '${row['grade'] ?? '-'}'),
              _ResultValue(
                label: 'Credits',
                value: '${course?['credit_value'] ?? '-'}',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.lightBlue,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: const TextStyle(
                color: AppColors.blue,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultValue extends StatelessWidget {
  final String label;
  final String value;
  const _ResultValue({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 3),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
