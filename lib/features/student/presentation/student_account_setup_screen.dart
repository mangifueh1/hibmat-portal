import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/supabase_config.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/widgets/network_error_dialog.dart';
import '../data/student_repository.dart';

class StudentAccountSetupScreen extends ConsumerStatefulWidget {
  const StudentAccountSetupScreen({super.key});

  @override
  ConsumerState<StudentAccountSetupScreen> createState() =>
      _StudentAccountSetupScreenState();
}

class _StudentAccountSetupScreenState
    extends ConsumerState<StudentAccountSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _matricule = TextEditingController();
  final _repo = StudentRepository();
  late final Map<String, dynamic>? _profile;
  List<Map<String, dynamic>> _faculties = [];
  List<Map<String, dynamic>> _departments = [];
  String? _facultyId;
  String? _departmentId;
  bool _matriculeLocked = false;
  bool _loading = true;
  bool _saving = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _profile = ref.read(authProvider).valueOrNull?.profile;
    final existingMatricule = _profile?['matricule'] as String?;
    _matricule.text = existingMatricule?.trim() ?? '';
    _matriculeLocked = _matricule.text.isNotEmpty;
    _loadOptions();
  }

  @override
  void dispose() {
    _matricule.dispose();
    super.dispose();
  }

  Future<void> _loadOptions() async {
    List<Map<String, dynamic>> faculties = [];
    List<Map<String, dynamic>> departments = [];
    String? facultyId;
    String? departmentId;
    try {
      faculties = await _repo.faculties();
      final currentFacultyId = _profile?['faculty_id'] as String?;
      final currentDepartmentId = _profile?['department_id'] as String?;
      if (currentFacultyId != null &&
          faculties.any((row) => row['id'] == currentFacultyId)) {
        facultyId = currentFacultyId;
        departments = await _repo.departments(currentFacultyId);
        if (departments.any((row) => row['id'] == currentDepartmentId)) {
          departmentId = currentDepartmentId;
        }
      }
    } catch (error) {
      _loadError = error.toString();
      if (mounted) showNetworkErrorDialogIfNeeded(context, error);
    }
    if (!mounted) return;
    setState(() {
      _faculties = faculties;
      _departments = departments;
      _facultyId = facultyId;
      _departmentId = departmentId;
      _loading = false;
    });
  }

  Future<void> _selectFaculty(String? facultyId) async {
    setState(() {
      _facultyId = facultyId;
      _departmentId = null;
      _departments = [];
      _loading = facultyId != null;
      _loadError = null;
    });
    if (facultyId == null) return;
    try {
      final departments = await _repo.departments(facultyId);
      if (!mounted || _facultyId != facultyId) return;
      _departments = departments;
    } catch (error) {
      if (!mounted || _facultyId != facultyId) return;
      _loadError = error.toString();
      showNetworkErrorDialogIfNeeded(context, error);
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _reviewAndSave() async {
    if (!_formKey.currentState!.validate()) return;

    final faculty = _faculties.firstWhere((row) => row['id'] == _facultyId);
    final department = _departments.firstWhere(
      (row) => row['id'] == _departmentId,
    );
    final fullName = '${_profile?['full_name'] ?? 'Student'}';
    final email =
        '${_profile?['email'] ?? SupabaseConfig.client.auth.currentUser?.email ?? '-'}';
    final matricule = _matricule.text.trim().toUpperCase();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm your information'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ConfirmationRow(label: 'Full name', value: fullName),
              _ConfirmationRow(label: 'Email', value: email),
              _ConfirmationRow(label: 'Matricule', value: matricule),
              _ConfirmationRow(label: 'Faculty', value: '${faculty['name']}'),
              _ConfirmationRow(
                label: 'Department',
                value: '${department['name']}',
              ),
              const SizedBox(height: 12),
              const Text(
                'Please check your matricule carefully. It cannot be changed after confirmation and will be used to match and fetch your results.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Review again'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Confirm information'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _saving = true);
    try {
      await _repo.saveAcademicProfile(
        matricule: matricule,
        facultyId: _facultyId!,
        departmentId: _departmentId!,
      );
      ref.invalidate(authProvider);
      await ref.read(authProvider.future);
      if (mounted) context.go('/student');
    } catch (error) {
      if (mounted) {
        if (!showNetworkErrorDialogIfNeeded(context, error)) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error.toString())));
        }
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set up your account')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Academic information',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          const Text(
            'Complete your student details. You will review and confirm everything before continuing to your dashboard.',
          ),
          const SizedBox(height: 24),
          if (_loadError != null) ...[
            Text(
              _loadError!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            const SizedBox(height: 12),
          ],
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _matricule,
                  readOnly: _matriculeLocked,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Matricule',
                    prefixIcon: Icon(Icons.badge_outlined),
                    helperText: 'Enter it correctly. It cannot be changed later and is used to fetch your results.',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter your matricule'
                      : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  key: ValueKey('faculty-$_facultyId'),
                  isExpanded: true,
                  initialValue: _facultyId,
                  decoration: const InputDecoration(labelText: 'Faculty'),
                  items: _faculties
                      .map(
                        (row) => DropdownMenuItem(
                          value: row['id'] as String,
                          child: Text(
                            row['name'] as String,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  validator: (value) =>
                      value == null ? 'Select your faculty' : null,
                  onChanged: _loading || _saving ? null : _selectFaculty,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  key: ValueKey('department-$_facultyId'),
                  isExpanded: true,
                  initialValue: _departmentId,
                  decoration: const InputDecoration(labelText: 'Department'),
                  items: _departments
                      .map(
                        (row) => DropdownMenuItem(
                          value: row['id'] as String,
                          child: Text(
                            row['name'] as String,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  validator: (value) =>
                      value == null ? 'Select your department' : null,
                  onChanged: _facultyId == null || _loading || _saving
                      ? null
                      : (value) => setState(() => _departmentId = value),
                ),
                if (_loading) ...[
                  const SizedBox(height: 16),
                  const Center(child: CircularProgressIndicator()),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _saving || _loading ? null : _reviewAndSave,
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Review and continue'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfirmationRow extends StatelessWidget {
  const _ConfirmationRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
