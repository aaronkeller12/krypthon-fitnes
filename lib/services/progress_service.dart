import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/progress_model.dart';

class ProgressService {
  final _col = FirebaseFirestore.instance.collection('progress');
  final _storage = FirebaseStorage.instance;

  Stream<List<ProgressRecord>> studentProgress(String studentUid) {
    return _col
        .where('studentUid', isEqualTo: studentUid)
        .orderBy('date', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => ProgressRecord.fromMap(d.data(), d.id))
            .toList());
  }

  Future<String?> uploadPhoto(String studentUid, File photo) async {
    final ref = _storage
        .ref()
        .child('progress/$studentUid/${DateTime.now().millisecondsSinceEpoch}.jpg');
    final task = await ref.putFile(photo);
    return task.ref.getDownloadURL();
  }

  Future<void> addRecord(ProgressRecord record) async {
    await _col.add(record.toMap());
  }

  Future<void> deleteRecord(String id) async {
    await _col.doc(id).delete();
  }
}
