import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/focus_banner.dart';

class AdaptiveResilienceScreen extends StatefulWidget {
  const AdaptiveResilienceScreen({super.key});

  @override
  State<AdaptiveResilienceScreen> createState() =>
      _AdaptiveResilienceScreenState();
}

class _AdaptiveResilienceScreenState extends State<AdaptiveResilienceScreen> {
  double resilienceLevel = 5;

  final reflectionController = TextEditingController();

  Future<void> saveResilienceData() async {
    await FirebaseFirestore.instance.collection('adaptive_resilience').add({
      'resilience_level': resilienceLevel,
      'reflection': reflectionController.text,
      'timestamp': Timestamp.now(),
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Resilience reflection saved")),
      );
    }

    reflectionController.clear();
  }

  Widget resilienceCard(String text, IconData icon) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Colors.deepPurple),
        title: Text(text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Adaptive Resilience")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Resilience Assessment",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            const FocusBanner(
              text:
                  "Measure your bounce-back, compare choices, try one brave step.",
              color: Colors.indigo,
              icon: Icons.shield,
            ),

            const SizedBox(height: 20),

            Text(
              "Current Resilience Level: ${resilienceLevel.toInt()}",
              style: const TextStyle(fontSize: 18),
            ),

            Slider(
              value: resilienceLevel,
              min: 1,
              max: 10,
              divisions: 9,
              label: resilienceLevel.toInt().toString(),
              onChanged: (value) {
                setState(() {
                  resilienceLevel = value;
                });
              },
            ),

            const SizedBox(height: 25),

            const Text(
              "Resilience Strategies",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            resilienceCard("Practice emotional flexibility", Icons.psychology),

            resilienceCard("Develop healthy coping habits", Icons.favorite),

            resilienceCard("Build support systems", Icons.groups),

            resilienceCard("Reflect on personal growth", Icons.trending_up),

            resilienceCard("Reframe negative experiences", Icons.autorenew),

            resilienceCard(
              "Compare two possible choices and choose the safer one",
              Icons.rule,
            ),

            const SizedBox(height: 25),

            TextField(
              controller: reflectionController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText:
                    "Describe the challenge, two choices you have, and the coping strategy you will try first.",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveResilienceData,
                child: const Text("Save Reflection"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
