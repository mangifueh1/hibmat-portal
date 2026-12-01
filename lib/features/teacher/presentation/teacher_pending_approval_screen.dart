import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/widgets/network_error_dialog.dart';
import '../../authentication/presentation/auth_widgets.dart';

class TeacherPendingApprovalScreen extends ConsumerWidget {
  const TeacherPendingApprovalScreen({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    try {
      await SupabaseConfig.client.auth.signOut();
      ref.invalidate(authProvider);
      if (context.mounted) context.go('/login');
    } catch (error) {
      if (context.mounted && !showNetworkErrorDialogIfNeeded(context, error)) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AuthScaffold(
      title: 'Approval pending',
      subtitle: 'Your teacher account request has been received',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF6E5),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFF3D89A)),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.hourglass_top_rounded,
                  size: 44,
                  color: Color(0xFF9A6700),
                ),
                const SizedBox(height: 14),
                Text(
                  'Waiting for administrator approval',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'You can sign in, but teacher tools will become available only after an administrator reviews and approves your account. Please check back later.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => _signOut(context, ref),
            icon: const Icon(Icons.logout_outlined),
            label: const Text('Sign out'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => ref.invalidate(authProvider),
            icon: const Icon(Icons.refresh),
            label: const Text('Check approval status'),
          ),
        ],
      ),
    );
  }
}
