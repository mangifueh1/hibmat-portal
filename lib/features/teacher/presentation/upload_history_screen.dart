import 'package:flutter/material.dart';

import '../../../shared/widgets/network_error_dialog.dart';
import '../../../shared/widgets/page_widgets.dart';
import '../data/teacher_repository.dart';

class UploadHistoryScreen extends StatefulWidget {
  const UploadHistoryScreen({super.key});

  @override
  State<UploadHistoryScreen> createState() => _UploadHistoryScreenState();
}

class _UploadHistoryScreenState extends State<UploadHistoryScreen> {
  final _repo = TeacherRepository();
  List<Map<String, dynamic>> _uploads = [];
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _uploads = await _repo.uploads();
    } catch (error) {
      _loadError = error.toString();
      if (mounted) showNetworkErrorDialogIfNeeded(context, error);
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const PageHeader(
          title: 'Upload History',
          subtitle: 'Previous examination result batches',
        ),
        DataPanel(
          child: _loading
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              : _loadError != null
              ? LoadErrorState(message: _loadError!)
              : _uploads.isEmpty
              ? const EmptyState(
                  icon: Icons.history_outlined,
                  title: 'No upload history',
                  message: 'Uploaded batches will appear here.',
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Course')),
                      DataColumn(label: Text('Academic year')),
                      DataColumn(label: Text('Semester')),
                      DataColumn(label: Text('Records')),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Uploaded')),
                    ],
                    rows: _uploads.map((row) {
                      final course = row['courses'] as Map<String, dynamic>?;
                      final year =
                          row['academic_years'] as Map<String, dynamic>?;
                      final semester =
                          row['semesters'] as Map<String, dynamic>?;
                      return DataRow(
                        cells: [
                          DataCell(Text('${course?['course_code'] ?? '-'}')),
                          DataCell(Text('${year?['name'] ?? '-'}')),
                          DataCell(Text('${semester?['name'] ?? '-'}')),
                          DataCell(
                            Text(
                              (row['valid_records'] ?? row['total_records'])
                                  .toString(),
                            ),
                          ),
                          DataCell(Text(row['status'] as String)),
                          DataCell(
                            Text(
                              row['created_at']?.toString().split('T').first ??
                                  '-',
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
        ),
      ],
    );
  }
}
