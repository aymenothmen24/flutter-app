import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/emotion_result.dart';

class FirestoreService extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  // ── Collection reference ──────────────────────────────────────────────────
  CollectionReference<Map<String, dynamic>>? get _historyRef {
    if (_uid == null) return null;
    return _db.collection('users').doc(_uid).collection('history');
  }

  // ── Save result ───────────────────────────────────────────────────────────
  Future<String?> saveResult(EmotionResult result) async {
    try {
      final ref = _historyRef;
      if (ref == null) return null;
      final doc = await ref.add(result.toMap());
      return doc.id;
    } catch (e) {
      debugPrint('FirestoreService.saveResult error: $e');
      return null;
    }
  }

  // ── Get history stream ────────────────────────────────────────────────────
  Stream<List<EmotionResult>> historyStream({int limit = 50}) {
    final ref = _historyRef;
    if (ref == null) return Stream.value([]);

    return ref
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) => EmotionResult.fromMap(doc.id, doc.data()))
        .toList());
  }

  // ── Delete one item ───────────────────────────────────────────────────────
  Future<bool> deleteResult(String resultId) async {
    try {
      await _historyRef?.doc(resultId).delete();
      return true;
    } catch (e) {
      debugPrint('FirestoreService.deleteResult error: $e');
      return false;
    }
  }

  // ── Clear all history ─────────────────────────────────────────────────────
  Future<void> clearHistory() async {
    try {
      final ref = _historyRef;
      if (ref == null) return;
      final snap = await ref.get();
      final batch = _db.batch();
      for (final doc in snap.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      notifyListeners();
    } catch (e) {
      debugPrint('FirestoreService.clearHistory error: $e');
    }
  }

  // ── Aggregate stats ───────────────────────────────────────────────────────
  Future<Map<String, int>> getEmotionStats() async {
    final ref = _historyRef;
    if (ref == null) return {};
    final snap = await ref.get();
    final Map<String, int> stats = {};
    for (final doc in snap.docs) {
      final emotion = doc.data()['dominantEmotion'] as String? ?? 'neutral';
      stats[emotion] = (stats[emotion] ?? 0) + 1;
    }
    return stats;
  }

  // ── Save user profile metadata ────────────────────────────────────────────
  Future<void> saveUserProfile({
    required String uid,
    required String email,
    required String displayName,
  }) async {
    try {
      await _db.collection('users').doc(uid).set({
        'email': email,
        'displayName': displayName,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('FirestoreService.saveUserProfile error: $e');
    }
  }
}