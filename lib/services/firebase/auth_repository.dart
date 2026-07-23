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

  /// Google Sign-In
  Future<UserCredential?> signInWithGoogle({String? serverClientId}) async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
        serverClientId: serverClientId ??
            '540029186072-smliudbkbmb18ivloufblm6d078am3b0.apps.googleusercontent.com',
      );
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) return null; // Canceled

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
          'Google Sign-In Error (ApiException 10). Please clean and rebuild your app (flutter clean && flutter run) so Android compiles the updated google-services.json.\n\nDetails: $errorMsg',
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
