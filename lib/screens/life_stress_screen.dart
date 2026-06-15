import 'package:flutter/material.dart';

class LifeStressScreen extends StatefulWidget {
  const LifeStressScreen({super.key});

  @override
  State<LifeStressScreen> createState() => _LifeStressScreenState();
}

class _LifeStressScreenState extends State<LifeStressScreen> {
  double stressLevel = 5;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Life-Stress Regulation'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: ListView(
          children: [
            const Text(
              'Stress Level',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            Slider(
              value: stressLevel,
              min: 0,
              max: 10,
              divisions: 10,
              label: stressLevel.toInt().toString(),

              onChanged: (value) {
                setState(() {
                  stressLevel = value;
                });
              },
            ),

            Text(
              'Current Stress Level: ${stressLevel.toInt()}',
              style: const TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 30),

            const Card(
              child: ListTile(
                leading: Icon(Icons.air),
                title: Text('Breathing Exercise'),
                subtitle: Text('Take 5 deep breaths slowly'),
              ),
            ),

            const Card(
              child: ListTile(
                leading: Icon(Icons.spa),
                title: Text('Grounding Technique'),
                subtitle: Text('Name 5 things you can see'),
              ),
            ),

            const Card(
              child: ListTile(
                leading: Icon(Icons.music_note),
                title: Text('Relaxation'),
                subtitle: Text('Listen to calming sounds'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}