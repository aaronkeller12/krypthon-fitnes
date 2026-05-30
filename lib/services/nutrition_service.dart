import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/nutrition_model.dart';

class NutritionService {
  final _col = FirebaseFirestore.instance.collection('nutrition');

  Stream<List<NutritionPlan>> studentPlans(String studentUid) {
    return _col
        .where('studentUid', isEqualTo: studentUid)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => NutritionPlan.fromMap(d.data(), d.id))
            .toList());
  }

  Stream<List<NutritionPlan>> allPlans() {
    return _col
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => NutritionPlan.fromMap(d.data(), d.id))
            .toList());
  }

  Future<void> createPlan(NutritionPlan plan) async {
    await _col.add(plan.toMap());
  }

  Future<void> updatePlan(NutritionPlan plan) async {
    await _col.doc(plan.id).update(plan.toMap());
  }

  Future<void> deletePlan(String id) async {
    await _col.doc(id).update({'isActive': false});
  }
}
