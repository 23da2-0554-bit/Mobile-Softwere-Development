// lib/services/user_service.dart
// Handles user profile CRUD operations in Firestore.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId => _auth.currentUser!.uid;

  /// Get user profile as a real-time stream.
  Stream<DocumentSnapshot> getUserProfile() {
    return _db.collection('users').doc(_userId).snapshots();
  }

  /// Get user profile once (as a Future).
  Future<DocumentSnapshot> getUserProfileOnce() {
    return _db.collection('users').doc(_userId).get();
  }

  /// Update user profile fields.
  Future<void> updateProfile(Map<String, dynamic> data) async {
    await _db.collection('users').doc(_userId).update(data);
  }

  /// Save or create user profile (merge to avoid overwriting).
  Future<void> saveProfile(Map<String, dynamic> data) async {
    await _db
        .collection('users')
        .doc(_userId)
        .set(data, SetOptions(merge: true));
  }
}
