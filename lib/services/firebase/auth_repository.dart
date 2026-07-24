import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../core/errors/failures.dart';
import '../../models/user_model.dart';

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

  /// Sign in with email & password and check account status
  Future<UserCredential?> signInWithEmail(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = credential.user?.uid ?? _auth.currentUser?.uid;
      if (uid != null) {
        final doc = await _firestore.collection('users').doc(uid).get();
        if (doc.exists && doc.data() != null) {
          final disabled = doc.data()?['disabled'] as bool? ?? false;
          if (disabled) {
            await signOut();
            throw AuthFailure('This account has been disabled by an administrator.', code: 'USER_DISABLED');
          }
        }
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

  /// Register with email, full name, and password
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
        // Send email verification
        try {
          await user.sendEmailVerification();
        } catch (_) {}

        // Create users/{uid} document in Firestore with role: "user"
        final userModel = UserModel(
          uid: user.uid,
          email: user.email ?? email.trim(),
          fullName: fullName.trim().isEmpty ? 'Gym Member' : fullName.trim(),
          role: 'user', // ALWAYS default role: "user"
          disabled: false,
          createdAt: DateTime.now(),
          emailVerified: user.emailVerified,
        );

        await _firestore.collection('users').doc(user.uid).set(
              userModel.toJson(),
              SetOptions(merge: true),
            );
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
      if (_auth.currentUser != null) {
        return null;
      }
      throw AuthFailure(e.toString());
    }
  }

  /// Google Sign-In with user document setup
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
        final docRef = _firestore.collection('users').doc(user.uid);
        final doc = await docRef.get();

        if (doc.exists && (doc.data()?['disabled'] as bool? ?? false)) {
          await signOut();
          throw AuthFailure('This account has been disabled by an administrator.', code: 'USER_DISABLED');
        }

        if (!doc.exists) {
          final userModel = UserModel(
            uid: user.uid,
            email: user.email ?? '',
            fullName: user.displayName ?? googleUser.displayName ?? 'Gym Member',
            role: 'user',
            disabled: false,
            createdAt: DateTime.now(),
            emailVerified: user.emailVerified,
          );
          await docRef.set(userModel.toJson(), SetOptions(merge: true));
        }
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
      // 1. Delete user document from Firestore
      await _firestore.collection('users').doc(uid).delete();
      // 2. Delete user account from Firebase Auth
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
