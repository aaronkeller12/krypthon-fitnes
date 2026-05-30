import 'package:flutter/material.dart';
import '../models/routine_model.dart';
import '../theme/app_theme.dart';

class ExerciseCard extends StatefulWidget {
  final Exercise exercise;
  final bool showCheckbox;

  const ExerciseCard({
    super.key,
    required this.exercise,
    this.showCheckbox = false,
  });

  @override
  State<ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends State<ExerciseCard> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _done
            ? AppColors.neonGreen.withOpacity(0.08)
            : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _done ? AppColors.neonGreen.withOpacity(0.5) : AppColors.cardBorder,
        ),
      ),
      child: Row(
        children: [
          if (widget.showCheckbox)
            GestureDetector(
              onTap: () => setState(() => _done = !_done),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: _done ? AppColors.neonGreen : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: _done ? AppColors.neonGreen : AppColors.greyDark,
                    width: 2,
                  ),
                ),
                child: _done
                    ? const Icon(Icons.check, size: 16, color: AppColors.background)
                    : null,
              ),
            ),
          if (widget.showCheckbox) const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.exercise.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        decoration: _done ? TextDecoration.lineThrough : null,
                        color: _done ? AppColors.grey : AppColors.white,
                      ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _StatChip(label: '${widget.exercise.sets} series'),
                    const SizedBox(width: 6),
                    _StatChip(label: widget.exercise.reps),
                    const SizedBox(width: 6),
                    _StatChip(label: '${widget.exercise.rest} descanso'),
                  ],
                ),
                if (widget.exercise.notes != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    widget.exercise.notes!,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  const _StatChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.neonGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.neonGreen,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
