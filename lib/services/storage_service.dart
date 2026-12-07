import 'dart:typed_data';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../firebase_options.dart';
import '../models/models.dart';

class StorageService {
  bool get isFirebaseReady =>
      DefaultFirebaseOptions.isConfigured && Firebase.apps.isNotEmpty;

  Future<SnapshotAttachment> uploadSnapshotMedia({
    required String userId,
    required String fileName,
    required Uint8List bytes,
    required String contentType,
  }) async {
    final now = DateTime.now();
    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final id = 'att-${now.millisecondsSinceEpoch}';

    if (!isFirebaseReady) {
      // Demo Mode simulated upload
      return SnapshotAttachment(
        id: id,
        fileName: safeName,
        downloadUrl: 'demo://snapshots/$userId/$safeName',
        contentType: contentType,
        sizeBytes: bytes.lengthInBytes,
        uploadedAt: now,
      );
    }

    final ref = FirebaseStorage.instance.ref('snapshots/$userId/$id-$safeName');
    await ref.putData(
      bytes,
      SettableMetadata(contentType: contentType),
    );
    final url = await ref.getDownloadURL();
    return SnapshotAttachment(
      id: id,
      fileName: safeName,
      downloadUrl: url,
      contentType: contentType,
      sizeBytes: bytes.lengthInBytes,
      uploadedAt: now,
    );
  }
}
