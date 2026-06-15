import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../widgets/focus_banner.dart';

class InnerIntegrityScreen extends StatefulWidget {
  const InnerIntegrityScreen({super.key});

  @override
  State<InnerIntegrityScreen> createState() => _InnerIntegrityScreenState();
}

class _InnerIntegrityScreenState extends State<InnerIntegrityScreen> {
  double integrityLevel = 5;

  String selectedValue = 'Honesty';

  final reflectionController = TextEditingController();

  bool isSaving = false;

  final values = [
    'Honesty',

    'Respect',

    'Responsibility',

    'Compassion',

    'Discipline',

    'Fairness',

    'Authenticity',
  ];

  Future<void> saveIntegrityEntry() async {
    setState(() {
      isSaving = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;

      await FirebaseFirestore.instance.collection('inner_integrity').add({
        'userId': user?.uid,

        'email': user?.email,

        'integrityLevel': integrityLevel,

        'selectedValue': selectedValue,

        'reflection': reflectionController.text,

        'timestamp': Timestamp.now(),
      });

      reflectionController.clear();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Integrity reflection saved')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }

    setState(() {
      isSaving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(title: const Text('Inner Integrity')),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            /// ASSESSMENT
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
                    'Integrity Assessment',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  const FocusBanner(
                    text:
                        'Choose a value, face the choice, act with integrity.',
                    color: Colors.red,
                    icon: Icons.favorite,
                  ),

                  const SizedBox(height: 20),

                  Text(
                    'Integrity Level: ${integrityLevel.toInt()}',
                    style: const TextStyle(fontSize: 16),
                  ),

                  Slider(
                    value: integrityLevel,

                    min: 1,
                    max: 10,
                    divisions: 9,

                    label: integrityLevel.toInt().toString(),

                    onChanged: (value) {
                      setState(() {
                        integrityLevel = value;
                      });
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// VALUES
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
                    'Core Value Focus',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 20),

                  DropdownButtonFormField<String>(
                    initialValue: selectedValue,

                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),

                    items: values.map((value) {
                      return DropdownMenuItem(value: value, child: Text(value));
                    }).toList(),

                    onChanged: (value) {
                      setState(() {
                        selectedValue = value!;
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
                    'Integrity Reflection',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 20),

                  TextField(
                    controller: reflectionController,

                    maxLines: 6,

                    decoration: const InputDecoration(
                      hintText:
                          'Describe a decision you faced, the value involved, and the responsible action you can take.',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 55,

                    child: ElevatedButton(
                      onPressed: isSaving ? null : saveIntegrityEntry,

                      child: isSaving
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Save Reflection'),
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
                    'Integrity Analytics',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,

                    children: [
                      analyticsCard(
                        'Reflections',
                        '15',
                        Icons.edit_note,
                        Colors.green,
                      ),

                      analyticsCard(
                        'Growth',
                        '82%',
                        Icons.trending_up,
                        Colors.blue,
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
