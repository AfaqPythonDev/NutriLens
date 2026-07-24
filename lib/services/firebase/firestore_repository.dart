import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/admin_models.dart';
import '../../models/food_db_item.dart';
import '../../models/meal_entry.dart';
import '../../models/user_model.dart';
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

  // ==================== MEALS & DIARY ====================

  /// Save meal entry to local storage and Firestore (if logged in)
  Future<void> saveMeal(MealEntry meal) async {
    await _localStore.saveMeal(meal);

    if (meal.userId != 'guest') {
      try {
        await _firestore
            .collection('users')
            .doc(meal.userId)
            .collection('meals')
            .doc(meal.id)
            .set(meal.toJson());
      } catch (_) {}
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
    final dayMeals = localMeals.where((m) {
      return m.timestamp.year == date.year &&
          m.timestamp.month == date.month &&
          m.timestamp.day == date.day;
    }).toList();

    if (userId == 'guest' || dayMeals.isNotEmpty) {
      return dayMeals;
    }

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

      final remoteMeals = snapshot.docs
          .map((doc) => MealEntry.fromJson(doc.data()))
          .toList();

      for (var meal in remoteMeals) {
        await _localStore.saveMeal(meal);
      }

      return remoteMeals;
    } catch (_) {
      return dayMeals;
    }
  }

  /// Migrate guest local Hive data to authenticated user's cloud account
  Future<void> migrateGuestDataToUser(String userId) async {
    if (userId == 'guest') return;
    final localMeals = await _localStore.getMeals();
    final guestMeals = localMeals.where((m) => m.userId == 'guest').toList();

    for (var meal in guestMeals) {
      final updatedMeal = meal.copyWith(userId: userId);
      await saveMeal(updatedMeal);
    }
  }

  // ==================== USER PROFILES & ACCOUNTS ====================

  /// Save User Profile
  Future<void> saveProfile(UserProfile profile) async {
    await _localStore.saveProfile(profile);

    if (profile.uid != 'guest') {
      try {
        await _firestore.collection('users').doc(profile.uid).set(
              profile.toJson(),
              SetOptions(merge: true),
            );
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

  // ==================== ADMIN: USER MANAGEMENT ====================

  /// Fetch all registered users for Admin panel
  Future<List<UserModel>> getAllUsers() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      return snapshot.docs.map((doc) => UserModel.fromJson(doc.data())).toList();
    } catch (e) {
      return [];
    }
  }

  /// Promote/demote user role ('user' <-> 'admin')
  Future<void> updateUserRole(String uid, String role) async {
    await _firestore.collection('users').doc(uid).update({'role': role});
  }

  /// Ban or unban user account
  Future<void> setUserDisabled(String uid, bool disabled) async {
    await _firestore.collection('users').doc(uid).update({'disabled': disabled});
  }

  /// Delete user document from Firestore (Admin)
  Future<void> deleteUserDoc(String uid) async {
    await _firestore.collection('users').doc(uid).delete();
  }

  // ==================== GLOBAL FOOD DATABASE (foods/{id}) ====================

  Future<List<FoodDbItem>> getGlobalFoods() async {
    try {
      final snapshot = await _firestore.collection('foods').get();
      return snapshot.docs.map((doc) => FoodDbItem.fromJson(doc.data())).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveGlobalFood(FoodDbItem item) async {
    await _firestore.collection('foods').doc(item.id).set(item.toJson(), SetOptions(merge: true));
  }

  Future<void> deleteGlobalFood(String id) async {
    await _firestore.collection('foods').doc(id).delete();
  }

  // ==================== ANNOUNCEMENTS ====================

  Future<List<AnnouncementModel>> getAnnouncements() async {
    try {
      final snapshot = await _firestore.collection('announcements').get();
      return snapshot.docs.map((doc) => AnnouncementModel.fromJson(doc.data())).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<AnnouncementModel>> getActiveAnnouncements() async {
    try {
      final snapshot = await _firestore
          .collection('announcements')
          .where('active', isEqualTo: true)
          .get();
      return snapshot.docs.map((doc) => AnnouncementModel.fromJson(doc.data())).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAnnouncement(AnnouncementModel announcement) async {
    await _firestore
        .collection('announcements')
        .doc(announcement.id)
        .set(announcement.toJson(), SetOptions(merge: true));
  }

  Future<void> deleteAnnouncement(String id) async {
    await _firestore.collection('announcements').doc(id).delete();
  }

  // ==================== FEEDBACK & REPORTS ====================

  Future<void> submitFeedback(FeedbackModel feedback) async {
    await _firestore.collection('feedback').doc(feedback.id).set(feedback.toJson());
  }

  Future<List<FeedbackModel>> getFeedbackList() async {
    try {
      final snapshot = await _firestore.collection('feedback').get();
      return snapshot.docs.map((doc) => FeedbackModel.fromJson(doc.data())).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> toggleFeedbackResolved(String id, bool resolved) async {
    await _firestore.collection('feedback').doc(id).update({'resolved': resolved});
  }

  Future<void> submitReport(RecognitionReportModel report) async {
    await _firestore.collection('reports').doc(report.id).set(report.toJson());
  }

  Future<List<RecognitionReportModel>> getReports() async {
    try {
      final snapshot = await _firestore.collection('reports').get();
      return snapshot.docs.map((doc) => RecognitionReportModel.fromJson(doc.data())).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> resolveReport(String reportId, {FoodDbItem? verifiedFood}) async {
    if (verifiedFood != null) {
      await saveGlobalFood(verifiedFood);
    }
    await _firestore.collection('reports').doc(reportId).update({'resolved': true});
  }

  // ==================== ADMIN ANALYTICS ====================

  Future<Map<String, dynamic>> getAdminAnalytics() async {
    try {
      final usersSnap = await _firestore.collection('users').get();
      final foodsSnap = await _firestore.collection('foods').get();
      final reportsSnap = await _firestore.collection('reports').get();
      final feedbackSnap = await _firestore.collection('feedback').get();

      final totalUsers = usersSnap.docs.length;
      final activeUsers = usersSnap.docs.where((d) => (d.data()['disabled'] as bool? ?? false) == false).length;
      final totalFoods = foodsSnap.docs.length;
      final pendingReports = reportsSnap.docs.where((d) => (d.data()['resolved'] as bool? ?? false) == false).length;
      final openFeedback = feedbackSnap.docs.where((d) => (d.data()['resolved'] as bool? ?? false) == false).length;

      return {
        'totalUsers': totalUsers,
        'activeUsers': activeUsers,
        'totalFoods': totalFoods,
        'pendingReports': pendingReports,
        'openFeedback': openFeedback,
      };
    } catch (_) {
      return {
        'totalUsers': 0,
        'activeUsers': 0,
        'totalFoods': 0,
        'pendingReports': 0,
        'openFeedback': 0,
      };
    }
  }
}
