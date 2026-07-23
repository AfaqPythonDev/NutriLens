import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../core/errors/failures.dart';

class AuthRepository {
  final FirebaseAuth _auth;

  AuthRepository({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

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

  /// Sign in with email & password
  Future<UserCredential?> signInWithEmail(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.message ?? 'Authentication failed', code: e.code);
    } catch (e) {
      // Safety net for firebase_auth Pigeon type-cast bug (PigeonUserDetails)
      if (_auth.currentUser != null) {
        return null; // Successfully logged in despite response parsing error
      }
      throw AuthFailure(e.toString());
    }
  }

  /// Register with email & password
  Future<UserCredential?> registerWithEmail(String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.message ?? 'Registration failed', code: e.code);
    } catch (e) {
      // Safety net for firebase_auth Pigeon type-cast bug (PigeonUserDetails)
      if (_auth.currentUser != null) {
        return null; // User successfully created & logged in despite response parsing error
      }
      throw AuthFailure(e.toString());
    }
  }

  /// Google Sign-In with fallback mechanisms
  Future<UserCredential?> signInWithGoogle({String? serverClientId}) async {
    try {
      GoogleSignInAccount? googleUser;
      
      // Attempt 1: Standard GoogleSignIn using native default_web_client_id from google-services.json
      try {
        final googleSignIn = GoogleSignIn();
        googleUser = await googleSignIn.signIn();
      } catch (_) {
        // Attempt 2: Explicit serverClientId fallback
        final googleSignIn = GoogleSignIn(
          serverClientId: serverClientId ??
              '540029186072-smliudbkbmb18ivloufblm6d078am3b0.apps.googleusercontent.com',
        );
        googleUser = await googleSignIn.signIn();
      }

      if (googleUser == null) return null; // User canceled sign-in

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await _auth.signInWithCredential(credential);
    } catch (e) {
      // Safety net for firebase_auth Pigeon type-cast bug (PigeonUserDetails)
      if (_auth.currentUser != null) {
        return null;
      }
      final errorMsg = e.toString();
      if (errorMsg.contains('ApiException: 10') || errorMsg.contains('10:')) {
        throw AuthFailure(
          'Google Sign-In Error (ApiException 10).\n\nPossible Causes:\n1. If testing a Codemagic APK: Update GOOGLE_SERVICES_JSON variable in Codemagic settings.\n2. If testing locally: Run "flutter clean && flutter run".\n3. Ensure "Support Email" is set under Firebase Console -> Project Settings.\n\nRaw error: $errorMsg',
          code: 'GOOGLE_SIGN_IN_NOT_CONFIGURED',
        );
      }
      throw AuthFailure('Google sign-in failed: $errorMsg');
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
