import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/supabase_config.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/widgets/network_error_dialog.dart';
import '../../../shared/widgets/portal_shell.dart';
import 'student_screens.dart';

class StudentShell extends ConsumerWidget {
  final String initialPage;
  const StudentShell({super.key, this.initialPage = 'dashboard'});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(authProvider).valueOrNull?.profile;
    return PortalShell(
      title: 'Student Portal',
      routePrefix: '/student',
      selected: initialPage,
      destinations: const [
        (Icons.dashboard_outlined, 'dashboard', 'Dashboard'),
        (Icons.person_outline, 'profile', 'My Profile'),
      ],
      onLogout: () async {
        try {
          await SupabaseConfig.client.auth.signOut();
          ref.invalidate(authProvider);
        } catch (error) {
          if (context.mounted &&
              !showNetworkErrorDialogIfNeeded(context, error)) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(error.toString())));
          }
        }
      },
      child: switch (initialPage) {
        'profile' => StudentProfileScreen(profile: profile),
        _ => StudentDashboardScreen(profile: profile),
      },
    );
  }
}
