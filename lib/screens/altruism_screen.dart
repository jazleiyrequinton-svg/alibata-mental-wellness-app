import 'package:flutter/material.dart';

import '../widgets/focus_banner.dart';

class AltruismScreen extends StatefulWidget {
  const AltruismScreen({super.key});

  @override
  State<AltruismScreen> createState() => _AltruismScreenState();
}

class _AltruismScreenState extends State<AltruismScreen> {
  final TextEditingController reflectionController = TextEditingController();

  String selectedActivity = 'Helping Family';

  String selectedImpact = 'Positive';

  List<String> reflections = [];

  final List<String> activityOptions = [
    'Helping Family',
    'Helping Friends',
    'Volunteer Work',
    'Community Service',
    'Peer Support',
  ];

  final List<String> impactOptions = [
    'Positive',
    'Meaningful',
    'Neutral',
    'Emotionally Difficult',
  ];

  void saveReflection() {
    if (reflectionController.text.isNotEmpty) {
      setState(() {
        reflections.add(
          '$selectedActivity - $selectedImpact\n${reflectionController.text}',
        );

        reflectionController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Altruism reflection saved!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Altruism')),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            /// HEADER
            Container(
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.red.shade100,

                borderRadius: BorderRadius.circular(20),
              ),

              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    'Altruism Module',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),

                  SizedBox(height: 10),

                  Text(
                    'Develop compassion, service, and prosocial behavior through reflective counseling.',
                  ),

                  SizedBox(height: 12),

                  FocusBanner(
                    text:
                        'Turn kindness into action, then reflect on its ripple.',
                    color: Colors.green,
                    icon: Icons.volunteer_activism,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            /// ACTIVITY TYPE
            const Text(
              'Altruistic Activity',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              initialValue: selectedActivity,

              items: activityOptions.map((item) {
                return DropdownMenuItem(value: item, child: Text(item));
              }).toList(),

              onChanged: (value) {
                setState(() {
                  selectedActivity = value!;
                });
              },

              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 25),

            /// IMPACT
            const Text(
              'Emotional Impact',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              initialValue: selectedImpact,

              items: impactOptions.map((item) {
                return DropdownMenuItem(value: item, child: Text(item));
              }).toList(),

              onChanged: (value) {
                setState(() {
                  selectedImpact = value!;
                });
              },

              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 25),

            /// REFLECTION
            const Text(
              'Service Reflection',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: reflectionController,

              maxLines: 5,

              decoration: InputDecoration(
                hintText:
                    'What help did you give, how did it affect others, and what creative service action can you try next?',

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// SAVE BUTTON
            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                onPressed: saveReflection,

                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),

                child: const Text('Save Reflection'),
              ),
            ),

            const SizedBox(height: 30),

            /// SAVED DATA
            const Text(
              'Saved Altruism Reflections',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            reflections.isEmpty
                ? const Text('No reflections yet.')
                : ListView.builder(
                    shrinkWrap: true,

                    physics: const NeverScrollableScrollPhysics(),

                    itemCount: reflections.length,

                    itemBuilder: (context, index) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),

                        child: Padding(
                          padding: const EdgeInsets.all(14),

                          child: Text(reflections[index]),
                        ),
                      );
                    },
                  ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
