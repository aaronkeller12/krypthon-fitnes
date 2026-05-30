import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/routine_model.dart';
import '../../../models/user_model.dart';
import '../../../services/routine_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/neon_button.dart';

class CreateRoutineScreen extends StatefulWidget {
  final RoutineModel? routine;
  const CreateRoutineScreen({super.key, this.routine});

  @override
  State<CreateRoutineScreen> createState() => _CreateRoutineScreenState();
}

class _CreateRoutineScreenState extends State<CreateRoutineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String? _selectedStudentUid;
  List<UserModel> _students = [];
  List<_DayForm> _days = [];
  bool _loading = false;

  bool get _isEdit => widget.routine != null;

  @override
  void initState() {
    super.initState();
    _loadStudents();
    if (_isEdit) {
      final r = widget.routine!;
      _titleCtrl.text = r.title;
      _descCtrl.text = r.description ?? '';
      _selectedStudentUid = r.studentUid;
      _days = r.days.map((d) => _DayForm.fromDay(d)).toList();
    } else {
      _days = [_DayForm()];
    }
  }

  Future<void> _loadStudents() async {
    final snap = await FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'student')
        .get();
    setState(() {
      _students = snap.docs
          .map((d) => UserModel.fromMap(d.data(), d.id))
          .toList();
    });
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedStudentUid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un alumno')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final routine = RoutineModel(
        id: widget.routine?.id ?? '',
        studentUid: _selectedStudentUid!,
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim().isNotEmpty ? _descCtrl.text.trim() : null,
        days: _days.map((d) => d.toDay()).toList(),
        createdAt: widget.routine?.createdAt ?? DateTime.now(),
      );
      if (_isEdit) {
        await RoutineService().updateRoutine(routine);
      } else {
        await RoutineService().createRoutine(routine);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error: $e'),
              backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'EDITAR RUTINA' : 'NUEVA RUTINA'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Student selector
            DropdownButtonFormField<String>(
              value: _selectedStudentUid,
              dropdownColor: AppColors.surfaceLight,
              decoration: const InputDecoration(
                labelText: 'Alumno',
                prefixIcon: Icon(Icons.person_outline),
              ),
              items: _students
                  .map((s) => DropdownMenuItem(
                        value: s.uid,
                        child: Text(s.name),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedStudentUid = v),
              validator: (v) => v == null ? 'Requerido' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _titleCtrl,
              style: const TextStyle(color: AppColors.white),
              decoration: const InputDecoration(
                  labelText: 'Título de la rutina',
                  prefixIcon: Icon(Icons.fitness_center_outlined)),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Requerido' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descCtrl,
              style: const TextStyle(color: AppColors.white),
              maxLines: 2,
              decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                  prefixIcon: Icon(Icons.notes_outlined)),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('DÍAS DE ENTRENAMIENTO',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          letterSpacing: 1.5,
                          fontSize: 12,
                          color: AppColors.grey,
                        )),
                TextButton.icon(
                  onPressed: () =>
                      setState(() => _days.add(_DayForm())),
                  icon: const Icon(Icons.add,
                      color: AppColors.neonGreen, size: 18),
                  label: const Text('Día',
                      style: TextStyle(color: AppColors.neonGreen)),
                ),
              ],
            ),
            ...List.generate(_days.length, (i) {
              return _DayFormWidget(
                key: ValueKey(i),
                day: _days[i],
                index: i,
                onRemove: _days.length > 1
                    ? () => setState(() => _days.removeAt(i))
                    : null,
              );
            }),
            const SizedBox(height: 24),
            NeonButton(
              label: _isEdit ? 'GUARDAR CAMBIOS' : 'CREAR RUTINA',
              icon: Icons.check,
              isLoading: _loading,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Day Form ───────────────────────────────────────────────────────────────

class _DayForm {
  TextEditingController dayName = TextEditingController();
  TextEditingController muscleGroup = TextEditingController();
  List<_ExForm> exercises = [_ExForm()];

  _DayForm();

  static _DayForm fromDay(RoutineDay d) {
    final f = _DayForm();
    f.dayName.text = d.dayName;
    f.muscleGroup.text = d.muscleGroup;
    f.exercises = d.exercises.map((e) => _ExForm.fromExercise(e)).toList();
    return f;
  }

  RoutineDay toDay() => RoutineDay(
        dayName: dayName.text,
        muscleGroup: muscleGroup.text,
        exercises: exercises.map((e) => e.toExercise()).toList(),
      );
}

class _ExForm {
  TextEditingController name = TextEditingController();
  TextEditingController sets = TextEditingController(text: '3');
  TextEditingController reps = TextEditingController(text: '12');
  TextEditingController rest = TextEditingController(text: '60s');
  TextEditingController notes = TextEditingController();

  _ExForm();

  static _ExForm fromExercise(Exercise e) {
    final f = _ExForm();
    f.name.text = e.name;
    f.sets.text = e.sets.toString();
    f.reps.text = e.reps;
    f.rest.text = e.rest;
    f.notes.text = e.notes ?? '';
    return f;
  }

  Exercise toExercise() => Exercise(
        name: name.text,
        sets: int.tryParse(sets.text) ?? 3,
        reps: reps.text,
        rest: rest.text,
        notes: notes.text.isNotEmpty ? notes.text : null,
      );
}

class _DayFormWidget extends StatefulWidget {
  final _DayForm day;
  final int index;
  final VoidCallback? onRemove;

  const _DayFormWidget({
    super.key,
    required this.day,
    required this.index,
    this.onRemove,
  });

  @override
  State<_DayFormWidget> createState() => _DayFormWidgetState();
}

class _DayFormWidgetState extends State<_DayFormWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('DÍA ${widget.index + 1}',
                  style: const TextStyle(
                      color: AppColors.neonGreen,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5)),
              const Spacer(),
              if (widget.onRemove != null)
                IconButton(
                  icon: const Icon(Icons.close,
                      color: AppColors.error, size: 18),
                  onPressed: widget.onRemove,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: widget.day.dayName,
                  style: const TextStyle(color: AppColors.white, fontSize: 14),
                  decoration: const InputDecoration(
                    labelText: 'Nombre del día',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: widget.day.muscleGroup,
                  style: const TextStyle(color: AppColors.white, fontSize: 14),
                  decoration: const InputDecoration(
                    labelText: 'Músculo',
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...List.generate(widget.day.exercises.length, (i) {
            return _ExFormWidget(
              ex: widget.day.exercises[i],
              index: i,
              onRemove: widget.day.exercises.length > 1
                  ? () => setState(
                      () => widget.day.exercises.removeAt(i))
                  : null,
            );
          }),
          TextButton.icon(
            onPressed: () =>
                setState(() => widget.day.exercises.add(_ExForm())),
            icon: const Icon(Icons.add, color: AppColors.neonGreen, size: 16),
            label: const Text('Ejercicio',
                style: TextStyle(color: AppColors.neonGreen, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

class _ExFormWidget extends StatelessWidget {
  final _ExForm ex;
  final int index;
  final VoidCallback? onRemove;

  const _ExFormWidget({
    super.key,
    required this.ex,
    required this.index,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: ex.name,
                  style: const TextStyle(color: AppColors.white, fontSize: 13),
                  decoration: const InputDecoration(
                    labelText: 'Ejercicio',
                    isDense: true,
                  ),
                ),
              ),
              if (onRemove != null)
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline,
                      color: AppColors.greyDark, size: 18),
                  onPressed: onRemove,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: ex.sets,
                  style: const TextStyle(color: AppColors.white, fontSize: 13),
                  decoration: const InputDecoration(
                      labelText: 'Series', isDense: true),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: ex.reps,
                  style: const TextStyle(color: AppColors.white, fontSize: 13),
                  decoration: const InputDecoration(
                      labelText: 'Reps', isDense: true),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: ex.rest,
                  style: const TextStyle(color: AppColors.white, fontSize: 13),
                  decoration: const InputDecoration(
                      labelText: 'Descanso', isDense: true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: ex.notes,
            style: const TextStyle(color: AppColors.white, fontSize: 13),
            decoration: const InputDecoration(
                labelText: 'Notas (opcional)', isDense: true),
          ),
        ],
      ),
    );
  }
}
