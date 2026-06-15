import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'emotion_ai_service.dart';

/// Firestore schema for monitoring and user inputs:
///
/// users/{uid}
///   - email: String
///   - displayName: String
///   - role: String ('student', 'teacher', 'parent', 'counselor', 'admin')
///   - createdAt: Timestamp
///
/// users/{uid}/reflections/{reflectionId}
///   - mood: String
///   - reflection: String
///   - timestamp: Timestamp
///
/// This schema supports role-based monitoring and per-user input history.
class FirestoreService {
  static final FirebaseFirestore firestore = FirebaseFirestore.instance;

  static final FirebaseAuth auth = FirebaseAuth.instance;

  static Future<void> createUserProfile({String? displayName}) async {
    final user = auth.currentUser;
    if (user == null) return;

    await firestore.collection('users').doc(user.uid).set({
      'email': user.email,
      'displayName': displayName ?? user.email ?? 'Unknown User',
      'role': 'student',
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> saveReflection({
    required String mood,
    required String reflection,
  }) async {
    final user = auth.currentUser;

    if (user == null) return;

    final assessment = EmotionAIService.assess(reflection, mood: mood);

    await firestore
        .collection('users')
        .doc(user.uid)
        .collection('reflections')
        .add({
          'mood': mood,
          'reflection': reflection,
          'riskScore': assessment.score,
          'riskLevel': assessment.level,
          'riskConfidence': assessment.confidence,
          'riskSummary': assessment.summary,
          'riskRecommendation': assessment.recommendation,
          'riskSignals': assessment.matchedSignals,
          'protectiveSignals': assessment.protectiveSignals,
          'requiresImmediateSupport': assessment.requiresImmediateSupport,
          'reviewStatus': 'New',
          'timestamp': FieldValue.serverTimestamp(),
        });
  }

  static Stream<QuerySnapshot> getReflections() {
    final user = auth.currentUser;

    return firestore
        .collection('users')
        .doc(user!.uid)
        .collection('reflections')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  static Future<String> getCurrentUserRole() async {
    final user = auth.currentUser;
    if (user == null) return 'student';

    final snapshot = await firestore.collection('users').doc(user.uid).get();
    if (!snapshot.exists) return 'student';

    return snapshot.data()?['role'] as String? ?? 'student';
  }

  static Stream<DocumentSnapshot<Map<String, dynamic>>>
  streamCurrentUserProfile() {
    final user = auth.currentUser;
    if (user == null) {
      return const Stream.empty();
    }

    return firestore.collection('users').doc(user.uid).snapshots();
  }

  static Future<void> updateCurrentUserProfile({
    required String displayName,
  }) async {
    final user = auth.currentUser;
    if (user == null) return;

    await user.updateDisplayName(displayName);

    await firestore.collection('users').doc(user.uid).set({
      'email': user.email,
      'displayName': displayName,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> updateUserRole({
    required String userId,
    required String role,
  }) async {
    final currentRole = await getCurrentUserRole();
    if (currentRole != 'admin') {
      throw StateError('Only admins can change user roles.');
    }

    await firestore.collection('users').doc(userId).set({
      'role': role,
      'roleUpdatedAt': FieldValue.serverTimestamp(),
      'roleUpdatedBy': auth.currentUser?.uid,
    }, SetOptions(merge: true));
  }

  static Future<void> updateReflectionReviewStatus({
    required String userId,
    required String reflectionId,
    required String status,
  }) async {
    final currentRole = await getCurrentUserRole();
    const allowedRoles = ['teacher', 'counselor', 'parent', 'admin'];
    if (!allowedRoles.contains(currentRole)) {
      throw StateError('You do not have access to review reflections.');
    }

    await firestore
        .collection('users')
        .doc(userId)
        .collection('reflections')
        .doc(reflectionId)
        .set({
          'reviewStatus': status,
          'reviewedAt': FieldValue.serverTimestamp(),
          'reviewedBy': auth.currentUser?.uid,
        }, SetOptions(merge: true));
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> streamAllUsers() {
    return firestore.collection('users').snapshots();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> streamUserReflections(
    String userId,
  ) {
    return firestore
        .collection('users')
        .doc(userId)
        .collection('reflections')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }
}
