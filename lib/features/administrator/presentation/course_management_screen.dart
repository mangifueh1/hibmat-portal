import 'package:flutter/material.dart';

import '../../../shared/widgets/page_widgets.dart';
import '../data/admin_repository.dart';
import 'widgets/admin_responsive_table.dart';

class CourseManagementScreen extends StatefulWidget {
  const CourseManagementScreen({super.key});

  @override
  State<CourseManagementScreen> createState() => _CourseManagementScreenState();
}

class _CourseManagementScreenState extends State<CourseManagementScreen> {
  final _repo = AdminRepository();
  List<Map<String, dynamic>> _courses = [];
  List<Map<String, dynamic>> _departments = [];
  String _search = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final values = await Future.wait([_repo.courses(), _repo.departments()]);
      _courses = values[0];
      _departments = values[1];
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _addCourse() async {
    if (_departments.isEmpty) return;
    final code = TextEditingController();
    final title = TextEditingController();
    final credits = TextEditingController(text: '3');
    String? departmentId = _departments.first['id'] as String?;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add course'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: departmentId,
                  decoration: const InputDecoration(labelText: 'Department'),
                  items: _departments
                      .map(
                        (v) => DropdownMenuItem(
                          value: v['id'] as String,
                          child: Text(v['name'] as String),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setDialogState(() => departmentId = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: code,
                  decoration: const InputDecoration(labelText: 'Course code'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: title,
                  decoration: const InputDecoration(labelText: 'Course title'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: credits,
                  decoration: const InputDecoration(labelText: 'Credit value'),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true && departmentId != null) {
      await _repo.insertCourse(
        departmentId!,
        code.text.trim().toUpperCase(),
        title.text.trim(),
        int.tryParse(credits.text) ?? 0,
      );
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _courses.where((row) {
      final text = '${row['course_code']} ${row['course_title']}'.toLowerCase();
      return text.contains(_search.toLowerCase());
    }).toList();
    return ListView(
      children: [
        PageHeader(
          title: 'Course Management',
          action: FilledButton(
            onPressed: _addCourse,
            child: const Text('Add course'),
          ),
        ),
        DataPanel(
          child: Column(
            children: [
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Search courses',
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
                      icon: Icons.menu_book_outlined,
                      title: 'No courses',
                      message: 'Add a course to get started.',
                    )
                  : AdminResponsiveDataTable(
                      columns: const [
                        DataColumn(label: Text('Code')),
                        DataColumn(label: Text('Title')),
                        DataColumn(label: Text('Credits')),
                        DataColumn(label: Text('Department')),
                        DataColumn(label: Text('Actions')),
                      ],
                      rows: filtered.map((row) {
                        final department =
                            row['departments'] as Map<String, dynamic>?;
                        return DataRow(
                          cells: [
                            DataCell(Text('${row['course_code']}')),
                            DataCell(Text('${row['course_title']}')),
                            DataCell(Text('${row['credit_value']}')),
                            DataCell(Text('${department?['name'] ?? '-'}')),
                            DataCell(
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () async {
                                  await _repo.delete(
                                    'courses',
                                    row['id'] as String,
                                  );
                                  await _load();
                                },
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                      records: filtered,
                      mobileItemBuilder: (context, row) {
                        final department =
                            row['departments'] as Map<String, dynamic>?;
                        return AdminMobileRecordCard(
                          title: '${row['course_code']}',
                          subtitle: '${row['course_title']}',
                          details: [
                            ('Credits', '${row['credit_value']}'),
                            ('Department', '${department?['name'] ?? '-'}'),
                          ],
                          trailing: IconButton(
                            tooltip: 'Delete course',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              await _repo.delete(
                                'courses',
                                row['id'] as String,
                              );
                              await _load();
                            },
                          ),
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
