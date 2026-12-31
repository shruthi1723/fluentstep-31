import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/lesson.dart';

/// Optional Firebase Firestore synchronization service.
/// Gracefully no-ops when Firebase is not configured on the device.
class FirebaseSyncService {
  bool get isAvailable => Firebase.apps.isNotEmpty;

  Future<bool> initializeSafely() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      return true;
    } catch (_) {
      // Offline / unconfigured Firebase is expected in local dev builds.
      return false;
    }
  }

  Future<void> pushPracticeRecord({
    required String userId,
    required PracticeRecord record,
  }) async {
    if (!isAvailable) return;
    final collection = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('practice_records');
    await collection.add(record.toJson());
  }

  Future<List<PracticeRecord>> fetchPracticeRecords({
    required String userId,
    int limit = 50,
  }) async {
    if (!isAvailable) return const [];
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('practice_records')
        .orderBy('completedAt', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) => PracticeRecord.fromJson(doc.data()))
        .toList();
  }
}
