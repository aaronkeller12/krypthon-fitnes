import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/nutrition_model.dart';
import '../../../models/user_model.dart';
import '../../../services/nutrition_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/neon_button.dart';

class CreateNutritionScreen extends StatefulWidget {
  final NutritionPlan? plan;
  const CreateNutritionScreen({super.key, this.plan});

  @override
  State<CreateNutritionScreen> createState() => _CreateNutritionScreenState();
}

class _CreateNutritionScreenState extends State<CreateNutritionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _goalCtrl = TextEditingController();
  final _caloriesCtrl = TextEditingController(text: '2000');
  String? _selectedStudentUid;
  List<UserModel> _students = [];
  List<_MealForm> _meals = [];
  bool _loading = false;

  bool get _isEdit => widget.plan != null;

  @override
  void initState() {
    super.initState();
    _loadStudents();
    if (_isEdit) {
      final p = widget.plan!;
      _titleCtrl.text = p.title;
      _goalCtrl.text = p.goal ?? '';
      _caloriesCtrl.text = p.targetCalories.toString();
      _selectedStudentUid = p.studentUid;
      _meals = p.meals.map((m) => _MealForm.fromMeal(m)).toList();
    } else {
      _meals = [_MealForm()];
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
    _goalCtrl.dispose();
    _caloriesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedStudentUid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un alumno')));
      return;
    }
    setState(() => _loading = true);
    try {
      final plan = NutritionPlan(
        id: widget.plan?.id ?? '',
        studentUid: _selectedStudentUid!,
        title: _titleCtrl.text.trim(),
        goal: _goalCtrl.text.trim().isNotEmpty ? _goalCtrl.text.trim() : null,
        targetCalories: int.tryParse(_caloriesCtrl.text) ?? 2000,
        meals: _meals.map((m) => m.toMeal()).toList(),
        createdAt: widget.plan?.createdAt ?? DateTime.now(),
      );
      if (_isEdit) {
        await NutritionService().updatePlan(plan);
      } else {
        await NutritionService().createPlan(plan);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'),
              backgroundColor: AppColors.error));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(_isEdit ? 'EDITAR PLAN' : 'NUEVO PLAN NUTRICIONAL')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              value: _selectedStudentUid,
              dropdownColor: AppColors.surfaceLight,
              decoration: const InputDecoration(
                labelText: 'Alumno',
                prefixIcon: Icon(Icons.person_outline),
              ),
              items: _students
                  .map((s) =>
                      DropdownMenuItem(value: s.uid, child: Text(s.name)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedStudentUid = v),
              validator: (v) => v == null ? 'Requerido' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _titleCtrl,
              style: const TextStyle(color: AppColors.white),
              decoration: const InputDecoration(labelText: 'Título del plan'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Requerido' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _goalCtrl,
              style: const TextStyle(color: AppColors.white),
              decoration:
                  const InputDecoration(labelText: 'Objetivo (ej: Definición)'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _caloriesCtrl,
              style: const TextStyle(color: AppColors.white),
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Calorías objetivo (kcal)'),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Requerido' : null,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('COMIDAS',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          letterSpacing: 1.5,
                          fontSize: 12,
                          color: AppColors.grey,
                        )),
                TextButton.icon(
                  onPressed: () =>
                      setState(() => _meals.add(_MealForm())),
                  icon: const Icon(Icons.add,
                      color: AppColors.neonGreen, size: 18),
                  label: const Text('Comida',
                      style: TextStyle(color: AppColors.neonGreen)),
                ),
              ],
            ),
            ...List.generate(_meals.length, (i) => _MealFormWidget(
                  meal: _meals[i],
                  index: i,
                  onRemove: _meals.length > 1
                      ? () => setState(() => _meals.removeAt(i))
                      : null,
                )),
            const SizedBox(height: 24),
            NeonButton(
              label: _isEdit ? 'GUARDAR CAMBIOS' : 'CREAR PLAN',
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

class _MealForm {
  TextEditingController name = TextEditingController();
  TextEditingController time = TextEditingController();
  TextEditingController foods = TextEditingController();
  TextEditingController calories = TextEditingController(text: '0');
  TextEditingController protein = TextEditingController(text: '0');
  TextEditingController carbs = TextEditingController(text: '0');
  TextEditingController fats = TextEditingController(text: '0');

  static _MealForm fromMeal(Meal m) {
    final f = _MealForm();
    f.name.text = m.name;
    f.time.text = m.time;
    f.foods.text = m.foods.join(', ');
    f.calories.text = m.calories.toString();
    f.protein.text = m.protein.toString();
    f.carbs.text = m.carbs.toString();
    f.fats.text = m.fats.toString();
    return f;
  }

  Meal toMeal() => Meal(
        name: name.text,
        time: time.text,
        foods: foods.text.split(',').map((s) => s.trim()).toList(),
        calories: int.tryParse(calories.text) ?? 0,
        protein: double.tryParse(protein.text) ?? 0,
        carbs: double.tryParse(carbs.text) ?? 0,
        fats: double.tryParse(fats.text) ?? 0,
      );
}

class _MealFormWidget extends StatelessWidget {
  final _MealForm meal;
  final int index;
  final VoidCallback? onRemove;

  const _MealFormWidget({
    super.key,
    required this.meal,
    required this.index,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text('COMIDA ${index + 1}',
                  style: const TextStyle(
                      color: Colors.orangeAccent,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      fontSize: 12)),
              const Spacer(),
              if (onRemove != null)
                IconButton(
                  icon: const Icon(Icons.close,
                      color: AppColors.error, size: 18),
                  onPressed: onRemove,
                ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: meal.name,
                  style: const TextStyle(color: AppColors.white, fontSize: 13),
                  decoration: const InputDecoration(
                      labelText: 'Nombre', isDense: true),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: meal.time,
                  style: const TextStyle(color: AppColors.white, fontSize: 13),
                  decoration: const InputDecoration(
                      labelText: 'Hora', isDense: true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: meal.foods,
            style: const TextStyle(color: AppColors.white, fontSize: 13),
            decoration: const InputDecoration(
              labelText: 'Alimentos (separados por coma)',
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: meal.calories,
                  style: const TextStyle(color: AppColors.white, fontSize: 13),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'kcal', isDense: true),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: TextFormField(
                  controller: meal.protein,
                  style: const TextStyle(color: AppColors.white, fontSize: 13),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Prot(g)', isDense: true),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: TextFormField(
                  controller: meal.carbs,
                  style: const TextStyle(color: AppColors.white, fontSize: 13),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Carb(g)', isDense: true),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: TextFormField(
                  controller: meal.fats,
                  style: const TextStyle(color: AppColors.white, fontSize: 13),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Gras(g)', isDense: true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
