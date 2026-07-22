import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/meal_entry.dart';
import '../../models/user_profile.dart';
import '../local/hive_service.dart';

class FirestoreRepository {
  final FirebaseFirestore _firestore;
  final LocalStorageService _localStore;

  FirestoreRepository({
    FirebaseFirestore? firestore,
    LocalStorageService? localStore,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _localStore = localStore ?? LocalStorageService();

  /// Save meal entry to local storage and Firestore (if logged in)
  Future<void> saveMeal(MealEntry meal) async {
    // 1. Save to local storage first for instant feedback & offline capability
    await _localStore.saveMeal(meal);

    // 2. Sync to Cloud Firestore if non-guest user
    if (meal.userId != 'guest') {
      try {
        await _firestore
            .collection('users')
            .doc(meal.userId)
            .collection('meals')
            .doc(meal.id)
            .set(meal.toJson());
      } catch (_) {
        // Offline or Firestore unavailable; cached locally
      }
    }
  }

  /// Delete meal entry
  Future<void> deleteMeal(String userId, String mealId) async {
    await _localStore.deleteMeal(mealId);

    if (userId != 'guest') {
      try {
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('meals')
            .doc(mealId)
            .delete();
      } catch (_) {}
    }
  }

  /// Fetch meals for a given date
  Future<List<MealEntry>> getMealsForDate(String userId, DateTime date) async {
    final localMeals = await _localStore.getMeals();
    
    // Filter local meals matching day
    final dayMeals = localMeals.where((m) {
      return m.timestamp.year == date.year &&
          m.timestamp.month == date.month &&
          m.timestamp.day == date.day;
    }).toList();

    if (userId == 'guest' || dayMeals.isNotEmpty) {
      return dayMeals;
    }

    // Try Firestore fetch
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('meals')
          .where('timestamp', isGreaterThanOrEqualTo: startOfDay.toIso8601String())
          .where('timestamp', isLessThanOrEqualTo: endOfDay.toIso8601String())
          .get();

      return snapshot.docs
          .map((doc) => MealEntry.fromJson(doc.data()))
          .toList();
    } catch (_) {
      return dayMeals;
    }
  }

  /// Save User Profile
  Future<void> saveProfile(UserProfile profile) async {
    await _localStore.saveProfile(profile);

    if (profile.uid != 'guest') {
      try {
        await _firestore.collection('users').doc(profile.uid).set(profile.toJson());
      } catch (_) {}
    }
  }

  /// Get User Profile
  Future<UserProfile> getProfile(String userId) async {
    final localProfile = await _localStore.getProfile();
    if (localProfile != null) return localProfile;

    if (userId != 'guest') {
      try {
        final doc = await _firestore.collection('users').doc(userId).get();
        if (doc.exists && doc.data() != null) {
          final profile = UserProfile.fromJson(doc.data()!);
          await _localStore.saveProfile(profile);
          return profile;
        }
      } catch (_) {}
    }

    return UserProfile.defaultGuest();
  }
}
