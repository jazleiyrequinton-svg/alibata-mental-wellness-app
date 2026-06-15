import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../widgets/focus_banner.dart';

class LifeStressRegulationScreen extends StatefulWidget {
  const LifeStressRegulationScreen({super.key});

  @override
  State<LifeStressRegulationScreen> createState() =>
      _LifeStressRegulationScreenState();
}

class _LifeStressRegulationScreenState
    extends State<LifeStressRegulationScreen> {
  double stressLevel = 5;

  String selectedStrategy = 'Deep Breathing';

  final reflectionController = TextEditingController();

  bool isSaving = false;

  final strategies = [
    'Deep Breathing',
    'Meditation',
    'Time Management',
    'Physical Exercise',
    'Social Support',
    'Positive Reframing',
    'Mindfulness',
  ];

  Future<void> saveStressEntry() async {
    setState(() {
      isSaving = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;

      await FirebaseFirestore.instance
          .collection('life_stress_regulation')
          .add({
            'userId': user?.uid,
            'email': user?.email,
            'stressLevel': stressLevel,
            'strategy': selectedStrategy,
            'reflection': reflectionController.text,
            'timestamp': Timestamp.now(),
          });

      reflectionController.clear();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stress intervention saved')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }

    setState(() {
      isSaving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(title: const Text('Life-Stress Regulation')),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            /// STRESS ASSESSMENT
            Container(
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius: BorderRadius.circular(20),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const Text(
                    'Stress Assessment',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  const FocusBanner(
                    text:
                        'Read your stress, pick a coping tool, plan one doable move.',
                    color: Colors.blue,
                    icon: Icons.self_improvement,
                  ),

                  const SizedBox(height: 20),

                  Text(
                    'Stress Level: ${stressLevel.toInt()}',
                    style: const TextStyle(fontSize: 16),
                  ),

                  Slider(
                    value: stressLevel,
                    min: 1,
                    max: 10,
                    divisions: 9,

                    label: stressLevel.toInt().toString(),

                    onChanged: (value) {
                      setState(() {
                        stressLevel = value;
                      });
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// COPING STRATEGY
            Container(
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius: BorderRadius.circular(20),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const Text(
                    'Coping Strategy',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 20),

                  DropdownButtonFormField<String>(
                    initialValue: selectedStrategy,

                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),

                    items: strategies.map((strategy) {
                      return DropdownMenuItem(
                        value: strategy,
                        child: Text(strategy),
                      );
                    }).toList(),

                    onChanged: (value) {
                      setState(() {
                        selectedStrategy = value!;
                      });
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// REFLECTION
            Container(
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius: BorderRadius.circular(20),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const Text(
                    'Stress Reflection',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 20),

                  TextField(
                    controller: reflectionController,

                    maxLines: 6,

                    decoration: const InputDecoration(
                      hintText:
                          'What caused the stress, what choices do you have, and which coping step will you try first?',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 55,

                    child: ElevatedButton(
                      onPressed: isSaving ? null : saveStressEntry,

                      child: isSaving
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Save Intervention'),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            /// ANALYTICS
            Container(
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius: BorderRadius.circular(20),
              ),

              child: Column(
                children: [
                  const Text(
                    'Stress Analytics',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,

                    children: [
                      analyticsCard(
                        'Entries',
                        '12',
                        Icons.edit_note,
                        Colors.blue,
                      ),

                      analyticsCard(
                        'Stress Avg',
                        '6.2',
                        Icons.bar_chart,
                        Colors.orange,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget analyticsCard(String title, String value, IconData icon, Color color) {
    return Container(
      width: 130,
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: color.withAlpha((0.1 * 255).round()),

        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        children: [
          Icon(icon, color: color, size: 30),

          const SizedBox(height: 10),

          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 5),

          Text(title, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
