import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';
import '../models/models.dart';

class FirestoreService {
  bool get isFirebaseReady =>
      DefaultFirebaseOptions.isConfigured && Firebase.apps.isNotEmpty;

  FirebaseFirestore? get _db =>
      isFirebaseReady ? FirebaseFirestore.instance : null;

  Future<UserProfile?> fetchUserProfile(String uid) async {
    final db = _db;
    if (db == null) return null;
    final doc = await db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserProfile.fromFirestore(doc);
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    final db = _db;
    if (db == null) return;
    await db
        .collection('users')
        .doc(profile.id)
        .set(profile.toFirestore(), SetOptions(merge: true));
  }

  Future<List<Placement>> fetchPlacements({
    required String userId,
    required UserRole role,
  }) async {
    final db = _db;
    if (db == null) return [];
    final collection = db.collection('placements');
    final QuerySnapshot<Map<String, dynamic>> snap;
    if (role == UserRole.supervisor) {
      snap = await collection.where('supervisorId', isEqualTo: userId).get();
    } else if (role == UserRole.admin) {
      snap = await collection.get();
    } else {
      snap = await collection.where('memberId', isEqualTo: userId).get();
    }
    return snap.docs.map(Placement.fromFirestore).toList();
  }

  Future<List<TimeLogPeriod>> fetchTimeLogs({
    required String userId,
    required UserRole role,
  }) async {
    final db = _db;
    if (db == null) return [];
    final collection = db.collection('time_logs');
    final QuerySnapshot<Map<String, dynamic>> snap;
    if (role == UserRole.supervisor) {
      snap = await collection.where('supervisorId', isEqualTo: userId).get();
    } else if (role == UserRole.admin) {
      snap = await collection.get();
    } else {
      snap = await collection.where('memberId', isEqualTo: userId).get();
    }
    return snap.docs.map(TimeLogPeriod.fromFirestore).toList();
  }

  Future<void> saveTimeLogPeriod(TimeLogPeriod period) async {
    final db = _db;
    if (db == null) return;
    await db
        .collection('time_logs')
        .doc(period.id)
        .set(period.toFirestore(), SetOptions(merge: true));
  }

  Future<List<MonthlyReflection>> fetchReflections({
    required String userId,
    required UserRole role,
  }) async {
    final db = _db;
    if (db == null) return [];
    final collection = db.collection('reflections');
    final QuerySnapshot<Map<String, dynamic>> snap;
    if (role == UserRole.supervisor) {
      snap = await collection.where('supervisorId', isEqualTo: userId).get();
    } else if (role == UserRole.admin) {
      snap = await collection.get();
    } else {
      snap = await collection.where('memberId', isEqualTo: userId).get();
    }
    return snap.docs.map(MonthlyReflection.fromFirestore).toList();
  }

  Future<void> saveReflection(MonthlyReflection reflection) async {
    final db = _db;
    if (db == null) return;
    await db
        .collection('reflections')
        .doc(reflection.id)
        .set(reflection.toFirestore(), SetOptions(merge: true));
  }

  Future<List<LearningModule>> fetchLearningModules() async {
    final db = _db;
    if (db == null) return [];
    final snap = await db.collection('learning_modules').get();
    return snap.docs.map(LearningModule.fromFirestore).toList();
  }

  Future<void> saveLearningProgress(
    String userId,
    LearningModule module,
  ) async {
    final db = _db;
    if (db == null) return;
    await db
        .collection('users')
        .doc(userId)
        .collection('learning_progress')
        .doc(module.id)
        .set({
      'moduleId': module.id,
      'status': module.status,
      'progressPercent': module.progressPercent,
      'hoursSyncedToTimeLog': module.hoursSyncedToTimeLog,
      'completedLessonIds':
          module.lessons.where((l) => l.completed).map((l) => l.id).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<List<CohortAnnouncement>> fetchAnnouncements() async {
    final db = _db;
    if (db == null) return [];
    final snap = await db
        .collection('announcements')
        .orderBy('publishedAt', descending: true)
        .get();
    return snap.docs.map(CohortAnnouncement.fromFirestore).toList();
  }
}
