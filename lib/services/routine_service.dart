import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/routine_model.dart';

class RoutineService {
  final _col = FirebaseFirestore.instance.collection('routines');

  Stream<List<RoutineModel>> studentRoutines(String studentUid) {
    return _col
        .where('studentUid', isEqualTo: studentUid)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => RoutineModel.fromMap(d.data(), d.id))
            .toList());
  }

  Stream<List<RoutineModel>> allRoutines() {
    return _col
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => RoutineModel.fromMap(d.data(), d.id))
            .toList());
  }

  Future<void> createRoutine(RoutineModel routine) async {
    await _col.add(routine.toMap());
  }

  Future<void> updateRoutine(RoutineModel routine) async {
    await _col.doc(routine.id).update(routine.toMap());
  }

  Future<void> deleteRoutine(String id) async {
    await _col.doc(id).update({'isActive': false});
  }
}
