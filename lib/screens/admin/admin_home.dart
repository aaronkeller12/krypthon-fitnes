import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/app_provider.dart';
import '../../models/stats_model.dart';
import '../../services/stats_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/notification_bell.dart';
import '../../widgets/stat_card.dart';
import 'routines/routines_screen.dart';
import 'nutrition/nutrition_screen.dart';
import 'progress/admin_progress_screen.dart';
import 'messages/admin_messages_screen.dart';
import 'stats/admin_stats_screen.dart';

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppProvider>().user;

    final tabs = [
      _DashboardTab(adminUid: user?.uid ?? '', userName: user?.name ?? 'Admin'),
      const RoutinesScreen(),
      const NutritionScreen(),
      const AdminProgressScreen(),
      const AdminMessagesScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('KRYPTHON FITNESS'),
        actions: [
          if (user != null) NotificationBell(uid: user.uid),
          GestureDetector(
            onTap: () => context.go('/admin/profile'),
            child: Padding(
              padding: const EdgeInsets.only(right: 14, left: 4),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: AppColors.surfaceLight,
                backgroundImage: user?.photoUrl != null
                    ? NetworkImage(user!.photoUrl!)
                    : null,
                child: user?.photoUrl == null
                    ? Text(
                        user?.name.isNotEmpty == true
                            ? user!.name[0].toUpperCase()
                            : 'A',
                        style: const TextStyle(
                          color: AppColors.neonGreen,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: tabs,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          BottomNavigationBarItem(
              icon: Icon(Icons.fitness_center_outlined), label: 'Rutinas'),
          BottomNavigationBarItem(
              icon: Icon(Icons.restaurant_outlined), label: 'Nutrición'),
          BottomNavigationBarItem(
              icon: Icon(Icons.trending_up), label: 'Progreso'),
          BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline), label: 'Mensajes'),
        ],
      ),
    );
  }
}

// ─── Dashboard Tab con stats en tiempo real ──────────────────────────────────

class _DashboardTab extends StatelessWidget {
  final String adminUid;
  final String userName;

  const _DashboardTab({required this.adminUid, required this.userName});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text('Bienvenido,',
              style: Theme.of(context).textTheme.bodyMedium),
          Text(
            userName.toUpperCase(),
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: AppColors.neonGreen,
                  letterSpacing: 2,
                ),
          ),
          const SizedBox(height: 24),

          // Live stats
          StreamBuilder<DashboardStats>(
            stream: StatsService().adminStats(adminUid),
            builder: (context, snap) {
              final s = snap.data ?? const DashboardStats();
              return Column(
                children: [
                  StatCard(
                    title: 'Alumnos Activos',
                    value: '${s.activeStudents}',
                    icon: Icons.people,
                    color: AppColors.neonGreen,
                    subtitle: '${s.totalStudents} totales',
                    isLarge: true,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Rutinas',
                          value: '${s.totalRoutines}',
                          icon: Icons.fitness_center,
                          color: Colors.blueAccent,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatCard(
                          title: 'Check-ins Hoy',
                          value: '${s.checkInsToday}',
                          icon: Icons.check_circle,
                          color: Colors.purpleAccent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Planes Nutri.',
                          value: '${s.totalNutritionPlans}',
                          icon: Icons.restaurant,
                          color: Colors.orangeAccent,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatCard(
                          title: 'Msgs sin leer',
                          value: '${s.unreadMessages}',
                          icon: Icons.chat_bubble,
                          color: s.unreadMessages > 0
                              ? AppColors.error
                              : AppColors.greyDark,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 24),
          Text(
            'ACCIONES RÁPIDAS',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.grey,
                  letterSpacing: 2,
                  fontSize: 12,
                ),
          ),
          const SizedBox(height: 12),
          _QuickAction(
            label: 'Crear Alumno',
            icon: Icons.person_add_outlined,
            onTap: () => context.go('/admin/students/create'),
          ),
          const SizedBox(height: 8),
          _QuickAction(
            label: 'Ver Alumnos',
            icon: Icons.people_outline,
            onTap: () => context.go('/admin/students'),
          ),
          const SizedBox(height: 8),
          _QuickAction(
            label: 'Estadísticas',
            icon: Icons.bar_chart_outlined,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminStatsScreen()),
            ),
          ),
          const SizedBox(height: 8),
          _QuickAction(
            label: 'Mi Perfil',
            icon: Icons.person_outline,
            onTap: () => context.go('/admin/profile'),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickAction(
      {required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.neonGreen, size: 22),
            const SizedBox(width: 12),
            Text(label, style: Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            const Icon(Icons.chevron_right, color: AppColors.greyDark),
          ],
        ),
      ),
    );
  }
}
