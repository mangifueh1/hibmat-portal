import 'package:flutter/material.dart';

import '../../../shared/widgets/page_widgets.dart';
import '../data/admin_repository.dart';
import 'widgets/admin_responsive_table.dart';

class ResultsManagementScreen extends StatefulWidget {
  const ResultsManagementScreen({super.key});

  @override
  State<ResultsManagementScreen> createState() =>
      _ResultsManagementScreenState();
}

class _ResultsManagementScreenState extends State<ResultsManagementScreen> {
  final _repo = AdminRepository();
  List<Map<String, dynamic>> _uploads = [];
  bool _loading = true;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _uploads = await _repo.uploads();
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _uploads.where((row) {
      final course = row['courses'] as Map<String, dynamic>?;
      return '${course?['course_code']} ${course?['course_title']} ${row['status']}'
          .toLowerCase()
          .contains(_search.toLowerCase());
    }).toList();
    return ListView(
      children: [
        const PageHeader(
          title: 'Results Management',
          subtitle: 'Inspect all uploaded result batches',
        ),
        DataPanel(
          child: Column(
            children: [
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Search uploads',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => _search = v),
              ),
              const SizedBox(height: 12),
              _loading
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    )
                  : filtered.isEmpty
                  ? const EmptyState(
                      icon: Icons.fact_check_outlined,
                      title: 'No uploads found',
                      message: 'Uploaded result batches will appear here.',
                    )
                  : AdminResponsiveDataTable(
                      columns: const [
                        DataColumn(label: Text('Teacher')),
                        DataColumn(label: Text('Course')),
                        DataColumn(label: Text('Faculty')),
                        DataColumn(label: Text('Department')),
                        DataColumn(label: Text('Year')),
                        DataColumn(label: Text('Semester')),
                        DataColumn(label: Text('Records')),
                        DataColumn(label: Text('Status')),
                      ],
                      rows: filtered.map((row) {
                        final teacher =
                            row['profiles'] as Map<String, dynamic>?;
                        final course =
                            row['courses'] as Map<String, dynamic>?;
                        final faculty =
                            row['faculties'] as Map<String, dynamic>?;
                        final department =
                            row['departments'] as Map<String, dynamic>?;
                        final year =
                            row['academic_years'] as Map<String, dynamic>?;
                        final semester =
                            row['semesters'] as Map<String, dynamic>?;
                        return DataRow(
                          cells: [
                            DataCell(Text('${teacher?['full_name'] ?? '-'}')),
                            DataCell(
                              Text('${course?['course_code'] ?? '-'}'),
                            ),
                            DataCell(Text('${faculty?['name'] ?? '-'}')),
                            DataCell(Text('${department?['name'] ?? '-'}')),
                            DataCell(Text('${year?['name'] ?? '-'}')),
                            DataCell(Text('${semester?['name'] ?? '-'}')),
                            DataCell(
                              Text(
                                '${row['valid_records'] ?? row['total_records']}',
                              ),
                            ),
                            DataCell(Text('${row['status']}')),
                          ],
                        );
                      }).toList(),
                      records: filtered,
                      mobileItemBuilder: (context, row) {
                        final teacher =
                            row['profiles'] as Map<String, dynamic>?;
                        final course =
                            row['courses'] as Map<String, dynamic>?;
                        final faculty =
                            row['faculties'] as Map<String, dynamic>?;
                        final department =
                            row['departments'] as Map<String, dynamic>?;
                        final year =
                            row['academic_years'] as Map<String, dynamic>?;
                        final semester =
                            row['semesters'] as Map<String, dynamic>?;
                        return AdminMobileRecordCard(
                          title: '${course?['course_code'] ?? '-'}',
                          subtitle: '${course?['course_title'] ?? '-'}',
                          details: [
                            ('Teacher', '${teacher?['full_name'] ?? '-'}'),
                            ('Faculty', '${faculty?['name'] ?? '-'}'),
                            ('Department', '${department?['name'] ?? '-'}'),
                            ('Academic year', '${year?['name'] ?? '-'}'),
                            ('Semester', '${semester?['name'] ?? '-'}'),
                            (
                              'Records',
                              '${row['valid_records'] ?? row['total_records']}',
                            ),
                          ],
                          trailing: Chip(label: Text('${row['status']}')),
                        );
                      },
                    ),
            ],
          ),
        ),
      ],
    );
  }
}
