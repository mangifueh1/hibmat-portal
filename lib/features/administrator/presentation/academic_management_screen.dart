import 'package:flutter/material.dart';

import '../../../shared/widgets/network_error_dialog.dart';
import '../../../shared/widgets/page_widgets.dart';
import '../data/admin_repository.dart';

class AcademicManagementScreen extends StatefulWidget {
  const AcademicManagementScreen({super.key});

  @override
  State<AcademicManagementScreen> createState() =>
      _AcademicManagementScreenState();
}

class _AcademicManagementScreenState extends State<AcademicManagementScreen> {
  final _repo = AdminRepository();
  List<Map<String, dynamic>> _faculties = [];
  List<Map<String, dynamic>> _departments = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final values = await Future.wait([
        _repo.faculties(),
        _repo.departments(),
      ]);
      _faculties = values[0];
      _departments = values[1];
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _addFaculty() async {
    final name = TextEditingController();
    final code = TextEditingController();
    final description = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add faculty'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Faculty name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: code,
                decoration: const InputDecoration(labelText: 'Faculty code'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: description,
                decoration: const InputDecoration(labelText: 'Description'),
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
    );
    if (confirmed != true || name.text.trim().isEmpty) return;
    await _repo.insertFaculty(
      name.text.trim(),
      code.text.trim().toUpperCase(),
      description.text.trim(),
    );
    await _load();
  }

  Future<void> _addDepartment(String facultyId) async {
    final name = TextEditingController();
    final code = TextEditingController();
    final description = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add department'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Department name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: code,
                decoration: const InputDecoration(labelText: 'Department code'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: description,
                decoration: const InputDecoration(labelText: 'Description'),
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
    );
    if (confirmed == true && name.text.trim().isNotEmpty) {
      await _repo.insertDepartment(
        facultyId,
        name.text.trim(),
        code.text.trim().toUpperCase(),
        description.text.trim(),
      );
      await _load();
    }
  }

  Future<void> _delete(String table, String id, String label) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm deletion'),
        content: Text(
          'Delete $label? Existing linked records may prevent this operation.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _repo.delete(table, id);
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
    return ListView(
      children: [
        PageHeader(
          title: 'Faculties & Departments',
          action: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton(
                onPressed: _addFaculty,
                child: const Text('Add faculty'),
              ),
            ],
          ),
        ),
        DataPanel(
          child: _loading
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              : _faculties.isEmpty
              ? const EmptyState(
                  icon: Icons.account_tree_outlined,
                  title: 'No faculties yet',
                  message: 'Add a faculty before creating its departments.',
                )
              : Column(
                  children: _faculties.map((faculty) {
                    final facultyDepartments = _departments
                        .where(
                          (department) =>
                              department['faculty_id'] == faculty['id'],
                        )
                        .toList();
                    return SizedBox(
                      width: double.infinity,
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ExpansionTile(
                          leading: const Icon(Icons.apartment_outlined),
                          title: Text('${faculty['name']}'),
                          subtitle: Text(
                            '${faculty['code']} · ${facultyDepartments.length} departments',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Delete faculty',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _delete(
                                  'faculties',
                                  faculty['id'] as String,
                                  '${faculty['name']}',
                                ),
                              ),
                              const Icon(Icons.expand_more),
                            ],
                          ),
                          children: [
                            if (facultyDepartments.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(16),
                                child: Text(
                                  'No departments in this faculty yet.',
                                ),
                              ),
                            ...facultyDepartments.map(
                              (department) => SizedBox(
                                width: double.infinity,
                                child: ListTile(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  leading: const Icon(
                                    Icons.account_tree_outlined,
                                  ),
                                  title: Text(
                                    '${department['name']}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    '${department['code']}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: IconButton(
                                    tooltip: 'Delete department',
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () => _delete(
                                      'departments',
                                      department['id'] as String,
                                      '${department['name']}',
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: double.infinity,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  12,
                                ),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: TextButton.icon(
                                    onPressed: () =>
                                        _addDepartment(faculty['id'] as String),
                                    icon: const Icon(Icons.add),
                                    label: const Text('Add department'),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }
}
