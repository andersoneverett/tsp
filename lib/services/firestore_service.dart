import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/models.dart';

class FirestoreService {
  bool _hasExecutedQuery = false;

  bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  FirebaseFirestore? get _db =>
      isFirebaseReady ? FirebaseFirestore.instance : null;

  /// Configures local offline storage. Defaults to `false` so shared school
  /// or library Chromebooks do not leave cached drafts behind.
  /// Returns `true` when applied immediately in the current session.
  Future<bool> configureOfflinePersistence(bool enabled) async {
    final db = _db;
    if (db == null) return false;
    if (!_hasExecutedQuery) {
      try {
        db.settings = Settings(persistenceEnabled: enabled);
        return true;
      } catch (_) {
        // Fall through if settings were locked by another initialization path.
      }
    }
    if (!enabled) {
      try {
        await db.clearPersistence();
        return true;
      } catch (_) {
        return false;
      }
    }
    return false;
  }

  Future<UserProfile?> fetchUserProfile(String userId) async {
    final db = _db;
    if (db == null) return null;
    _hasExecutedQuery = true;
    final doc = await db.collection('users').doc(userId).get();
    if (!doc.exists) return null;
    return UserProfile.fromFirestore(doc);
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    final db = _db;
    if (db == null) return;
    _hasExecutedQuery = true;
    await db
        .collection('users')
        .doc(profile.id)
        .set(profile.toFirestore(), SetOptions(merge: true));
  }

  Future<List<ServiceProject>> fetchProjects(String userId) async {
    final db = _db;
    if (db == null) return [];
    _hasExecutedQuery = true;
    final snap = await db
        .collection('projects')
        .where('userId', isEqualTo: userId)
        .get();
    return snap.docs.map(ServiceProject.fromFirestore).toList();
  }

  Future<void> saveProject(ServiceProject project) async {
    final db = _db;
    if (db == null) return;
    _hasExecutedQuery = true;
    await db
        .collection('projects')
        .doc(project.id)
        .set(project.toFirestore(), SetOptions(merge: true));
  }

  Future<List<MilestoneCheckIn>> fetchCheckIns(String userId) async {
    final db = _db;
    if (db == null) return [];
    _hasExecutedQuery = true;
    final snap = await db
        .collection('checkins')
        .where('userId', isEqualTo: userId)
        .get();
    final list = snap.docs.map(MilestoneCheckIn.fromFirestore).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> saveCheckIn(MilestoneCheckIn checkIn) async {
    final db = _db;
    if (db == null) return;
    _hasExecutedQuery = true;
    await db
        .collection('checkins')
        .doc(checkIn.id)
        .set(checkIn.toFirestore(), SetOptions(merge: true));
  }

  Future<void> deleteCheckIn(String checkInId) async {
    final db = _db;
    if (db == null) return;
    _hasExecutedQuery = true;
    await db.collection('checkins').doc(checkInId).delete();
  }

  Future<List<CareerArtifactDraft>> fetchArtifacts(String userId) async {
    final db = _db;
    if (db == null) return [];
    _hasExecutedQuery = true;
    final snap = await db
        .collection('artifacts')
        .where('userId', isEqualTo: userId)
        .get();
    return snap.docs.map(CareerArtifactDraft.fromFirestore).toList();
  }

  Future<void> saveArtifact(CareerArtifactDraft artifact) async {
    final db = _db;
    if (db == null) return;
    _hasExecutedQuery = true;
    await db
        .collection('artifacts')
        .doc(artifact.id)
        .set(artifact.toFirestore(), SetOptions(merge: true));
  }
}
