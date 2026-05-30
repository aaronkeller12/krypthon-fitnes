import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'app_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/admin/admin_home.dart';
import '../screens/student/student_home.dart';
import '../screens/admin/students_screen.dart';
import '../screens/admin/create_student_screen.dart';
import '../screens/shared/profile_screen.dart';

class AppRouter {
  static GoRouter router(AppProvider provider) {
    return GoRouter(
      refreshListenable: provider,
      initialLocation: '/login',
      redirect: (context, state) {
        final status = provider.status;
        final onLogin = state.matchedLocation == '/login';

        if (status == AuthStatus.loading) return null;

        if (status == AuthStatus.unauthenticated) {
          return onLogin ? null : '/login';
        }

        if (onLogin) {
          return provider.isAdmin ? '/admin' : '/student';
        }
        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (_, __) => const LoginScreen(),
        ),
        GoRoute(
          path: '/admin',
          builder: (_, __) => const AdminHome(),
          routes: [
            GoRoute(
              path: 'students',
              builder: (_, __) => const StudentsScreen(),
            ),
            GoRoute(
              path: 'students/create',
              builder: (_, __) => const CreateStudentScreen(),
            ),
            GoRoute(
              path: 'profile',
              builder: (_, __) => const ProfileScreen(),
            ),
          ],
        ),
        GoRoute(
          path: '/student',
          builder: (_, __) => const StudentHome(),
          routes: [
            GoRoute(
              path: 'profile',
              builder: (_, __) => const ProfileScreen(),
            ),
          ],
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        backgroundColor: const Color(0xFF0A0A0A),
        body: Center(
          child: Text(
            'Página no encontrada',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
      ),
    );
  }
}
