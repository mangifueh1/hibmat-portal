import 'package:flutter/material.dart';

import '../../../shared/widgets/network_error_dialog.dart';
import '../../../shared/widgets/page_widgets.dart';
import '../data/teacher_repository.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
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
    final published = _uploads
        .where((row) => row['status'] == 'published')
        .length;
    return ListView(
      children: [
        const PageHeader(
          title: 'Good day, Teacher',
          subtitle: 'Results upload overview',
        ),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: MediaQuery.sizeOf(context).width < 600 ? 18 : 28,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cards = [
                _TeacherStatCard(
                  label: 'Total uploads',
                  value: _loadError == null ? '${_uploads.length}' : '—',
                  icon: Icons.upload_file_outlined,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                _TeacherStatCard(
                  label: 'Published',
                  value: _loadError == null ? '$published' : '—',
                  icon: Icons.check_circle_outline,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ];
              if (constraints.maxWidth < 360) {
                return Column(
                  children: [
                    for (final card in cards) ...[
                      card,
                      if (card != cards.last) const SizedBox(height: 10),
                    ],
                  ],
                );
              }
              return Row(
                children: [
                  for (var index = 0; index < cards.length; index++) ...[
                    Expanded(child: cards[index]),
                    if (index < cards.length - 1) const SizedBox(width: 10),
                  ],
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        DataPanel(
          padding: const EdgeInsets.symmetric(vertical: 16),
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
                  title: 'No uploads yet',
                  message: 'Upload a result file to begin.',
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Recent uploads',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ..._uploads.take(5).map((row) {
                      final course = row['courses'] as Map<String, dynamic>?;
                      return SizedBox(
                        width: double.infinity,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          tileColor: Theme.of(context)
                              .colorScheme
                              .surfaceContainerLow,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          leading: const Icon(Icons.description_outlined),
                          title: Text(
                            '${course?['course_code'] ?? '-'} — ${course?['course_title'] ?? '-'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${row['file_name']} · ${row['total_records']} records',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Text(
                            (row['status'] as String).toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
        ),
      ],
    );
  }
}
class _TeacherStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _TeacherStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 21),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(color: scheme.onSurface, fontSize: 21),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
