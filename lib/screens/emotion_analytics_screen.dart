import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/emotion_ai_service.dart';
import '../services/firestore_service.dart';

class EmotionAnalyticsScreen extends StatelessWidget {
  const EmotionAnalyticsScreen({super.key});

  double _moodScore(String mood) {
    switch (mood) {
      case 'Happy':
        return 88;
      case 'Calm':
        return 78;
      case 'Neutral':
        return 64;
      case 'Tired':
        return 52;
      case 'Sad':
        return 42;
      case 'Anxious':
        return 34;
      case 'Angry':
        return 28;
      default:
        return 60;
    }
  }

  Color _scoreColor(double score) {
    if (score >= 75) return Colors.green;
    if (score >= 55) return Colors.amber.shade700;
    if (score >= 40) return Colors.orange;
    return Colors.red;
  }

  String _scoreLabel(double score) {
    if (score >= 75) return 'Steady';
    if (score >= 55) return 'Watchful';
    if (score >= 40) return 'Needs care';
    return 'High attention';
  }

  String _dominantMood(List<QueryDocumentSnapshot> docs) {
    final counts = <String, int>{};

    for (final doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final mood = data['mood'] as String? ?? 'Unknown';
      counts[mood] = (counts[mood] ?? 0) + 1;
    }

    if (counts.isEmpty) return 'No pattern yet';

    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.first.key;
  }

  String _supportStep(String mood, double score, int riskScore) {
    if (riskScore >= 40 || score < 40) {
      return 'Reach out to a trusted person or counselor today, then do one grounding activity before making big decisions.';
    }

    if (mood == 'Anxious') {
      return 'Use a short breathing exercise, write the main worry, and choose one small action you can control.';
    }

    if (mood == 'Angry') {
      return 'Pause before responding, name the trigger, and return to the conversation when your body feels calmer.';
    }

    if (mood == 'Sad' || mood == 'Tired') {
      return 'Prioritize rest, hydration, and one gentle connection with someone safe.';
    }

    return 'Keep logging reflections so ALIBATA can show what supports your emotional stability over time.';
  }

  DateTime? _timestampOf(QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final timestamp = data['timestamp'];

    if (timestamp is Timestamp) {
      return timestamp.toDate();
    }

    return null;
  }

  String _relativeDate(DateTime? date) {
    if (date == null) return 'Date pending';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final entryDay = DateTime(date.year, date.month, date.day);
    final difference = today.difference(entryDay).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Yesterday';
    return '$difference days ago';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emotion Analytics'),
        backgroundColor: Colors.deepPurple,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirestoreService.getReflections(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _EmptyState(
              icon: Icons.cloud_off,
              title: 'Analytics cannot load yet',
              message:
                  'Please check your connection and try opening Emotion Analytics again.',
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final reflections = snapshot.data!.docs;

          if (reflections.isEmpty) {
            return const _EmptyState(
              icon: Icons.insights,
              title: 'No reflections to analyze yet',
              message:
                  'Save a mood and reflection in Affective Awareness. This page will then summarize your emotional pattern and suggest a next step.',
            );
          }

          final recent = reflections.take(7).toList();
          final latest = recent.first.data() as Map<String, dynamic>;
          final latestMood = latest['mood'] as String? ?? 'Unknown';
          final latestReflection = latest['reflection'] as String? ?? '';
          final averageScore =
              recent
                  .map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return _moodScore(data['mood'] as String? ?? '');
                  })
                  .fold<double>(0, (total, score) => total + score) /
              recent.length;
          final dominantMood = _dominantMood(recent);
          final attentionEntries = recent.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return _moodScore(data['mood'] as String? ?? '') < 45;
          }).length;
          final aiInsight = EmotionAIService.analyzeEmotion(latestReflection);
          final riskScore = aiInsight['riskScore'] as int? ?? 0;
          final levelColor = _scoreColor(averageScore);
          final latestDate = _timestampOf(recent.first);

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Your recent emotional pattern',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Based on your latest ${recent.length} reflection${recent.length == 1 ? '' : 's'}.',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 15),
              ),
              const SizedBox(height: 20),
              _ScoreCard(
                score: averageScore,
                label: _scoreLabel(averageScore),
                color: levelColor,
                latestMood: latestMood,
                latestDate: _relativeDate(latestDate),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.repeat,
                      title: 'Common mood',
                      value: dominantMood,
                      color: Colors.indigo,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.priority_high,
                      title: 'Needs care',
                      value:
                          '$attentionEntries entry${attentionEntries == 1 ? '' : 'ies'}',
                      color: attentionEntries > 0
                          ? Colors.orange
                          : Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _InsightCard(
                title: 'What this means',
                icon: Icons.psychology,
                color: Colors.deepPurple,
                children: [
                  Text(
                    'Your recent records suggest a ${_scoreLabel(averageScore).toLowerCase()} emotional state. The latest reflection is marked as $latestMood, and text signals are ${aiInsight['level'].toString().toLowerCase()} concern.',
                    style: const TextStyle(fontSize: 15, height: 1.45),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _InsightCard(
                title: 'Recommended next step',
                icon: Icons.volunteer_activism,
                color: levelColor,
                children: [
                  Text(
                    _supportStep(latestMood, averageScore, riskScore),
                    style: const TextStyle(fontSize: 15, height: 1.45),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _InsightCard(
                title: 'Latest reflection',
                icon: Icons.article,
                color: Colors.blueGrey,
                children: [
                  Text(
                    latestReflection.trim().isEmpty
                        ? 'No written reflection was added for this mood entry.'
                        : latestReflection,
                    style: const TextStyle(fontSize: 15, height: 1.45),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({
    required this.score,
    required this.label,
    required this.color,
    required this.latestMood,
    required this.latestDate,
  });

  final double score;
  final String label;
  final Color color;
  final String latestMood;
  final String latestDate;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            SizedBox(
              height: 94,
              width: 94,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: score / 100,
                    strokeWidth: 9,
                    color: color,
                    backgroundColor: Colors.grey.shade200,
                  ),
                  Center(
                    child: Text(
                      '${score.round()}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Latest mood: $latestMood',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    latestDate,
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.children,
  });

  final String title;
  final IconData icon;
  final Color color;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 54, color: Colors.deepPurple),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
