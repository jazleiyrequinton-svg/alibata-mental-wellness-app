import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EmotionalTimelineScreen extends StatelessWidget {
  const EmotionalTimelineScreen({super.key});

  double _moodValue(String mood) {
    switch (mood) {
      case 'Happy':
        return 5;
      case 'Calm':
        return 4;
      case 'Neutral':
        return 3;
      case 'Tired':
        return 2.5;
      case 'Sad':
        return 2;
      case 'Anxious':
        return 1.5;
      case 'Angry':
        return 1;
      default:
        return 3;
    }
  }

  String _moodLabel(double value) {
    if (value >= 4.75) return 'Happy';
    if (value >= 3.75) return 'Calm';
    if (value >= 2.75) return 'Neutral';
    if (value >= 2.25) return 'Tired';
    if (value >= 1.75) return 'Sad';
    if (value >= 1.25) return 'Anxious';
    return 'Angry';
  }

  Color _moodColor(String mood) {
    switch (mood) {
      case 'Happy':
        return Colors.green;
      case 'Calm':
        return Colors.teal;
      case 'Sad':
        return Colors.orange;
      case 'Anxious':
        return Colors.blue;
      case 'Angry':
        return Colors.red;
      case 'Tired':
        return Colors.blueGrey;
      default:
        return Colors.deepPurple;
    }
  }

  DateTime? _dateFrom(Map<String, dynamic> data) {
    final timestamp = data['timestamp'];

    if (timestamp is Timestamp) {
      return timestamp.toDate();
    }

    return null;
  }

  String _shortDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('MMM d').format(date);
  }

  String _fullDate(DateTime? date) {
    if (date == null) return 'Saving time...';
    return DateFormat('MMM d, yyyy - h:mm a').format(date);
  }

  String _trendSummary(List<FlSpot> spots) {
    if (spots.length == 1) {
      return 'This is your first saved reflection. Add more entries to reveal your emotional movement over time.';
    }

    final first = spots.first.y;
    final last = spots.last.y;
    final change = last - first;

    if (change >= 1) {
      return 'Your latest mood is higher than your earlier entries. Notice what helped and repeat that support.';
    }

    if (change <= -1) {
      return 'Your latest mood is lower than your earlier entries. This is a good time to slow down and choose support early.';
    }

    return 'Your mood has stayed fairly steady. Keep tracking so small changes become easier to notice.';
  }

  List<FlSpot> _spotsFrom(List<QueryDocumentSnapshot> docs) {
    return List.generate(docs.length, (index) {
      final data = docs[index].data() as Map<String, dynamic>;
      return FlSpot(
        index.toDouble(),
        _moodValue(data['mood'] as String? ?? ''),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Emotional Timeline'),
          backgroundColor: Colors.deepPurple,
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Please sign in to view your emotional timeline.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emotional Timeline'),
        backgroundColor: Colors.deepPurple,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('reflections')
            .orderBy('timestamp', descending: false)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const _TimelineEmptyState(
              icon: Icons.cloud_off,
              title: 'Timeline cannot load yet',
              message: 'Please check your connection and try again.',
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const _TimelineEmptyState(
              icon: Icons.timeline,
              title: 'No emotional records yet',
              message:
                  'Save reflections in Affective Awareness. Your timeline will show how your mood changes across entries.',
            );
          }

          final spots = _spotsFrom(docs);
          final latest = docs.last.data() as Map<String, dynamic>;
          final latestMood = latest['mood'] as String? ?? 'Unknown';
          final latestDate = _dateFrom(latest);

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Mood movement over time',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Each point is one saved reflection. Higher points mean lighter or steadier emotions.',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 15),
              ),
              const SizedBox(height: 18),
              _LatestMoodPanel(
                mood: latestMood,
                date: _fullDate(latestDate),
                color: _moodColor(latestMood),
                summary: _trendSummary(spots),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 330,
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 18, 18, 10),
                    child: LineChart(
                      LineChartData(
                        minX: 0,
                        maxX: (spots.length - 1).toDouble(),
                        minY: 1,
                        maxY: 5,
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: 1,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: Colors.grey.shade200,
                            strokeWidth: 1,
                          ),
                        ),
                        borderData: FlBorderData(
                          show: true,
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 72,
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                if (value < 1 || value > 5) {
                                  return const SizedBox.shrink();
                                }

                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: Text(
                                    _moodLabel(value),
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                );
                              },
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 42,
                              interval: spots.length > 5 ? 2 : 1,
                              getTitlesWidget: (value, meta) {
                                final index = value.round();

                                if (index < 0 ||
                                    index >= docs.length ||
                                    value != index.toDouble()) {
                                  return const SizedBox.shrink();
                                }

                                final data =
                                    docs[index].data() as Map<String, dynamic>;

                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    _shortDate(_dateFrom(data)),
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        lineTouchData: LineTouchData(
                          touchTooltipData: LineTouchTooltipData(
                            getTooltipItems: (items) {
                              return items.map((item) {
                                final index = item.x.round();
                                final data =
                                    docs[index].data() as Map<String, dynamic>;
                                final mood = data['mood'] as String? ?? '';
                                return LineTooltipItem(
                                  '$mood\n${_shortDate(_dateFrom(data))}',
                                  const TextStyle(color: Colors.white),
                                );
                              }).toList();
                            },
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            preventCurveOverShooting: true,
                            barWidth: 4,
                            color: Colors.deepPurple,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) {
                                final data =
                                    docs[index].data() as Map<String, dynamic>;
                                final mood = data['mood'] as String? ?? '';

                                return FlDotCirclePainter(
                                  radius: 5,
                                  color: _moodColor(mood),
                                  strokeWidth: 2,
                                  strokeColor: Colors.white,
                                );
                              },
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              color: Colors.deepPurple.withAlpha(25),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Recent entries',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...docs.reversed.take(5).map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final mood = data['mood'] as String? ?? 'Unknown';
                final reflection = data['reflection'] as String? ?? '';

                return _TimelineEntry(
                  mood: mood,
                  date: _fullDate(_dateFrom(data)),
                  reflection: reflection,
                  color: _moodColor(mood),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _LatestMoodPanel extends StatelessWidget {
  const _LatestMoodPanel({
    required this.mood,
    required this.date,
    required this.color,
    required this.summary,
  });

  final String mood;
  final String date;
  final Color color;
  final String summary;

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
                CircleAvatar(
                  backgroundColor: color.withAlpha(35),
                  child: Icon(Icons.circle, color: color, size: 16),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Latest mood: $mood',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(date, style: TextStyle(color: Colors.grey.shade700)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(summary, style: const TextStyle(height: 1.45)),
          ],
        ),
      ),
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({
    required this.mood,
    required this.date,
    required this.reflection,
    required this.color,
  });

  final String mood;
  final String date;
  final String reflection;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 12,
              height: 12,
              margin: const EdgeInsets.only(top: 5),
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mood,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    date,
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                  ),
                  if (reflection.trim().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      reflection,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(height: 1.35),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineEmptyState extends StatelessWidget {
  const _TimelineEmptyState({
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
