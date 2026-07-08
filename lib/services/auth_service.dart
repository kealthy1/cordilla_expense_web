import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<AppUser> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );

    final firebaseUser = credential.user;

    if (firebaseUser == null) {
      throw Exception('Login failed.');
    }

    return getCurrentAppUser();
  }

  Future<AppUser> getCurrentAppUser() async {
    final firebaseUser = _auth.currentUser;

    if (firebaseUser == null) {
      throw Exception('User not logged in.');
    }

    final doc = await _db
        .collection('expense_tracker_users')
        .doc(firebaseUser.uid)
        .get();

    if (!doc.exists) {
      await signOut();
      throw Exception('User profile not found.');
    }

    final user = AppUser.fromMap(
      firebaseUser.uid,
      doc.data()!,
    );

    if (!user.isActive) {
      await signOut();
      throw Exception('User is inactive.');
    }

    return user;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  bool get isLoggedIn {
    return _auth.currentUser != null;
  }
}
