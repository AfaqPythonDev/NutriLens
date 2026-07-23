import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'app.dart';
import 'services/local/hive_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase safely with DefaultFirebaseOptions
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    // Firebase initialization optional for guest local mode
  }

  // Check auth & guest status for initial route
  final localStore = LocalStorageService();
  final isOnboarded = await localStore.isOnboarded();
  final isGuest = await localStore.isGuestMode();
  final user = FirebaseAuth.instance.currentUser;
  final allowedIn = (user != null) || isGuest;

  final String initialLocation;
  if (!allowedIn) {
    initialLocation = '/auth';
  } else {
    initialLocation = isOnboarded ? '/home' : '/onboarding';
  }

  runApp(
    ProviderScope(
      child: NutriLensApp(initialLocation: initialLocation),
    ),
  );
}
