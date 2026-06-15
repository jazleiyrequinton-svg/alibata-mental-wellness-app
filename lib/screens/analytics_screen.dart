import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  Future<int> getCollectionCount(String collection) async {
    final snapshot =
        await FirebaseFirestore.instance.collection(collection).get();

    return snapshot.docs.length;
  }

  Future<Map<String, int>> loadAnalytics() async {
    return {
      "Affective Awareness":
          await getCollectionCount('affective_awareness'),

      "Life-Stress Regulation":
          await getCollectionCount('life_stress_regulation'),

      "Inner Integrity":
          await getCollectionCount('inner_integrity'),

      "Belonging":
          await getCollectionCount('belonging'),

      "Altruism":
          await getCollectionCount('altruism'),

      "Trust":
          await getCollectionCount('trust'),

      "Adaptive Resilience":
          await getCollectionCount('adaptive_resilience'),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("ALIBATA Analytics"),
      ),
      body: FutureBuilder<Map<String, int>>(
        future: loadAnalytics(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final data = snapshot.data!;

          int total = data.values.fold(0, (a, b) => a + b);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "Overall ALIBATA Score",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        "$total",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  "Pillar Statistics",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                ...data.entries.map(
                  (entry) => analyticsCard(
                    entry.key,
                    entry.value,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget analyticsCard(String title, int value) {
    return Card(
      child: ListTile(
        leading: const Icon(
          Icons.analytics,
          color: Colors.deepPurple,
        ),
        title: Text(title),
        trailing: Text(
          value.toString(),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
    );
  }
}