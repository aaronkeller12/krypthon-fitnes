import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/app_provider.dart';
import '../../../models/stats_model.dart';
import '../../../models/user_model.dart';
import '../../../services/stats_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/stat_card.dart';
import '../../../widgets/weight_chart.dart';

class AdminStatsScreen extends StatefulWidget {
  const AdminStatsScreen({super.key});

  @override
  State<AdminStatsScreen> createState() => _AdminStatsScreenState();
}

class _AdminStatsScreenState extends State<AdminStatsScreen> {
  final _svc = StatsService();
  List<UserModel> _students = [];
  UserModel? _selectedStudent;

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    final snap = await FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'student')
        .get();
    setState(() {
      _students =
          snap.docs.map((d) => UserModel.fromMap(d.data(), d.id)).toList();
      if (_students.isNotEmpty) _selectedStudent = _students.first;
    });
  }

  @override
  Widget build(BuildContext context) {
    final adminUid = context.read<AppProvider>().user!.uid;
    return Scaffold(
      appBar: AppBar(title: const Text('ESTADÍSTICAS')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Live admin stats
          StreamBuilder<DashboardStats>(
            stream: _svc.adminStats(adminUid),
            builder: (context, snap) {
              final stats = snap.data ?? const DashboardStats();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('RESUMEN GENERAL',
                      style:
                          Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: AppColors.grey,
                                letterSpacing: 2,
                                fontSize: 11,
                              )),
                  const SizedBox(height: 12),
                  StatCard(
                    title: 'Alumnos Totales',
                    value: '${stats.totalStudents}',
                    icon: Icons.people,
                    color: AppColors.neonGreen,
                    subtitle: '${stats.activeStudents} activos',
                    isLarge: true,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Rutinas',
                          value: '${stats.totalRoutines}',
                          icon: Icons.fitness_center,
                          color: Colors.blueAccent,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatCard(
                          title: 'Planes Nutri.',
                          value: '${stats.totalNutritionPlans}',
                          icon: Icons.restaurant,
                          color: Colors.orangeAccent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Check-ins Hoy',
                          value: '${stats.checkInsToday}',
                          icon: Icons.check_circle,
                          color: Colors.purpleAccent,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatCard(
                          title: 'Msgs sin leer',
                          value: '${stats.unreadMessages}',
                          icon: Icons.chat_bubble,
                          color: stats.unreadMessages > 0
                              ? AppColors.error
                              : AppColors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 28),

          // ── Progress chart per student
          Text('PROGRESO POR ALUMNO',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.grey,
                    letterSpacing: 2,
                    fontSize: 11,
                  )),
          const SizedBox(height: 12),

          if (_students.isNotEmpty)
            DropdownButtonFormField<UserModel>(
              value: _selectedStudent,
              dropdownColor: AppColors.surfaceLight,
              decoration: const InputDecoration(
                labelText: 'Seleccionar alumno',
                prefixIcon: Icon(Icons.person_outline),
                isDense: true,
              ),
              items: _students
                  .map((s) => DropdownMenuItem(
                        value: s,
                        child: Text(s.name),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedStudent = v),
            ),

          const SizedBox(height: 14),

          if (_selectedStudent != null)
            StreamBuilder<List<WeightPoint>>(
              stream: _svc.weightHistory(_selectedStudent!.uid),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(
                          color: AppColors.neonGreen),
                    ),
                  );
                }
                return WeightChart(points: snap.data ?? []);
              },
            ),

          const SizedBox(height: 20),

          // ── Body fat chart
          if (_selectedStudent != null)
            StreamBuilder<List<WeightPoint>>(
              stream: _svc.weightHistory(_selectedStudent!.uid),
              builder: (context, snap) {
                return _BodyFatSection(studentUid: _selectedStudent!.uid);
              },
            ),
        ],
      ),
    );
  }
}

class _BodyFatSection extends StatelessWidget {
  final String studentUid;
  const _BodyFatSection({required this.studentUid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('progress')
          .where('studentUid', isEqualTo: studentUid)
          .orderBy('date')
          .snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const SizedBox.shrink();
        final docs = snap.data!.docs;
        final bodyFatPoints = docs
            .map((d) {
              final m = d.data() as Map<String, dynamic>;
              final bf = m['bodyFat'];
              final date = DateTime.tryParse(m['date'] ?? '');
              if (bf == null || date == null) return null;
              return WeightPoint(
                  date: date, weight: (bf as num).toDouble());
            })
            .whereType<WeightPoint>()
            .toList();

        if (bodyFatPoints.isEmpty) return const SizedBox.shrink();

        return Column(
          children: [
            const SizedBox(height: 12),
            WeightChart(
              points: bodyFatPoints,
              title: 'EVOLUCIÓN % GRASA CORPORAL',
            ),
          ],
        );
      },
    );
  }
}
