import 'package:flutter/material.dart';

import '../data/admin_repository.dart';
import 'admin_directory_view.dart';

class StudentDirectoryScreen extends StatefulWidget {
  const StudentDirectoryScreen({super.key});

  @override
  State<StudentDirectoryScreen> createState() => _StudentDirectoryScreenState();
}

class _StudentDirectoryScreenState extends State<StudentDirectoryScreen> {
  final _repo = AdminRepository();
  List<Map<String, dynamic>> _students = [];
  String _search = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _students = await _repo.profiles('student');
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _students
        .where(
          (row) => '${row['full_name']} ${row['matricule']} ${row['email']}'
              .toLowerCase()
              .contains(_search.toLowerCase()),
        )
        .toList();
    return AdminDirectoryView(
      title: 'Student Directory',
      subtitle: 'Read-only student information',
      search: _search,
      loading: _loading,
      rows: filtered,
      onSearch: (v) => setState(() => _search = v),
      role: 'student',
    );
  }
}
