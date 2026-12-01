import 'package:flutter/material.dart';

import '../../../shared/widgets/network_error_dialog.dart';
import '../data/admin_repository.dart';
import 'admin_directory_view.dart';

class TeacherDirectoryScreen extends StatefulWidget {
  const TeacherDirectoryScreen({super.key});

  @override
  State<TeacherDirectoryScreen> createState() => _TeacherDirectoryScreenState();
}

class _TeacherDirectoryScreenState extends State<TeacherDirectoryScreen> {
  final _repo = AdminRepository();
  List<Map<String, dynamic>> _teachers = [];
  String _search = '';
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _teachers = await _repo.profiles('teacher');
      _loadError = null;
    } catch (error) {
      _loadError = error.toString();
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _approve(String teacherId) async {
    try {
      await _repo.approveTeacher(teacherId);
      await _load();
    } catch (error) {
      if (mounted && !showNetworkErrorDialogIfNeeded(context, error)) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _teachers
        .where(
          (row) => '${row['full_name']} ${row['email']}'.toLowerCase().contains(
            _search.toLowerCase(),
          ),
        )
        .toList();
    return AdminDirectoryView(
      title: 'Teacher Directory',
      subtitle: 'Review teacher accounts and approve access requests',
      search: _search,
      loading: _loading,
      loadError: _loadError,
      rows: filtered,
      onSearch: (v) => setState(() => _search = v),
      role: 'teacher',
      onApprove: _approve,
    );
  }
}
