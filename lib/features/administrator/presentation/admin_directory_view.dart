import 'package:flutter/material.dart';

import '../../../shared/widgets/page_widgets.dart';
import 'widgets/admin_responsive_table.dart';

class AdminDirectoryView extends StatelessWidget {
  final String title;
  final String subtitle;
  final String search;
  final bool loading;
  final String? loadError;
  final List<Map<String, dynamic>> rows;
  final ValueChanged<String> onSearch;
  final String role;
  final ValueChanged<String>? onApprove;

  const AdminDirectoryView({
    required this.title,
    required this.subtitle,
    required this.search,
    required this.loading,
    this.loadError,
    required this.rows,
    required this.onSearch,
    required this.role,
    this.onApprove,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        PageHeader(title: title, subtitle: subtitle),
        DataPanel(
          child: Column(
            children: [
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Search',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: onSearch,
              ),
              const SizedBox(height: 12),
              loading
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    )
                  : loadError != null
                  ? LoadErrorState(message: loadError!)
                  : rows.isEmpty
                  ? const EmptyState(
                      icon: Icons.person_search_outlined,
                      title: 'No profiles found',
                      message: 'No matching read-only records are available.',
                    )
                  : AdminResponsiveDataTable(
                      columns: [
                        const DataColumn(label: Text('Full name')),
                        const DataColumn(label: Text('Email')),
                        if (role == 'student')
                          const DataColumn(label: Text('Matricule')),
                        const DataColumn(label: Text('Faculty')),
                        const DataColumn(label: Text('Department')),
                        if (role == 'teacher')
                          const DataColumn(label: Text('Approval')),
                      ],
                      rows: rows.map((row) {
                        final faculty =
                            row['faculties'] as Map<String, dynamic>?;
                        final department =
                            row['departments'] as Map<String, dynamic>?;
                        return DataRow(
                          cells: [
                            DataCell(Text('${row['full_name']}')),
                            DataCell(Text('${row['email']}')),
                            if (role == 'student')
                              DataCell(Text('${row['matricule'] ?? '-'}')),
                            DataCell(Text('${faculty?['name'] ?? '-'}')),
                            DataCell(Text('${department?['name'] ?? '-'}')),
                            if (role == 'teacher')
                              DataCell(
                                row['teacher_approved'] == true
                                    ? const Chip(
                                        avatar: Icon(
                                          Icons.verified_outlined,
                                          size: 18,
                                        ),
                                        label: Text('Approved'),
                                      )
                                    : FilledButton.tonal(
                                        onPressed: () => onApprove?.call(
                                          row['id'] as String,
                                        ),
                                        child: const Text('Approve'),
                                      ),
                              ),
                          ],
                        );
                      }).toList(),
                      records: rows,
                      mobileItemBuilder: (context, row) {
                        final faculty =
                            row['faculties'] as Map<String, dynamic>?;
                        final department =
                            row['departments'] as Map<String, dynamic>?;
                        final teacherApproved =
                            row['teacher_approved'] == true;
                        return AdminMobileRecordCard(
                          title: '${row['full_name']}',
                          subtitle: '${row['email']}',
                          details: [
                            if (role == 'student')
                              ('Matricule', '${row['matricule'] ?? '-'}'),
                            ('Faculty', '${faculty?['name'] ?? '-'}'),
                            ('Department', '${department?['name'] ?? '-'}'),
                          ],
                          trailing: role == 'teacher'
                              ? teacherApproved
                                    ? const Chip(
                                        avatar: Icon(
                                          Icons.verified_outlined,
                                          size: 18,
                                        ),
                                        label: Text('Approved'),
                                      )
                                    : FilledButton.tonal(
                                        onPressed: () => onApprove?.call(
                                          row['id'] as String,
                                        ),
                                        child: const Text('Approve'),
                                      )
                              : null,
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
