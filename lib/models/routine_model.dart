class Exercise {
  final String name;
  final int sets;
  final String reps;
  final String rest;
  final String? notes;
  final String? videoUrl;

  Exercise({
    required this.name,
    required this.sets,
    required this.reps,
    required this.rest,
    this.notes,
    this.videoUrl,
  });

  factory Exercise.fromMap(Map<String, dynamic> m) => Exercise(
        name: m['name'] ?? '',
        sets: m['sets'] ?? 0,
        reps: m['reps'] ?? '',
        rest: m['rest'] ?? '',
        notes: m['notes'],
        videoUrl: m['videoUrl'],
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'sets': sets,
        'reps': reps,
        'rest': rest,
        'notes': notes,
        'videoUrl': videoUrl,
      };
}

class RoutineDay {
  final String dayName;
  final String muscleGroup;
  final List<Exercise> exercises;

  RoutineDay({
    required this.dayName,
    required this.muscleGroup,
    required this.exercises,
  });

  factory RoutineDay.fromMap(Map<String, dynamic> m) => RoutineDay(
        dayName: m['dayName'] ?? '',
        muscleGroup: m['muscleGroup'] ?? '',
        exercises: (m['exercises'] as List<dynamic>? ?? [])
            .map((e) => Exercise.fromMap(e as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toMap() => {
        'dayName': dayName,
        'muscleGroup': muscleGroup,
        'exercises': exercises.map((e) => e.toMap()).toList(),
      };
}

class RoutineModel {
  final String id;
  final String studentUid;
  final String title;
  final String? description;
  final List<RoutineDay> days;
  final DateTime createdAt;
  final bool isActive;

  RoutineModel({
    required this.id,
    required this.studentUid,
    required this.title,
    this.description,
    required this.days,
    required this.createdAt,
    this.isActive = true,
  });

  factory RoutineModel.fromMap(Map<String, dynamic> m, String id) => RoutineModel(
        id: id,
        studentUid: m['studentUid'] ?? '',
        title: m['title'] ?? '',
        description: m['description'],
        days: (m['days'] as List<dynamic>? ?? [])
            .map((d) => RoutineDay.fromMap(d as Map<String, dynamic>))
            .toList(),
        createdAt: DateTime.tryParse(m['createdAt'] ?? '') ?? DateTime.now(),
        isActive: m['isActive'] ?? true,
      );

  Map<String, dynamic> toMap() => {
        'studentUid': studentUid,
        'title': title,
        'description': description,
        'days': days.map((d) => d.toMap()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'isActive': isActive,
      };
}
