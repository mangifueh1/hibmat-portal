import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/register_screen.dart';
import '../../features/authentication/presentation/forgot_password_screen.dart';
import '../../features/student/presentation/student_shell.dart';
import '../../features/student/presentation/student_account_setup_screen.dart';
import '../../features/teacher/presentation/teacher_shell.dart';
import '../../features/teacher/presentation/teacher_pending_approval_screen.dart';
import '../../features/administrator/presentation/admin_shell.dart';
import '../../shared/providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authProvider);
  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      if (auth.isLoading) return null;
      final loggedIn = auth.valueOrNull?.session != null;
      final loggingIn =
          state.matchedLocation == '/login' ||
          state.matchedLocation == '/register' ||
          state.matchedLocation == '/teacher/register' ||
          state.matchedLocation == '/forgot-password';
      if (!loggedIn) return loggingIn ? null : '/login';
      if (loggingIn) {
        return _roleHome(auth.valueOrNull?.profile?['role'] as String?);
      }
      final profile = auth.valueOrNull?.profile;
      final role = profile?['role'] as String?;
      final location = state.matchedLocation;
      if (role == 'teacher' && profile?['teacher_approved'] != true) {
        if (location != '/teacher/pending-approval') {
          return '/teacher/pending-approval';
        }
      } else if (role == 'teacher' && location == '/teacher/pending-approval') {
        return '/teacher';
      }
      if (role == 'student') {
        final matricule = profile?['matricule'] as String?;
        final profileIncomplete =
            profile?['faculty_id'] == null ||
            profile?['department_id'] == null ||
            matricule == null ||
            matricule.trim().isEmpty;
        if (profileIncomplete && location != '/student/account-setup') {
          return '/student/account-setup';
        }
        if (!profileIncomplete && location == '/student/account-setup') {
          return '/student';
        }
      }
      if (role == 'student' && !location.startsWith('/student')) {
        return '/student';
      }
      if (role == 'teacher' && !location.startsWith('/teacher')) {
        return '/teacher';
      }
      if (role == 'administrator' && !location.startsWith('/admin')) {
        return '/admin';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(
        path: '/teacher/register',
        builder: (_, _) => const RegisterScreen(isTeacher: true),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      GoRoute(path: '/student', builder: (_, _) => const StudentShell()),
      GoRoute(
        path: '/student/account-setup',
        builder: (_, _) => const StudentAccountSetupScreen(),
      ),
      GoRoute(
        path: '/student/:page',
        builder: (_, state) => StudentShell(
          initialPage: state.pathParameters['page'] ?? 'dashboard',
        ),
      ),
      GoRoute(path: '/teacher', builder: (_, _) => const TeacherShell()),
      GoRoute(
        path: '/teacher/pending-approval',
        builder: (_, _) => const TeacherPendingApprovalScreen(),
      ),
      GoRoute(
        path: '/teacher/:page',
        builder: (_, state) => TeacherShell(
          initialPage: state.pathParameters['page'] ?? 'dashboard',
        ),
      ),
      GoRoute(path: '/admin', builder: (_, _) => const AdminShell()),
      GoRoute(
        path: '/admin/:page',
        builder: (_, state) => AdminShell(
          initialPage: state.pathParameters['page'] ?? 'dashboard',
        ),
      ),
    ],
  );
});

String _roleHome(String? role) {
  switch (role) {
    case 'teacher':
      return '/teacher';
    case 'administrator':
      return '/admin';
    default:
      return '/student';
  }
}
