import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';

class TrendsScreen extends StatefulWidget {
  const TrendsScreen({super.key});

  @override
  State<TrendsScreen> createState() => _TrendsScreenState();
}

class _TrendsScreenState extends State<TrendsScreen> {
  List<FlSpot> moodSpots = [];

  Future<void> loadMoodData() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('affective_awareness')
        .orderBy('timestamp')
        .get();

    List<FlSpot> spots = [];

    for (int i = 0; i < snapshot.docs.length; i++) {
      final data = snapshot.docs[i];

      double mood = 5;

      if (data['mood'] == 'Happy') {
        mood = 9;
      } else if (data['mood'] == 'Calm') {
        mood = 7;
      } else if (data['mood'] == 'Sad') {
        mood = 3;
      } else if (data['mood'] == 'Angry') {
        mood = 2;
      }

      spots.add(
        FlSpot(i.toDouble(), mood),
      );
    }

    setState(() {
      moodSpots = spots;
    });
  }

  @override
  void initState() {
    super.initState();
    loadMoodData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Emotional Trends"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: moodSpots.isEmpty
            ? const Center(
                child: Text(
                  "No emotional data available yet.",
                ),
              )
            : Column(
                children: [
                  const Text(
                    "Mood Trend Analytics",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 30),

                  SizedBox(
                    height: 300,
                    child: LineChart(
                      LineChartData(
                        gridData: FlGridData(show: true),
                        borderData: FlBorderData(show: true),
                        titlesData: FlTitlesData(show: true),
                        lineBarsData: [
                          LineChartBarData(
                            spots: moodSpots,
                            isCurved: true,
                            barWidth: 4,
                            dotData: FlDotData(show: true),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    "This graph visualizes emotional trends and mood recovery patterns across your ALIBATA journey.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
      ),
    );
  }
}