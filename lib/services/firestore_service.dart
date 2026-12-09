import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/models.dart';

class FirestoreService {
  bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  FirebaseFirestore? get _db =>
      isFirebaseReady ? FirebaseFirestore.instance : null;

  Future<UserProfile?> fetchUserProfile(String userId) async {
    final db = _db;
    if (db == null) return null;
    final doc = await db.collection('users').doc(userId).get();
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

  Future<List<ServiceProject>> fetchProjects(String userId) async {
    final db = _db;
    if (db == null) return [];
    final snap = await db
        .collection('projects')
        .where('userId', isEqualTo: userId)
        .get();
    return snap.docs.map(ServiceProject.fromFirestore).toList();
  }

  Future<void> saveProject(ServiceProject project) async {
    final db = _db;
    if (db == null) return;
    await db
        .collection('projects')
        .doc(project.id)
        .set(project.toFirestore(), SetOptions(merge: true));
  }

  Future<List<MilestoneCheckIn>> fetchCheckIns(String userId) async {
    final db = _db;
    if (db == null) return [];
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
    await db
        .collection('checkins')
        .doc(checkIn.id)
        .set(checkIn.toFirestore(), SetOptions(merge: true));
  }

  Future<void> deleteCheckIn(String checkInId) async {
    final db = _db;
    if (db == null) return;
    await db.collection('checkins').doc(checkInId).delete();
  }

  Future<List<CareerArtifactDraft>> fetchArtifacts(String userId) async {
    final db = _db;
    if (db == null) return [];
    final snap = await db
        .collection('artifacts')
        .where('userId', isEqualTo: userId)
        .get();
    return snap.docs.map(CareerArtifactDraft.fromFirestore).toList();
  }

  Future<void> saveArtifact(CareerArtifactDraft artifact) async {
    final db = _db;
    if (db == null) return;
    await db
        .collection('artifacts')
        .doc(artifact.id)
        .set(artifact.toFirestore(), SetOptions(merge: true));
  }

  Future<List<VerificationRequest>> fetchVerifications(String userId) async {
    final db = _db;
    if (db == null) return [];
    final snap = await db
        .collection('verifications')
        .where('userId', isEqualTo: userId)
        .get();
    final list = snap.docs.map(VerificationRequest.fromFirestore).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<VerificationRequest?> fetchVerificationByToken(String tokenId) async {
    final db = _db;
    if (db == null || tokenId.trim().isEmpty) return null;
    final doc = await db.collection('verifications').doc(tokenId.trim()).get();
    if (!doc.exists) return null;
    return VerificationRequest.fromFirestore(doc);
  }

  Future<void> createVerificationRequest(VerificationRequest request) async {
    final db = _db;
    if (db == null) return;
    await db
        .collection('verifications')
        .doc(request.id)
        .set(request.toFirestore());
  }

  Future<void> deleteVerificationRequest(String tokenId) async {
    final db = _db;
    if (db == null) return;
    await db.collection('verifications').doc(tokenId).delete();
  }

  Future<void> submitVerificationSignOff({
    required String tokenId,
    required String signedName,
    required String endorsementNote,
    required DateTime verifiedAt,
  }) async {
    final db = _db;
    if (db == null) return;
    await db.collection('verifications').doc(tokenId).update(
          VerificationRequest.toAdultSignOffUpdate(
            signedName: signedName,
            endorsementNote: endorsementNote,
            verifiedAt: verifiedAt,
          ),
        );
  }
}
