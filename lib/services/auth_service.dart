import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserModel?> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
    if (credential.user == null) return null;
    return _fetchUser(credential.user!.uid);
  }

  Future<UserModel?> _fetchUser(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data()!, uid);
  }

  Future<UserModel?> getCurrentUserModel() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _fetchUser(user.uid);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Called by admin to create students
  Future<UserModel> createStudent({
    required String email,
    required String password,
    required String name,
    String? phone,
  }) async {
    // Create auth user via secondary app to avoid signing out admin
    final secondary = await FirebaseAuth.instanceFor(
      app: _auth.app,
    );
    // We use Admin SDK on backend; for client side use Cloud Function
    // Here we store directly for prototype — replace with Cloud Function in production
    final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
    final uid = credential.user!.uid;
    final model = UserModel(
      uid: uid,
      email: email.trim(),
      name: name.trim(),
      role: 'student',
      phone: phone,
      createdAt: DateTime.now(),
    );
    await _firestore.collection('users').doc(uid).set(model.toMap());
    return model;
  }

  Future<void> updatePassword(String newPassword) async {
    await _auth.currentUser?.updatePassword(newPassword);
  }
}
