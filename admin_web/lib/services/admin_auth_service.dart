import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signInWithAdminRole({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final uid = credential.user?.uid;
    if (uid == null) {
      await _auth.signOut();
      throw Exception('Authentication failed: No user account found.');
    }

    DocumentSnapshot<Map<String, dynamic>> userDoc;
    try {
      userDoc = await _firestore.collection('users').doc(uid).get();
    } on FirebaseException catch (e) {
      await _auth.signOut();
      if (e.code == 'permission-denied') {
        throw Exception('Permission Denied: Ensure Firestore Security Rules are published in Firebase Console and your user doc (users/$uid) exists.');
      }
      rethrow;
    }

    if (!userDoc.exists || userDoc.data() == null) {
      await _auth.signOut();
      throw Exception('Access Denied: User profile document (users/$uid) not found in Firestore.');
    }

    final data = userDoc.data()!;
    final role = data['role'] as String? ?? 'user';
    final disabled = data['disabled'] as bool? ?? false;

    if (disabled) {
      await _auth.signOut();
      throw Exception('Access Denied: Your account has been disabled.');
    }

    if (role != 'admin') {
      await _auth.signOut();
      throw Exception('Access Denied: Account does not have administrator privileges (role: "$role").');
    }

    // Update lastLoginAt
    await _firestore.collection('users').doc(uid).set({
      'lastLoginAt': DateTime.now().toIso8601String(),
    }, SetOptions(merge: true));

    return credential;
  }

  Future<String> fetchAdminRole(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        final disabled = doc.data()?['disabled'] as bool? ?? false;
        if (disabled) return 'user';
        return doc.data()?['role'] as String? ?? 'user';
      }
    } catch (_) {}
    return 'user';
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
