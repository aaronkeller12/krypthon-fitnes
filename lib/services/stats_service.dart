import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/stats_model.dart';
import '../models/progress_model.dart';

class StatsService {
  final _db = FirebaseFirestore.instance;

  Stream<DashboardStats> adminStats(String adminUid) {
    // Combine multiple streams into one using async*
    return Stream.periodic(const Duration(seconds: 10))
        .asyncMap((_) => _fetchStats(adminUid))
        .distinct();
  }

  Future<DashboardStats> _fetchStats(String adminUid) async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);

    final results = await Future.wait([
      _db.collection('users').where('role', isEqualTo: 'student').count().get(),
      _db
          .collection('users')
          .where('role', isEqualTo: 'student')
          .where('isActive', isEqualTo: true)
          .count()
          .get(),
      _db.collection('routines').where('isActive', isEqualTo: true).count().get(),
      _db
          .collection('nutrition')
          .where('isActive', isEqualTo: true)
          .count()
          .get(),
      _db
          .collection('messages')
          .where('receiverId', isEqualTo: adminUid)
          .where('isRead', isEqualTo: false)
          .count()
          .get(),
    ]);

    // Count today's check-ins
    final checkins = await _db
        .collection('progress')
        .where('date',
            isGreaterThanOrEqualTo: startOfDay.toIso8601String())
        .count()
        .get();

    return DashboardStats(
      totalStudents: (results[0] as AggregateQuerySnapshot).count ?? 0,
      activeStudents: (results[1] as AggregateQuerySnapshot).count ?? 0,
      totalRoutines: (results[2] as AggregateQuerySnapshot).count ?? 0,
      totalNutritionPlans: (results[3] as AggregateQuerySnapshot).count ?? 0,
      unreadMessages: (results[4] as AggregateQuerySnapshot).count ?? 0,
      checkInsToday: checkins.count ?? 0,
    );
  }

  // Weight history for chart
  Stream<List<WeightPoint>> weightHistory(String studentUid,
      {int days = 30}) {
    final from =
        DateTime.now().subtract(Duration(days: days)).toIso8601String();
    return _db
        .collection('progress')
        .where('studentUid', isEqualTo: studentUid)
        .where('date', isGreaterThanOrEqualTo: from)
        .orderBy('date')
        .snapshots()
        .map((s) => s.docs
            .map((d) => ProgressRecord.fromMap(d.data(), d.id))
            .where((r) => r.weight != null)
            .map((r) => WeightPoint(date: r.date, weight: r.weight!))
            .toList());
  }
}
