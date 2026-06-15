import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/emotion_ai_service.dart';
import '../services/firestore_service.dart';

/// Sample monitoring screen for counselor/teacher/parent access.
///
/// Firestore schema assumed by this screen:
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
/// This screen lists user profiles and enables selection of the latest
/// reflection entries for monitoring.
class MonitoringDashboardScreen extends StatelessWidget {
  const MonitoringDashboardScreen({super.key});

  static const List<String> _assignableRoles = [
    'student',
    'teacher',
    'parent',
    'counselor',
    'admin',
  ];

  Stream<QuerySnapshot<Map<String, dynamic>>> get usersStream {
    return FirebaseFirestore.instance.collection('users').snapshots();
  }

  Future<void> _changeUserRole(
    BuildContext context, {
    required String userId,
    required String role,
  }) async {
    final messenger = ScaffoldMessenger.of(context);

    try {
      await FirestoreService.updateUserRole(userId: userId, role: role);
      messenger.showSnackBar(SnackBar(content: Text('Role updated to $role.')));
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('Unable to update role: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: FirestoreService.getCurrentUserRole(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (authSnapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text(
                'Unable to verify access: ${authSnapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        final currentUserRole = authSnapshot.data ?? 'student';
        final allowedRoles = ['teacher', 'counselor', 'parent', 'admin'];
        if (!allowedRoles.contains(currentUserRole)) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Monitoring Dashboard'),
              backgroundColor: Colors.deepOrange,
            ),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'You do not have access to monitoring data. Only counselors, teachers, parents, and admin users can view this screen.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.black87),
                ),
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Monitoring Dashboard'),
            backgroundColor: Colors.deepOrange,
          ),
          body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: usersStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Unable to load users: ${snapshot.error}',
                    style: const TextStyle(color: Colors.red),
                  ),
                );
              }

              final userDocs = [...snapshot.data?.docs ?? []];
              userDocs.sort((a, b) {
                final aData = a.data();
                final bData = b.data();
                final aName =
                    aData['displayName'] as String? ??
                    aData['email'] as String? ??
                    '';
                final bName =
                    bData['displayName'] as String? ??
                    bData['email'] as String? ??
                    '';

                return aName.toLowerCase().compareTo(bName.toLowerCase());
              });
              if (userDocs.isEmpty) {
                return const Center(child: Text('No user profiles found yet.'));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: userDocs.length,
                itemBuilder: (context, index) {
                  final userDoc = userDocs[index];
                  final userData = userDoc.data();
                  final userRole = userData['role'] as String? ?? 'student';
                  final displayName =
                      userData['displayName'] as String? ??
                      userData['email'] as String? ??
                      'Unknown user';
                  final email = userData['email'] as String? ?? 'No email';

                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.person_outline,
                              color: Colors.deepOrange,
                            ),
                            title: Text(displayName),
                            subtitle: Text(
                              '$email - ${userRole.toUpperCase()}',
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => UserMonitoringScreen(
                                    userId: userDoc.id,
                                    displayName: displayName,
                                  ),
                                ),
                              );
                            },
                          ),
                          if (currentUserRole == 'admin') ...[
                            const Divider(),
                            DropdownButtonFormField<String>(
                              initialValue: _assignableRoles.contains(userRole)
                                  ? userRole
                                  : 'student',
                              decoration: const InputDecoration(
                                labelText: 'Admin role assignment',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.admin_panel_settings),
                              ),
                              items: _assignableRoles
                                  .map(
                                    (role) => DropdownMenuItem(
                                      value: role,
                                      child: Text(role.toUpperCase()),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value == null || value == userRole) return;
                                _changeUserRole(
                                  context,
                                  userId: userDoc.id,
                                  role: value,
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

class UserMonitoringScreen extends StatelessWidget {
  final String userId;
  final String displayName;

  const UserMonitoringScreen({
    super.key,
    required this.userId,
    required this.displayName,
  });

  static const List<String> _reviewStatuses = [
    'New',
    'Reviewed',
    'Contacted',
    'Resolved',
  ];

  Color _riskColor(String level) {
    switch (level) {
      case 'Critical':
        return Colors.red.shade700;
      case 'High':
        return Colors.deepOrange;
      case 'Moderate':
        return Colors.orange.shade700;
      default:
        return Colors.green;
    }
  }

  EmotionRiskAssessment _assessmentFor(Map<String, dynamic> data) {
    final fallback = EmotionAIService.assess(
      data['reflection'] as String? ?? '',
      mood: data['mood'] as String?,
    );

    return EmotionRiskAssessment(
      score: data['riskScore'] as int? ?? fallback.score,
      level: data['riskLevel'] as String? ?? fallback.level,
      confidence: data['riskConfidence'] as String? ?? fallback.confidence,
      summary: data['riskSummary'] as String? ?? fallback.summary,
      recommendation:
          data['riskRecommendation'] as String? ?? fallback.recommendation,
      matchedSignals:
          (data['riskSignals'] as List<dynamic>?)?.cast<String>() ??
          fallback.matchedSignals,
      protectiveSignals:
          (data['protectiveSignals'] as List<dynamic>?)?.cast<String>() ??
          fallback.protectiveSignals,
      requiresImmediateSupport:
          data['requiresImmediateSupport'] as bool? ??
          fallback.requiresImmediateSupport,
    );
  }

  int _riskRank(String level) {
    switch (level) {
      case 'Critical':
        return 0;
      case 'High':
        return 1;
      case 'Moderate':
        return 2;
      default:
        return 3;
    }
  }

  int _statusRank(String status) {
    switch (status) {
      case 'New':
        return 0;
      case 'Reviewed':
        return 1;
      case 'Contacted':
        return 2;
      default:
        return 3;
    }
  }

  int _attentionCount(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> entries,
  ) {
    return entries.where((entry) {
      final assessment = _assessmentFor(entry.data());
      final status = entry.data()['reviewStatus'] as String? ?? 'New';

      return ['Critical', 'High', 'Moderate'].contains(assessment.level) &&
          status != 'Resolved';
    }).length;
  }

  Future<void> _updateReviewStatus(
    BuildContext context, {
    required String reflectionId,
    required String status,
  }) async {
    final messenger = ScaffoldMessenger.of(context);

    try {
      await FirestoreService.updateReflectionReviewStatus(
        userId: userId,
        reflectionId: reflectionId,
        status: status,
      );
      messenger.showSnackBar(SnackBar(content: Text('Marked as $status.')));
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('Unable to update review status: $error')),
      );
    }
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> get entriesStream {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('reflections')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(displayName),
        backgroundColor: Colors.deepOrange,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: entriesStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Unable to load entries: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          final entries = <QueryDocumentSnapshot<Map<String, dynamic>>>[
            ...snapshot.data?.docs ?? [],
          ];
          if (entries.isEmpty) {
            return const Center(
              child: Text('No monitoring entries found for this user.'),
            );
          }

          final attentionCount = _attentionCount(entries);
          entries.sort((a, b) {
            final aData = a.data();
            final bData = b.data();
            final aAssessment = _assessmentFor(aData);
            final bAssessment = _assessmentFor(bData);
            final aStatus = aData['reviewStatus'] as String? ?? 'New';
            final bStatus = bData['reviewStatus'] as String? ?? 'New';
            final statusCompare = _statusRank(
              aStatus,
            ).compareTo(_statusRank(bStatus));

            if (statusCompare != 0) return statusCompare;

            final riskCompare = _riskRank(
              aAssessment.level,
            ).compareTo(_riskRank(bAssessment.level));

            if (riskCompare != 0) return riskCompare;

            final aTimestamp = aData['timestamp'] as Timestamp?;
            final bTimestamp = bData['timestamp'] as Timestamp?;

            return (bTimestamp?.millisecondsSinceEpoch ?? 0).compareTo(
              aTimestamp?.millisecondsSinceEpoch ?? 0,
            );
          });

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: entries.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Card(
                  color: attentionCount > 0
                      ? Colors.orange.shade50
                      : Colors.green.shade50,
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          attentionCount > 0
                              ? Icons.priority_high
                              : Icons.check_circle,
                          color: attentionCount > 0
                              ? Colors.orange.shade800
                              : Colors.green,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            attentionCount > 0
                                ? '$attentionCount reflection${attentionCount == 1 ? '' : 's'} need closer review.'
                                : 'No elevated risk signals found in current reflections.',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final entryDoc = entries[index - 1];
              final entry = entryDoc.data();
              final mood = entry['mood'] as String? ?? 'Unknown mood';
              final reflection =
                  entry['reflection'] as String? ?? 'No reflection text';
              final assessment = _assessmentFor(entry);
              final riskColor = _riskColor(assessment.level);
              final reviewStatus = entry['reviewStatus'] as String? ?? 'New';
              final timestamp = entry['timestamp'] as Timestamp?;
              final dateText = timestamp != null
                  ? DateTime.fromMillisecondsSinceEpoch(
                      timestamp.millisecondsSinceEpoch,
                    ).toLocal().toString()
                  : 'No timestamp';

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              mood,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Chip(
                            label: Text(
                              '${assessment.level} ${assessment.score}/100',
                              style: TextStyle(
                                color: riskColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            backgroundColor: riskColor.withAlpha(24),
                            side: BorderSide(color: riskColor.withAlpha(120)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: _reviewStatuses.contains(reviewStatus)
                            ? reviewStatus
                            : 'New',
                        decoration: const InputDecoration(
                          labelText: 'Follow-up status',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.fact_check),
                        ),
                        items: _reviewStatuses
                            .map(
                              (status) => DropdownMenuItem(
                                value: status,
                                child: Text(status),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value == null || value == reviewStatus) return;
                          _updateReviewStatus(
                            context,
                            reflectionId: entryDoc.id,
                            status: value,
                          );
                        },
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Confidence: ${assessment.confidence}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                          Text(
                            dateText,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(reflection, style: const TextStyle(fontSize: 15)),
                      if (assessment.matchedSignals.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          assessment.summary,
                          style: TextStyle(
                            color: riskColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (assessment.level != 'Low') ...[
                        const SizedBox(height: 8),
                        Text(
                          assessment.recommendation,
                          style: const TextStyle(fontSize: 13, height: 1.35),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
