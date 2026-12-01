import 'package:flutter/material.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/network_error_dialog.dart';
import '../../../shared/widgets/page_widgets.dart';
import '../data/student_repository.dart';

class StudentProfileScreen extends StatefulWidget {
  final Map<String, dynamic>? profile;
  const StudentProfileScreen({super.key, this.profile});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  final _password = TextEditingController();
  final _passwordFormKey = GlobalKey<FormState>();
  bool _loading = false;
  bool _passwordVisible = false;

  Future<void> _changePassword() async {
    if (!_passwordFormKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await StudentRepository().changePassword(_password.text);
      if (mounted) {
        _password.clear();
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Password updated')));
      }
    } catch (error) {
      if (mounted) {
        if (!showNetworkErrorDialogIfNeeded(context, error)) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error.toString())));
        }
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    try {
      await SupabaseConfig.client.auth.signOut();
    } catch (error) {
      if (mounted && !showNetworkErrorDialogIfNeeded(context, error)) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fullName = widget.profile?['full_name'] as String?;
    final displayName = fullName?.trim().isNotEmpty == true
        ? fullName!.trim()
        : 'Student';
    final initials = fullName?.trim().isNotEmpty == true
        ? fullName!.trim().substring(0, 1).toUpperCase()
        : 'S';
    final faculty = widget.profile?['faculties'] as Map<String, dynamic>?;
    final department = widget.profile?['departments'] as Map<String, dynamic>?;
    final email =
        widget.profile?['email'] ??
        SupabaseConfig.client.auth.currentUser?.email ??
        '-';
    return ListView(
      children: [
        const PageHeader(
          title: 'My Profile',
          subtitle: 'Your personal and academic information',
        ),
        DataPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: AppColors.lightBlue,
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: AppColors.blue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          email,
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const Text(
                'Academic information',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              _ProfileInfo(
                label: 'Matricule',
                value: '${widget.profile?['matricule'] ?? '-'}',
              ),
              _ProfileInfo(
                label: 'Faculty',
                value: '${faculty?['name'] ?? 'Not assigned'}',
              ),
              _ProfileInfo(
                label: 'Department',
                value: '${department?['name'] ?? 'Not assigned'}',
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 16),
              Text('Security', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Form(
                key: _passwordFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _password,
                      obscureText: !_passwordVisible,
                      decoration: InputDecoration(
                        labelText: 'New password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: _passwordVisible
                              ? 'Hide password'
                              : 'Show password',
                          onPressed: () => setState(
                            () => _passwordVisible = !_passwordVisible,
                          ),
                          icon: Icon(
                            _passwordVisible
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                      ),
                      validator: (value) => value == null || value.length < 8
                          ? 'Use at least 8 characters'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _loading ? null : _changePassword,
                      child: _loading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Change password'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout_outlined),
                label: const Text('Log out'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
class _ProfileInfo extends StatelessWidget {
  final String label;
  final String value;
  const _ProfileInfo({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 104,
            child: Text(label, style: const TextStyle(color: AppColors.muted)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
