import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app.dart';
import 'services/local/hive_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase safely (fallback options if config not loaded yet)
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Firebase initialization optional for guest local mode
  }

  // Check onboarding status
  final localStore = LocalStorageService();
  final isOnboarded = await localStore.isOnboarded();

  final initialLocation = isOnboarded ? '/home' : '/onboarding';

  runApp(
    ProviderScope(
      child: NutriLensApp(initialLocation: initialLocation),
    ),
  );
}
