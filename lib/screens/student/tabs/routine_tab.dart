import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/app_provider.dart';
import '../../../models/routine_model.dart';
import '../../../services/routine_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/exercise_card.dart';

class RoutineTab extends StatelessWidget {
  const RoutineTab({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AppProvider>().user!.uid;
    return StreamBuilder<List<RoutineModel>>(
      stream: RoutineService().studentRoutines(uid),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: AppColors.neonGreen));
        }
        final routines = snap.data ?? [];
        if (routines.isEmpty) {
          return _empty(context);
        }
        // Show most recent active routine
        final routine = routines.first;
        return _RoutineView(routine: routine);
      },
    );
  }

  Widget _empty(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.fitness_center_outlined,
                size: 64, color: AppColors.greyDark),
            const SizedBox(height: 16),
            Text('Sin rutina asignada',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('Tu entrenador te asignará una pronto',
                style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      );
}

class _RoutineView extends StatefulWidget {
  final RoutineModel routine;
  const _RoutineView({required this.routine});

  @override
  State<_RoutineView> createState() => _RoutineViewState();
}

class _RoutineViewState extends State<_RoutineView>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl =
        TabController(length: widget.routine.days.length, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final routine = widget.routine;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(routine.title,
                  style: Theme.of(context).textTheme.headlineMedium),
              if (routine.description != null)
                Text(routine.description!,
                    style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          indicatorColor: AppColors.neonGreen,
          labelColor: AppColors.neonGreen,
          unselectedLabelColor: AppColors.grey,
          tabs: routine.days
              .map((d) => Tab(text: d.dayName.isNotEmpty ? d.dayName : 'Día'))
              .toList(),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabCtrl,
            children: routine.days
                .map((day) => _DayView(day: day))
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _DayView extends StatelessWidget {
  final RoutineDay day;
  const _DayView({required this.day});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Icon(Icons.bolt, color: AppColors.neonGreen, size: 20),
            const SizedBox(width: 6),
            Text(
              day.muscleGroup.toUpperCase(),
              style: const TextStyle(
                color: AppColors.neonGreen,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...day.exercises.map((e) => ExerciseCard(
              exercise: e,
              showCheckbox: true,
            )),
      ],
    );
  }
}
