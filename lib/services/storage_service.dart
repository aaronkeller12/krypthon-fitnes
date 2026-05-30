import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StorageService {
  final _storage = FirebaseStorage.instance;
  final _firestore = FirebaseFirestore.instance;

  Future<String> uploadProfilePhoto(String uid, File photo) async {
    final ref =
        _storage.ref().child('profiles/$uid/avatar.jpg');
    final task = await ref.putFile(
      photo,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    final url = await task.ref.getDownloadURL();
    await _firestore.collection('users').doc(uid).update({'photoUrl': url});
    return url;
  }

  Future<void> deleteProfilePhoto(String uid) async {
    try {
      await _storage.ref().child('profiles/$uid/avatar.jpg').delete();
    } catch (_) {}
    await _firestore
        .collection('users')
        .doc(uid)
        .update({'photoUrl': FieldValue.delete()});
  }
}
