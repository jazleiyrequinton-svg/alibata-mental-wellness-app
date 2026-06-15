import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/focus_banner.dart';

class TrustScreen extends StatefulWidget {
  const TrustScreen({super.key});

  @override
  State<TrustScreen> createState() => _TrustScreenState();
}

class _TrustScreenState extends State<TrustScreen> {
  double trustLevel = 5;

  final reflectionController = TextEditingController();

  Future<void> saveTrustData() async {
    await FirebaseFirestore.instance.collection('trust').add({
      'trust_level': trustLevel,
      'reflection': reflectionController.text,
      'timestamp': Timestamp.now(),
    });

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Trust reflection saved")));
    }

    reflectionController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Trust")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Trust Assessment",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            const FocusBanner(
              text:
                  "Build trust with honest words, clear boundaries, and safe sharing.",
              color: Colors.teal,
              icon: Icons.handshake,
            ),

            const SizedBox(height: 20),

            Text(
              "Trust Level: ${trustLevel.toInt()}",
              style: const TextStyle(fontSize: 18),
            ),

            Slider(
              value: trustLevel,
              min: 1,
              max: 10,
              divisions: 9,
              label: trustLevel.toInt().toString(),
              onChanged: (value) {
                setState(() {
                  trustLevel = value;
                });
              },
            ),

            const SizedBox(height: 20),

            const Text(
              "Trust-Building Strategies",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            strategyCard("Practice honest communication", Icons.chat),

            strategyCard("Set healthy boundaries", Icons.security),

            strategyCard(
              "Reflect before reacting emotionally",
              Icons.self_improvement,
            ),

            strategyCard(
              "Strengthen reliability and consistency",
              Icons.favorite,
            ),

            strategyCard(
              "Decide what information is safe to share and what should stay private",
              Icons.privacy_tip,
            ),

            const SizedBox(height: 25),

            TextField(
              controller: reflectionController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText:
                    "Describe the situation, what trust means here, and one boundary or communication step you can use.",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveTrustData,
                child: const Text("Save Reflection"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget strategyCard(String text, IconData icon) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Colors.deepPurple),
        title: Text(text),
      ),
    );
  }
}
