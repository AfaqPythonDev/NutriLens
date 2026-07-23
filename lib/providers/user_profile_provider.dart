import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';
import '../services/firebase/firestore_repository.dart';

class UserProfileNotifier extends StateNotifier<UserProfile> {
  final FirestoreRepository _firestoreRepo;

  UserProfileNotifier({FirestoreRepository? firestoreRepo})
      : _firestoreRepo = firestoreRepo ?? FirestoreRepository(),
        super(UserProfile.defaultGuest()) {
    loadProfile();
  }

  /// Load profile from storage (Firestore / Hive)
  Future<void> loadProfile() async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
    final profile = await _firestoreRepo.getProfile(uid);
    state = profile;
  }

  /// Update user stats, recompute targets with Mifflin-St Jeor, and persist
  Future<void> updateProfile({
    required String name,
    required String gender,
    required int age,
    required double heightCm,
    required double weightKg,
    required String activityLevel,
    required String goal,
    String units = 'metric',
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';

    // Recalculate BMR, TDEE, and targets via UserProfile.create
    final updated = UserProfile.create(
      uid: uid,
      name: name.trim().isEmpty ? 'Gym Member' : name.trim(),
      gender: gender,
      age: age,
      heightCm: heightCm,
      weightKg: weightKg,
      activityLevel: activityLevel,
      goal: goal,
      units: units,
      theme: state.theme,
    );

    // Save to Firestore (if logged in) and Hive/SharedPreferences (if guest or offline)
    await _firestoreRepo.saveProfile(updated);

    // Update Riverpod state live
    state = updated;
  }
}

/// Global UserProfile provider - single source of truth across Dashboard & Profile
final userProfileProvider =
    StateNotifierProvider<UserProfileNotifier, UserProfile>((ref) {
  return UserProfileNotifier();
});
