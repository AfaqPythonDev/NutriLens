import 'package:cloud_firestore/cloud_firestore.dart';

class AdminFirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- USERS ---
  Stream<QuerySnapshot<Map<String, dynamic>>> streamUsers() {
    return _db.collection('users').snapshots();
  }

  Future<void> updateUserRole(String uid, String newRole) async {
    await _db.collection('users').doc(uid).update({'role': newRole});
  }

  Future<void> setUserDisabled(String uid, bool disabled) async {
    await _db.collection('users').doc(uid).update({'disabled': disabled});
  }

  Future<void> deleteUser(String uid) async {
    await _db.collection('users').doc(uid).delete();
  }

  // --- GLOBAL FOODS ---
  Stream<QuerySnapshot<Map<String, dynamic>>> streamFoods() {
    return _db.collection('foods').snapshots();
  }

  Future<void> addFood(Map<String, dynamic> data) async {
    await _db.collection('foods').add({
      ...data,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> updateFood(String foodId, Map<String, dynamic> data) async {
    await _db.collection('foods').doc(foodId).update(data);
  }

  Future<void> deleteFood(String foodId) async {
    await _db.collection('foods').doc(foodId).delete();
  }

  // --- RECOGNITION REPORTS ---
  Stream<QuerySnapshot<Map<String, dynamic>>> streamReports() {
    return _db.collection('reports').snapshots();
  }

  Future<void> updateReportStatus(String reportId, String status) async {
    await _db.collection('reports').doc(reportId).update({
      'status': status,
      'reviewedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> deleteReport(String reportId) async {
    await _db.collection('reports').doc(reportId).delete();
  }

  // --- ANNOUNCEMENTS ---
  Stream<QuerySnapshot<Map<String, dynamic>>> streamAnnouncements() {
    return _db.collection('announcements').snapshots();
  }

  Future<void> addAnnouncement(Map<String, dynamic> data) async {
    await _db.collection('announcements').add({
      ...data,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> toggleAnnouncementActive(String id, bool active) async {
    await _db.collection('announcements').doc(id).update({'active': active});
  }

  Future<void> deleteAnnouncement(String id) async {
    await _db.collection('announcements').doc(id).delete();
  }

  // --- FEEDBACK ---
  Stream<QuerySnapshot<Map<String, dynamic>>> streamFeedback() {
    return _db.collection('feedback').snapshots();
  }

  Future<void> markFeedbackResolved(String id, bool resolved) async {
    await _db.collection('feedback').doc(id).update({'resolved': resolved});
  }

  Future<void> deleteFeedback(String id) async {
    await _db.collection('feedback').doc(id).delete();
  }

  // --- ADMIN SETTINGS ---
  Future<Map<String, dynamic>> getAdminSettings() async {
    final doc = await _db.collection('settings').doc('global').get();
    return doc.data() ?? {
      'fatLossDeficit': 400,
      'muscleGainSurplus': 350,
      'defaultCalorieTarget': 2200,
      'systemMaintenance': false,
    };
  }

  Future<void> saveAdminSettings(Map<String, dynamic> settings) async {
    await _db.collection('settings').doc('global').set(settings, SetOptions(merge: true));
  }
}
