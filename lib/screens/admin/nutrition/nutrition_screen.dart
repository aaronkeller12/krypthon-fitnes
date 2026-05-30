import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/nutrition_model.dart';
import '../../../models/user_model.dart';
import '../../../services/nutrition_service.dart';
import '../../../theme/app_theme.dart';
import 'create_nutrition_screen.dart';

class NutritionScreen extends StatelessWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NUTRICIÓN')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateNutritionScreen()),
        ),
        backgroundColor: AppColors.neonGreen,
        foregroundColor: AppColors.background,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Plan',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: StreamBuilder<List<NutritionPlan>>(
        stream: NutritionService().allPlans(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.neonGreen));
          }
          final plans = snap.data ?? [];
          if (plans.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.restaurant_outlined,
                      size: 64, color: AppColors.greyDark),
                  const SizedBox(height: 16),
                  Text('Sin planes nutricionales',
                      style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: plans.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _PlanTile(plan: plans[i]),
          );
        },
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  final NutritionPlan plan;
  const _PlanTile({required this.plan});

  Future<String> _studentName() async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(plan.studentUid)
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
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.orangeAccent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.restaurant_outlined,
              color: Colors.orangeAccent, size: 22),
        ),
        title: Text(plan.title,
            style: Theme.of(context).textTheme.titleMedium),
        subtitle: FutureBuilder<String>(
          future: _studentName(),
          builder: (_, snap) => Text(
            '${snap.data ?? '...'} · ${plan.totalCalories} kcal',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: AppColors.grey),
          color: AppColors.surfaceLight,
          onSelected: (val) {
            if (val == 'edit') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CreateNutritionScreen(plan: plan),
                ),
              );
            } else if (val == 'delete') {
              NutritionService().deletePlan(plan.id);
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
      ),
    );
  }
}
