import 'package:flutter/material.dart';

import '../../../shared/widgets/page_widgets.dart';
import '../data/admin_repository.dart';
import 'widgets/admin_dashboard_widgets.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _repo = AdminRepository();
  final _counts = <String, int>{};
  List<Map<String, dynamic>> _uploads = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final tables = [
        'profiles',
        'faculties',
        'departments',
        'courses',
        'result_uploads',
      ];
      for (final table in tables) {
        _counts[table] = await _repo.count(table);
      }
      final students = await _repo.profiles('student');
      final teachers = await _repo.profiles('teacher');
      _counts['student_profiles'] = students.length;
      _counts['teacher_profiles'] = teachers.length;
      _uploads = await _repo.uploads();
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const PageHeader(
          title: 'Administration Dashboard',
          subtitle: 'Academic structure and results overview',
        ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(40),
            child: Center(child: CircularProgressIndicator()),
          )
        else
          AdminOverviewStats(counts: _counts),
        const SizedBox(height: 16),
        AdminRecentUploads(uploads: _uploads),
      ],
    );
  }
}
