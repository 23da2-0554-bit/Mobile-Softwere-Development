// lib/services/auth_service.dart
// Handles Firebase Authentication + Firestore user profile creation.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Currently signed-in user (null when logged out).
  User? get currentUser => _auth.currentUser;

  /// Stream that emits whenever the auth state changes (login / logout).
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Register ───────────────────────────────────────────────────
  Future<UserCredential> register(
      String email, String password, String name, String phone) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await cred.user?.updateDisplayName(name);

    // Save the new user profile to Firestore
    await _db.collection('users').doc(cred.user!.uid).set({
      'name': name,
      'email': email,
      'phone': phone,
      'address': '',
      'createdAt': FieldValue.serverTimestamp(),
    });
    return cred;
  }

  // ── Login ──────────────────────────────────────────────────────
  Future<UserCredential> login(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // ── Logout ─────────────────────────────────────────────────────
  Future<void> logout() async => await _auth.signOut();
}
