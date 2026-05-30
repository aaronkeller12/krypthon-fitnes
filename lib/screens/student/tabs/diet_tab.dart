import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/app_provider.dart';
import '../../../models/nutrition_model.dart';
import '../../../services/nutrition_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/macro_bar.dart';

class DietTab extends StatelessWidget {
  const DietTab({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AppProvider>().user!.uid;
    return StreamBuilder<List<NutritionPlan>>(
      stream: NutritionService().studentPlans(uid),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: AppColors.neonGreen));
        }
        final plans = snap.data ?? [];
        if (plans.isEmpty) {
          return _empty(context);
        }
        return _PlanView(plan: plans.first);
      },
    );
  }

  Widget _empty(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.restaurant_outlined,
                size: 64, color: AppColors.greyDark),
            const SizedBox(height: 16),
            Text('Sin plan nutricional',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('Tu entrenador te asignará un plan pronto',
                style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      );
}

class _PlanView extends StatelessWidget {
  final NutritionPlan plan;
  const _PlanView({required this.plan});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(plan.title,
            style: Theme.of(context).textTheme.headlineMedium),
        if (plan.goal != null) ...[
          const SizedBox(height: 4),
          Text('Objetivo: ${plan.goal}',
              style: Theme.of(context).textTheme.bodyMedium),
        ],
        const SizedBox(height: 20),
        // Macros summary
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('RESUMEN DIARIO',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            letterSpacing: 1.5,
                            fontSize: 12,
                            color: AppColors.grey,
                          )),
                  Text(
                    '${plan.totalCalories} / ${plan.targetCalories} kcal',
                    style: const TextStyle(
                      color: AppColors.neonGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              MacroBar(
                label: 'Proteína',
                value: plan.totalProtein,
                total: plan.totalProtein + plan.totalCarbs + plan.totalFats,
                color: Colors.purpleAccent,
              ),
              const SizedBox(height: 10),
              MacroBar(
                label: 'Carbohidratos',
                value: plan.totalCarbs,
                total: plan.totalProtein + plan.totalCarbs + plan.totalFats,
                color: Colors.orangeAccent,
              ),
              const SizedBox(height: 10),
              MacroBar(
                label: 'Grasas',
                value: plan.totalFats,
                total: plan.totalProtein + plan.totalCarbs + plan.totalFats,
                color: AppColors.neonGreen,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text('COMIDAS',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  letterSpacing: 2,
                  fontSize: 12,
                  color: AppColors.grey,
                )),
        const SizedBox(height: 12),
        ...plan.meals.map((m) => _MealCard(meal: m)),
      ],
    );
  }
}

class _MealCard extends StatefulWidget {
  final Meal meal;
  const _MealCard({required this.meal});

  @override
  State<_MealCard> createState() => _MealCardState();
}

class _MealCardState extends State<_MealCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orangeAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.meal.time,
                    style: const TextStyle(
                        color: Colors.orangeAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(widget.meal.name,
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                Text('${widget.meal.calories} kcal',
                    style: const TextStyle(
                        color: AppColors.neonGreen,
                        fontWeight: FontWeight.w700,
                        fontSize: 13)),
                const SizedBox(width: 4),
                Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.grey,
                    size: 20),
              ],
            ),
            if (_expanded) ...[
              const SizedBox(height: 10),
              const Divider(color: AppColors.cardBorder),
              const SizedBox(height: 8),
              ...widget.meal.foods.map((f) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.circle,
                            size: 6, color: AppColors.neonGreen),
                        const SizedBox(width: 8),
                        Text(f,
                            style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  )),
              const SizedBox(height: 8),
              Row(
                children: [
                  _MacroChip(
                      label: 'P',
                      value: '${widget.meal.protein.toStringAsFixed(0)}g',
                      color: Colors.purpleAccent),
                  const SizedBox(width: 6),
                  _MacroChip(
                      label: 'C',
                      value: '${widget.meal.carbs.toStringAsFixed(0)}g',
                      color: Colors.orangeAccent),
                  const SizedBox(width: 6),
                  _MacroChip(
                      label: 'G',
                      value: '${widget.meal.fats.toStringAsFixed(0)}g',
                      color: AppColors.neonGreen),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MacroChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MacroChip(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
