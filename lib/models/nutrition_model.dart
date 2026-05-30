class Meal {
  final String name;
  final String time;
  final List<String> foods;
  final int calories;
  final double protein;
  final double carbs;
  final double fats;

  Meal({
    required this.name,
    required this.time,
    required this.foods,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
  });

  factory Meal.fromMap(Map<String, dynamic> m) => Meal(
        name: m['name'] ?? '',
        time: m['time'] ?? '',
        foods: List<String>.from(m['foods'] ?? []),
        calories: m['calories'] ?? 0,
        protein: (m['protein'] ?? 0).toDouble(),
        carbs: (m['carbs'] ?? 0).toDouble(),
        fats: (m['fats'] ?? 0).toDouble(),
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'time': time,
        'foods': foods,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fats': fats,
      };

  int get totalCalories => calories;
}

class NutritionPlan {
  final String id;
  final String studentUid;
  final String title;
  final String? goal;
  final int targetCalories;
  final List<Meal> meals;
  final DateTime createdAt;
  final bool isActive;

  NutritionPlan({
    required this.id,
    required this.studentUid,
    required this.title,
    this.goal,
    required this.targetCalories,
    required this.meals,
    required this.createdAt,
    this.isActive = true,
  });

  int get totalCalories => meals.fold(0, (s, m) => s + m.calories);
  double get totalProtein => meals.fold(0.0, (s, m) => s + m.protein);
  double get totalCarbs => meals.fold(0.0, (s, m) => s + m.carbs);
  double get totalFats => meals.fold(0.0, (s, m) => s + m.fats);

  factory NutritionPlan.fromMap(Map<String, dynamic> m, String id) => NutritionPlan(
        id: id,
        studentUid: m['studentUid'] ?? '',
        title: m['title'] ?? '',
        goal: m['goal'],
        targetCalories: m['targetCalories'] ?? 2000,
        meals: (m['meals'] as List<dynamic>? ?? [])
            .map((e) => Meal.fromMap(e as Map<String, dynamic>))
            .toList(),
        createdAt: DateTime.tryParse(m['createdAt'] ?? '') ?? DateTime.now(),
        isActive: m['isActive'] ?? true,
      );

  Map<String, dynamic> toMap() => {
        'studentUid': studentUid,
        'title': title,
        'goal': goal,
        'targetCalories': targetCalories,
        'meals': meals.map((m) => m.toMap()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'isActive': isActive,
      };
}
