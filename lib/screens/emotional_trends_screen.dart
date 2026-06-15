import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class EmotionalTrendsScreen extends StatelessWidget {
  const EmotionalTrendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Emotional Trends",
        ),
        backgroundColor: Colors.pink,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const Text(
              "Emotional Analytics",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            Container(
              height: 250,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black
                        .withAlpha((0.1 * 255).round()),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                  ),

                  titlesData: FlTitlesData(
                    bottomTitles:
                        AxisTitles(
                      sideTitles:
                          SideTitles(
                        showTitles: true,
                        getTitlesWidget:
                            (value, meta) {
                          switch (
                              value.toInt()) {
                            case 0:
                              return const Text(
                                  "Mon");
                            case 1:
                              return const Text(
                                  "Tue");
                            case 2:
                              return const Text(
                                  "Wed");
                            case 3:
                              return const Text(
                                  "Thu");
                            case 4:
                              return const Text(
                                  "Fri");
                            case 5:
                              return const Text(
                                  "Sat");
                            case 6:
                              return const Text(
                                  "Sun");
                          }

                          return const Text("");
                        },
                      ),
                    ),
                  ),

                  borderData: FlBorderData(
                    show: false,
                  ),

                  lineBarsData: [
                    LineChartBarData(
                      spots: [
                        FlSpot(0, 3),
                        FlSpot(1, 4),
                        FlSpot(2, 2),
                        FlSpot(3, 5),
                        FlSpot(4, 4),
                        FlSpot(5, 6),
                        FlSpot(6, 5),
                      ],

                      isCurved: true,

                      barWidth: 4,

                      dotData: FlDotData(
                        show: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "Weekly Wellness Summary",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.sentiment_satisfied,
                  color: Colors.green,
                ),
                title:
                    const Text("Positive Mood"),
                subtitle: const Text(
                    "Improved emotional state"),
                trailing:
                    const Text("82%"),
              ),
            ),

            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.psychology,
                  color: Colors.orange,
                ),
                title:
                    const Text("Stress Level"),
                subtitle:
                    const Text("Moderate"),
                trailing:
                    const Text("45%"),
              ),
            ),

            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.self_improvement,
                  color: Colors.blue,
                ),
                title:
                    const Text("Resilience"),
                subtitle: const Text(
                    "Emotionally adaptive"),
                trailing:
                    const Text("76%"),
              ),
            ),

            const SizedBox(height: 25),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.pink.shade100,
                borderRadius:
                    BorderRadius.circular(20),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.analytics,
                    size: 60,
                    color: Colors.pink,
                  ),

                  SizedBox(height: 15),

                  Text(
                    "AI analysis suggests improved emotional stability this week.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                    ),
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