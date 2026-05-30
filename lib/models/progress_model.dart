class ProgressRecord {
  final String id;
  final String studentUid;
  final DateTime date;
  final double? weight;
  final double? bodyFat;
  final double? muscle;
  final String? photoUrl;
  final String? notes;
  final Map<String, double> measurements;

  ProgressRecord({
    required this.id,
    required this.studentUid,
    required this.date,
    this.weight,
    this.bodyFat,
    this.muscle,
    this.photoUrl,
    this.notes,
    this.measurements = const {},
  });

  factory ProgressRecord.fromMap(Map<String, dynamic> m, String id) =>
      ProgressRecord(
        id: id,
        studentUid: m['studentUid'] ?? '',
        date: DateTime.tryParse(m['date'] ?? '') ?? DateTime.now(),
        weight: m['weight'] != null ? (m['weight'] as num).toDouble() : null,
        bodyFat: m['bodyFat'] != null ? (m['bodyFat'] as num).toDouble() : null,
        muscle: m['muscle'] != null ? (m['muscle'] as num).toDouble() : null,
        photoUrl: m['photoUrl'],
        notes: m['notes'],
        measurements: Map<String, double>.from(
          (m['measurements'] as Map? ?? {}).map(
            (k, v) => MapEntry(k as String, (v as num).toDouble()),
          ),
        ),
      );

  Map<String, dynamic> toMap() => {
        'studentUid': studentUid,
        'date': date.toIso8601String(),
        'weight': weight,
        'bodyFat': bodyFat,
        'muscle': muscle,
        'photoUrl': photoUrl,
        'notes': notes,
        'measurements': measurements,
      };
}
