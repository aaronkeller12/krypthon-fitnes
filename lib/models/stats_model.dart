class DashboardStats {
  final int totalStudents;
  final int activeStudents;
  final int totalRoutines;
  final int totalNutritionPlans;
  final int checkInsToday;
  final int unreadMessages;

  const DashboardStats({
    this.totalStudents = 0,
    this.activeStudents = 0,
    this.totalRoutines = 0,
    this.totalNutritionPlans = 0,
    this.checkInsToday = 0,
    this.unreadMessages = 0,
  });
}

class WeightPoint {
  final DateTime date;
  final double weight;

  const WeightPoint({required this.date, required this.weight});
}
