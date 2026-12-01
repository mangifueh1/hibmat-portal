import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/supabase_config.dart';
import '../../../shared/widgets/network_error_dialog.dart';
import 'auth_widgets.dart';

class RegisterScreen extends StatefulWidget {
  final bool isTeacher;
  const RegisterScreen({super.key, this.isTeacher = false});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  bool _passwordVisible = false;
  bool _confirmVisible = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await SupabaseConfig.client.auth.signUp(
        email: _email.text.trim(),
        password: _password.text,
        data: {
          'full_name': _name.text.trim(),
          'role': widget.isTeacher ? 'teacher' : 'student',
        },
      );
      if (mounted) {
        if (SupabaseConfig.client.auth.currentSession != null) {
          context.go(
            widget.isTeacher
                ? '/teacher/pending-approval'
                : '/student/account-setup',
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.isTeacher
                    ? 'Teacher account request received. Check your email to confirm your account, then sign in to wait for administrator approval.'
                    : 'Account created. Check your email to confirm it, then sign in to finish setting up your account.',
              ),
            ),
          );
          context.go('/login');
        }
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
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: widget.isTeacher ? 'Teacher registration' : 'Student registration',
      subtitle: widget.isTeacher
          ? 'Request access to upload student results'
          : 'Create your academic portal account',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _name,
              decoration: authDecoration('Full name', Icons.person_outline),
              validator: (value) => value == null || value.trim().length < 3
                  ? 'Enter your full name'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _email,
              decoration: authDecoration('Email address', Icons.email_outlined),
              keyboardType: TextInputType.emailAddress,
              validator: (value) => value == null || !value.contains('@')
                  ? 'Enter a valid email'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _password,
              decoration: authDecoration('Password', Icons.lock_outline)
                  .copyWith(
                    suffixIcon: IconButton(
                      tooltip: _passwordVisible
                          ? 'Hide password'
                          : 'Show password',
                      onPressed: () =>
                          setState(() => _passwordVisible = !_passwordVisible),
                      icon: Icon(
                        _passwordVisible
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ),
              obscureText: !_passwordVisible,
              validator: (value) => value == null || value.length < 8
                  ? 'Minimum 8 characters'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _confirm,
              decoration:
                  authDecoration(
                    'Confirm password',
                    Icons.lock_reset_outlined,
                  ).copyWith(
                    suffixIcon: IconButton(
                      tooltip: _confirmVisible
                          ? 'Hide password'
                          : 'Show password',
                      onPressed: () =>
                          setState(() => _confirmVisible = !_confirmVisible),
                      icon: Icon(
                        _confirmVisible
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ),
              obscureText: !_confirmVisible,
              validator: (value) =>
                  value != _password.text ? 'Passwords do not match' : null,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      widget.isTeacher
                          ? 'Request teacher account'
                          : 'Create account',
                    ),
            ),
            TextButton(
              onPressed: () => context.go('/login'),
              child: const Text('Already have an account? Sign in'),
            ),
          ],
        ),
      ),
    );
  }
}
