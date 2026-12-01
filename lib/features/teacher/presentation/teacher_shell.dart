import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/supabase_config.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/widgets/network_error_dialog.dart';
import '../../../shared/widgets/portal_shell.dart';
import 'teacher_screens.dart';
import 'upload_results_screen.dart';

class TeacherShell extends ConsumerWidget {
  final String initialPage;
  const TeacherShell({super.key, this.initialPage = 'dashboard'});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PortalShell(
      title: 'Teacher Portal',
      routePrefix: '/teacher',
      selected: initialPage,
      destinations: const [
        (Icons.dashboard_outlined, 'dashboard', 'Dashboard'),
        (Icons.upload_file_outlined, 'upload', 'Upload Results'),
        (Icons.history_outlined, 'history', 'Upload History'),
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
        'upload' => const UploadResultsScreen(),
        'history' => const UploadHistoryScreen(),
        _ => const TeacherDashboardScreen(),
      },
    );
  }
}
