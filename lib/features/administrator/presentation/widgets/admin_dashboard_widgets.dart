import 'package:flutter/material.dart';

import '../../../../shared/widgets/page_widgets.dart';

class AdminOverviewStats extends StatelessWidget {
  final Map<String, int> counts;

  const AdminOverviewStats({super.key, required this.counts});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Students', counts['student_profiles'] ?? 0, Icons.school_outlined),
      ('Teachers', counts['teacher_profiles'] ?? 0, Icons.people_outline),
      ('Faculties', counts['faculties'] ?? 0, Icons.apartment_outlined),
      ('Departments', counts['departments'] ?? 0, Icons.account_tree_outlined),
      ('Courses', counts['courses'] ?? 0, Icons.menu_book_outlined),
      (
        'Uploaded results',
        counts['result_uploads'] ?? 0,
        Icons.fact_check_outlined,
      ),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: MediaQuery.sizeOf(context).width < 600 ? 18 : 28,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth < 360
              ? 1
              : constraints.maxWidth < 720
              ? 2
              : constraints.maxWidth < 1100
              ? 3
              : 4;
          final cardHeight = constraints.maxWidth < 360
              ? 120.0
              : constraints.maxWidth < 720
              ? 108.0
              : 112.0;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: cardHeight,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              return StatCard(
                label: item.$1,
                value: '${item.$2}',
                icon: item.$3,
              );
            },
          );
        },
      ),
    );
  }
}

class AdminRecentUploads extends StatelessWidget {
  final List<Map<String, dynamic>> uploads;

  const AdminRecentUploads({super.key, required this.uploads});

  @override
  Widget build(BuildContext context) {
    return DataPanel(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: uploads.isEmpty
          ? const EmptyState(
              icon: Icons.history_outlined,
              title: 'No upload activity',
              message: 'Published and draft result uploads will appear here.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Recent upload activity',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 8),
                ...uploads.take(5).map((row) {
                  final course = row['courses'] as Map<String, dynamic>?;
                  return SizedBox(
                    width: double.infinity,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      title: Text(
                        '${course?['course_code'] ?? '-'} — ${course?['course_title'] ?? '-'}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text('${row['total_records']} records'),
                      trailing: Text(
                        '${row['status']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  );
                }),
              ],
            ),
    );
  }
}
