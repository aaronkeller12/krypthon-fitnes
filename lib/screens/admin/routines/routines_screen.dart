import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/routine_model.dart';
import '../../../models/user_model.dart';
import '../../../services/routine_service.dart';
import '../../../theme/app_theme.dart';
import 'create_routine_screen.dart';

class RoutinesScreen extends StatelessWidget {
  const RoutinesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('RUTINAS')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateRoutineScreen()),
        ),
        backgroundColor: AppColors.neonGreen,
        foregroundColor: AppColors.background,
        icon: const Icon(Icons.add),
        label: const Text('Nueva', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: StreamBuilder<List<RoutineModel>>(
        stream: RoutineService().allRoutines(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.neonGreen));
          }
          final routines = snap.data ?? [];
          if (routines.isEmpty) {
            return _empty(context);
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: routines.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _RoutineTile(routine: routines[i]),
          );
        },
      ),
    );
  }

  Widget _empty(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.fitness_center_outlined,
                size: 64, color: AppColors.greyDark),
            const SizedBox(height: 16),
            Text('Sin rutinas aún',
                style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      );
}

class _RoutineTile extends StatelessWidget {
  final RoutineModel routine;
  const _RoutineTile({required this.routine});

  Future<String> _studentName() async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(routine.studentUid)
        .get();
    if (!doc.exists) return 'Alumno desconocido';
    return UserModel.fromMap(doc.data()!, doc.id).name;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.neonGreen.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.fitness_center,
              color: AppColors.neonGreen, size: 22),
        ),
        title: Text(routine.title,
            style: Theme.of(context).textTheme.titleMedium),
        subtitle: FutureBuilder<String>(
          future: _studentName(),
          builder: (_, snap) => Text(
            snap.data ?? '...',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${routine.days.length} días',
              style: const TextStyle(color: AppColors.grey, fontSize: 12),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: AppColors.grey),
              color: AppColors.surfaceLight,
              onSelected: (val) {
                if (val == 'edit') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          CreateRoutineScreen(routine: routine),
                    ),
                  );
                } else if (val == 'delete') {
                  RoutineService().deleteRoutine(routine.id);
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text('Editar')),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Eliminar',
                      style: TextStyle(color: AppColors.error)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
