import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../core/errors/failures.dart';

class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  User? get currentUser {
    try {
      return _auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  bool get isGuest => currentUser == null;

  String get currentUserId => currentUser?.uid ?? 'guest';

  Stream<User?> get authStateChanges {
    try {
      return _auth.authStateChanges();
    } catch (_) {
      return Stream.value(null);
    }
  }

  /// Ensures users/{uid} document exists/is updated in Firestore on sign-up AND every login.
  /// Sets: email, name, role (default "user", never overwrites existing admin), disabled, createdAt, lastLoginAt.
  /// Uses SetOptions(merge: true) to preserve unmentioned fields.
  Future<void> _syncUserDocument({
    required User user,
    String? nameInput,
  }) async {
    final docRef = _firestore.collection('users').doc(user.uid);
    final now = DateTime.now().toIso8601String();

    try {
      final snapshot = await docRef.get();

      String roleToUse = 'user';
      bool disabledToUse = false;
      String? createdAtToUse;
      String existingName = '';

      if (snapshot.exists && snapshot.data() != null) {
        final data = snapshot.data()!;
        roleToUse = data['role'] as String? ?? 'user'; // Never overwrite existing admin role
        disabledToUse = data['disabled'] as bool? ?? false;
        createdAtToUse = data['createdAt'] as String?;
        existingName = (data['name'] as String?) ?? (data['fullName'] as String?) ?? '';

        if (disabledToUse) {
          await signOut();
          throw AuthFailure('This account has been disabled by an administrator.', code: 'USER_DISABLED');
        }
      }

      final resolvedName = (nameInput != null && nameInput.trim().isNotEmpty)
          ? nameInput.trim()
          : (existingName.isNotEmpty
              ? existingName
              : (user.displayName != null && user.displayName!.isNotEmpty
                  ? user.displayName!
                  : 'Gym Member'));

      final userData = <String, dynamic>{
        'uid': user.uid,
        'email': user.email ?? '',
        'name': resolvedName,
        'fullName': resolvedName,
        'role': roleToUse,
        'disabled': disabledToUse,
        'lastLoginAt': now,
        'emailVerified': user.emailVerified,
      };

      if (createdAtToUse != null) {
        userData['createdAt'] = createdAtToUse;
      } else {
        userData['createdAt'] = now;
      }

      await docRef.set(userData, SetOptions(merge: true));
    } catch (e) {
      final errorMsg = 'Firestore user doc write error [users/${user.uid}]: $e';
      print(errorMsg);
      debugPrint(errorMsg);

      if (e is AuthFailure) {
        rethrow;
      }
      throw AuthFailure('Failed to sync user profile in database: ${e.toString()}');
    }
  }

  /// Sign in with email & password and update users/{uid} doc
  Future<UserCredential?> signInWithEmail(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user ?? _auth.currentUser;
      if (user != null) {
        await _syncUserDocument(user: user);
      }

      return credential;
    } on FirebaseAuthException catch (e) {
      final message = switch (e.code) {
        'wrong-password' || 'invalid-credential' => 'Incorrect password or email.',
        'user-not-found' => 'No account found with this email.',
        'user-disabled' => 'This account has been disabled.',
        'network-request-failed' => 'Network error. Please check your internet connection.',
        'too-many-requests' => 'Too many failed login attempts. Please try again later.',
        _ => e.message ?? 'Authentication failed',
      };
      throw AuthFailure(message, code: e.code);
    } catch (e) {
      if (e is AuthFailure) rethrow;
      if (_auth.currentUser != null) {
        return null;
      }
      throw AuthFailure(e.toString());
    }
  }

  /// Register with email, full name, and password & create users/{uid} doc
  Future<UserCredential?> registerWithEmail({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user ?? _auth.currentUser;
      if (user != null) {
        try {
          await user.sendEmailVerification();
        } catch (_) {}

        await _syncUserDocument(user: user, nameInput: fullName);
      }

      return credential;
    } on FirebaseAuthException catch (e) {
      final message = switch (e.code) {
        'email-already-in-use' => 'An account already exists with this email address.',
        'invalid-email' => 'Please enter a valid email address.',
        'weak-password' => 'Password should be at least 6 characters long.',
        'network-request-failed' => 'Network error. Please check your connection.',
        _ => e.message ?? 'Registration failed',
      };
      throw AuthFailure(message, code: e.code);
    } catch (e) {
      if (e is AuthFailure) rethrow;
      if (_auth.currentUser != null) {
        return null;
      }
      throw AuthFailure(e.toString());
    }
  }

  /// Google Sign-In with users/{uid} doc sync
  Future<UserCredential?> signInWithGoogle({String? serverClientId}) async {
    try {
      GoogleSignInAccount? googleUser;
      
      try {
        final googleSignIn = GoogleSignIn();
        googleUser = await googleSignIn.signIn();
      } catch (_) {
        final googleSignIn = GoogleSignIn(
          serverClientId: serverClientId ??
              '540029186072-smliudbkbmb18ivloufblm6d078am3b0.apps.googleusercontent.com',
        );
        googleUser = await googleSignIn.signIn();
      }

      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user ?? _auth.currentUser;

      if (user != null) {
        await _syncUserDocument(
          user: user,
          nameInput: googleUser.displayName ?? user.displayName,
        );
      }

      return userCredential;
    } catch (e) {
      if (e is AuthFailure) rethrow;
      if (_auth.currentUser != null) {
        return null;
      }
      final errorMsg = e.toString();
      if (errorMsg.contains('ApiException: 10') || errorMsg.contains('10:')) {
        throw AuthFailure(
          'Google Sign-In Error (ApiException 10).\nCheck google-services.json & Firebase SHA-1 configuration.',
          code: 'GOOGLE_SIGN_IN_NOT_CONFIGURED',
        );
      }
      throw AuthFailure('Google sign-in failed: $errorMsg');
    }
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      final message = switch (e.code) {
        'user-not-found' => 'No user account found with this email.',
        'invalid-email' => 'Please enter a valid email address.',
        _ => e.message ?? 'Failed to send password reset email.',
      };
      throw AuthFailure(message, code: e.code);
    } catch (e) {
      throw AuthFailure(e.toString());
    }
  }

  /// Send email verification to current user
  Future<void> sendEmailVerification() async {
    try {
      final user = _auth.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
      }
    } catch (e) {
      throw AuthFailure('Failed to send verification email.');
    }
  }

  /// Fetch user role ('user' | 'admin')
  Future<String> fetchUserRole(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return doc.data()?['role'] as String? ?? 'user';
      }
    } catch (_) {}
    return 'user';
  }

  /// Delete Account (removes Firestore user data + Auth user)
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) return;
    final uid = user.uid;

    try {
      await _firestore.collection('users').doc(uid).delete();
      await user.delete();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        throw AuthFailure('Re-authentication required. Please sign out and sign in again before deleting your account.');
      }
      throw AuthFailure(e.message ?? 'Failed to delete account.');
    } catch (e) {
      throw AuthFailure('Account deletion failed: ${e.toString()}');
    }
  }

  /// Sign Out
  Future<void> signOut() async {
    try {
      await GoogleSignIn().signOut();
    } catch (_) {}
    try {
      await _auth.signOut();
    } catch (_) {}
  }
}
