import 'package:flutter/material.dart';

import '../widgets/focus_banner.dart';

class BelongingScreen extends StatefulWidget {
  const BelongingScreen({super.key});

  @override
  State<BelongingScreen> createState() => _BelongingScreenState();
}

class _BelongingScreenState extends State<BelongingScreen> {
  final TextEditingController reflectionController = TextEditingController();

  String selectedConnection = 'Family';

  String selectedSupport = 'Supported';

  List<String> reflections = [];

  final List<String> connectionOptions = [
    'Family',
    'Friends',
    'School',
    'Community',
    'Online Groups',
  ];

  final List<String> supportOptions = [
    'Supported',
    'Neutral',
    'Disconnected',
    'Lonely',
  ];

  void saveReflection() {
    if (reflectionController.text.isNotEmpty) {
      setState(() {
        reflections.add(
          '$selectedConnection - $selectedSupport\n${reflectionController.text}',
        );

        reflectionController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belonging reflection saved!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Belonging')),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            /// HEADER
            Container(
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.purple.shade100,

                borderRadius: BorderRadius.circular(20),
              ),

              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    'Belonging Module',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),

                  SizedBox(height: 10),

                  Text(
                    'Strengthen social connection, support systems, and emotional belonging.',
                  ),

                  SizedBox(height: 12),

                  FocusBanner(
                    text:
                        'Find your circle, name the gap, take one connecting step.',
                    color: Colors.orange,
                    icon: Icons.groups,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            /// CONNECTION TYPE
            const Text(
              'Connection Area',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              initialValue: selectedConnection,

              items: connectionOptions.map((item) {
                return DropdownMenuItem(value: item, child: Text(item));
              }).toList(),

              onChanged: (value) {
                setState(() {
                  selectedConnection = value!;
                });
              },

              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 25),

            /// SUPPORT LEVEL
            const Text(
              'Support Status',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              initialValue: selectedSupport,

              items: supportOptions.map((item) {
                return DropdownMenuItem(value: item, child: Text(item));
              }).toList(),

              onChanged: (value) {
                setState(() {
                  selectedSupport = value!;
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
              'Relationship Reflection',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: reflectionController,

              maxLines: 5,

              decoration: InputDecoration(
                hintText:
                    'Who supports you, what makes connection difficult, and what respectful step can you take next?',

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

            /// SAVED REFLECTIONS
            const Text(
              'Saved Belonging Reflections',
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
          ],
        ),
      ),
    );
  }
}
