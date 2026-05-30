import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/notification_bell.dart';
import 'tabs/routine_tab.dart';
import 'tabs/progress_tab.dart';
import 'tabs/diet_tab.dart';
import 'tabs/chat_tab.dart';

class StudentHome extends StatefulWidget {
  const StudentHome({super.key});

  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppProvider>().user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('KRYPTHON FITNESS'),
        actions: [
          if (user != null) NotificationBell(uid: user.uid),
          GestureDetector(
            onTap: () => context.go('/student/profile'),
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
                            : 'U',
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
        children: const [
          _WelcomeWrapper(),
          RoutineTab(),
          ProgressTab(),
          DietTab(),
          ChatTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined), label: 'Inicio'),
          BottomNavigationBarItem(
              icon: Icon(Icons.fitness_center_outlined), label: 'Rutina'),
          BottomNavigationBarItem(
              icon: Icon(Icons.trending_up), label: 'Progreso'),
          BottomNavigationBarItem(
              icon: Icon(Icons.restaurant_outlined), label: 'Dieta'),
          BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline), label: 'Chat'),
        ],
      ),
    );
  }
}

// ─── Welcome tab ─────────────────────────────────────────────────────────────

class _WelcomeWrapper extends StatelessWidget {
  const _WelcomeWrapper();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppProvider>().user;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text('Hola,', style: Theme.of(context).textTheme.bodyMedium),
          Text(
            (user?.name ?? 'Atleta').toUpperCase(),
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: AppColors.neonGreen,
                  letterSpacing: 2,
                ),
          ),
          const SizedBox(height: 4),
          Text('¿Listo para entrenar hoy?',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          _InfoCard(
            title: 'MI RUTINA HOY',
            subtitle: 'Ve a la pestaña Rutina',
            icon: Icons.fitness_center_outlined,
            color: AppColors.neonGreen,
          ),
          const SizedBox(height: 12),
          _InfoCard(
            title: 'MI DIETA',
            subtitle: 'Ve a la pestaña Dieta',
            icon: Icons.restaurant_outlined,
            color: Colors.orangeAccent,
          ),
          const SizedBox(height: 12),
          _InfoCard(
            title: 'MI PROGRESO',
            subtitle: 'Registra tu check-in de hoy',
            icon: Icons.trending_up,
            color: Colors.purpleAccent,
          ),
          const SizedBox(height: 12),
          _InfoCard(
            title: 'MI PERFIL',
            subtitle: 'Editar foto y datos',
            icon: Icons.person_outline,
            color: Colors.blueAccent,
            onTap: () => context.go('/student/profile'),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _InfoCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.08), blurRadius: 16),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontSize: 11,
                            letterSpacing: 1.5,
                            color: AppColors.grey,
                          )),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.greyDark),
          ],
        ),
      ),
    );
  }
}
