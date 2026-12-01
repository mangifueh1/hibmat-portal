import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/supabase_config.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/widgets/network_error_dialog.dart';
import '../../../shared/widgets/portal_shell.dart';
import 'admin_screens.dart';

class AdminShell extends ConsumerWidget {
  final String initialPage;
  const AdminShell({super.key, this.initialPage = 'dashboard'});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PortalShell(
      title: 'Administrator',
      routePrefix: '/admin',
      selected: initialPage,
      destinations: const [
        (Icons.dashboard_outlined, 'dashboard', 'Dashboard'),
        (Icons.account_tree_outlined, 'academics', 'Faculties & Departments'),
        (Icons.school_outlined, 'students', 'Student Directory'),
        (Icons.people_outline, 'teachers', 'Teacher Directory'),
        (Icons.fact_check_outlined, 'results', 'Results Management'),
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
        'academics' => const AcademicManagementScreen(),
        'courses' => const CourseManagementScreen(),
        'students' => const StudentDirectoryScreen(),
        'teachers' => const TeacherDirectoryScreen(),
        'results' => const ResultsManagementScreen(),
        _ => const AdminDashboardScreen(),
      },
    );
  }
}
