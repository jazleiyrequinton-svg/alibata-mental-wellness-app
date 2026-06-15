import 'package:flutter/material.dart';

import '../services/firestore_service.dart';
import '../widgets/focus_banner.dart';

class AffectiveAwarenessScreen extends StatefulWidget {
  const AffectiveAwarenessScreen({super.key});

  @override
  State<AffectiveAwarenessScreen> createState() =>
      _AffectiveAwarenessScreenState();
}

class _AffectiveAwarenessScreenState extends State<AffectiveAwarenessScreen> {
  String selectedMood = "";

  final TextEditingController reflectionController = TextEditingController();

  Widget moodButton(String emoji, String mood, Color color) {
    final bool isSelected = selectedMood == mood;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedMood = mood;
        });
      },

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),

        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: isSelected ? color : Colors.white,

          borderRadius: BorderRadius.circular(18),

          border: Border.all(color: color, width: 2),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha((0.08 * 255).round()),
              blurRadius: 6,
            ),
          ],
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Text(emoji, style: const TextStyle(fontSize: 34)),

            const SizedBox(height: 6),

            Text(
              mood,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> saveReflection() async {
    if (selectedMood.isEmpty || reflectionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a mood and write a reflection."),
        ),
      );

      return;
    }

    await FirestoreService.saveReflection(
      mood: selectedMood,
      reflection: reflectionController.text,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Reflection saved to cloud!")),
      );
    }

    setState(() {
      selectedMood = "";
    });

    reflectionController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Affective Awareness"),
        backgroundColor: Colors.deepPurple,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              "How are you feeling today?",
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            const FocusBanner(
              text:
                  "Spot the feeling, find the trigger, choose the next kind step.",
              color: Colors.deepPurple,
              icon: Icons.psychology,
            ),

            const SizedBox(height: 25),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.2,

              children: [
                moodButton("😊", "Happy", Colors.green),

                moodButton("😔", "Sad", Colors.orange),

                moodButton("😡", "Angry", Colors.red),

                moodButton("😰", "Anxious", Colors.blue),
              ],
            ),

            const SizedBox(height: 30),

            const Text(
              "Reflection Journal",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: reflectionController,
              maxLines: 5,

              decoration: InputDecoration(
                hintText:
                    "What happened, what did you feel, what choice can you make next, and who can support you if needed?",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton(
                onPressed: saveReflection,

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),

                child: const Text(
                  "Save Reflection",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 35),

            const Text(
              "Reflection History",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            StreamBuilder(
              stream: FirestoreService.getReflections(),

              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final reflections = snapshot.data!.docs;

                if (reflections.isEmpty) {
                  return Container(
                    width: double.infinity,

                    padding: const EdgeInsets.all(20),

                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,

                      borderRadius: BorderRadius.circular(16),
                    ),

                    child: const Text(
                      "No reflections yet.",
                      style: TextStyle(fontSize: 16),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,

                  physics: const NeverScrollableScrollPhysics(),

                  itemCount: reflections.length,

                  itemBuilder: (context, index) {
                    final reflection = reflections[index];

                    return Card(
                      elevation: 3,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),

                      margin: const EdgeInsets.only(bottom: 14),

                      child: Padding(
                        padding: const EdgeInsets.all(16),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text(
                              reflection["mood"],
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              reflection["reflection"],
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
