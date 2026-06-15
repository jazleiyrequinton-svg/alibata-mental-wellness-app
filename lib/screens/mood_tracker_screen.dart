import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MoodTrackerScreen extends StatefulWidget {
  const MoodTrackerScreen({super.key});

  @override
  State<MoodTrackerScreen> createState() =>
      _MoodTrackerScreenState();
}

class _MoodTrackerScreenState
    extends State<MoodTrackerScreen> {
  String selectedMood = '';

  final TextEditingController reflectionController =
      TextEditingController();

  List<Map<String, dynamic>> moodHistory = [];

  @override
  void initState() {
    super.initState();
    loadMoodHistory();
  }

  void selectMood(String mood) {
    setState(() {
      selectedMood = mood;
    });
  }

  Future<void> saveMoodData() async {
    if (selectedMood.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a mood'),
        ),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    final entry = {
      'mood': selectedMood,
      'reflection': reflectionController.text,
      'date': DateFormat(
        'MMM dd, yyyy – hh:mm a',
      ).format(DateTime.now()),
    };

    moodHistory.add(entry);

    final encoded =
        jsonEncode(moodHistory);

    await prefs.setString(
      'mood_history',
      encoded,
    );

    reflectionController.clear();

    setState(() {
      selectedMood = '';
    });

    loadMoodHistory();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Mood entry saved successfully',
          ),
        ),
      );
    }
  }

  Future<void> loadMoodHistory() async {
    final prefs = await SharedPreferences.getInstance();

    final data =
        prefs.getString('mood_history');

    if (data != null) {
      final decoded =
          jsonDecode(data) as List;

      setState(() {
        moodHistory =
            decoded.cast<Map<String, dynamic>>();
      });
    }
  }

  Widget moodButton(
    String emoji,
    String label,
  ) {
    return GestureDetector(
      onTap: () {
        selectMood(label);
      },

      child: Container(
        padding: const EdgeInsets.all(15),

        decoration: BoxDecoration(
          color: selectedMood == label
              ? Colors.indigo.shade100
              : Colors.white,

          borderRadius: BorderRadius.circular(15),

          border: Border.all(
            color: Colors.indigo,
            width: 2,
          ),
        ),

        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,

          children: [
            Text(
              emoji,
              style: const TextStyle(
                fontSize: 40,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData getMoodIcon(String mood) {
    switch (mood) {
      case 'Happy':
        return Icons.sentiment_very_satisfied;

      case 'Calm':
        return Icons.spa;

      case 'Sad':
        return Icons.sentiment_dissatisfied;

      case 'Angry':
        return Icons.sentiment_very_dissatisfied;

      case 'Anxious':
        return Icons.psychology;

      case 'Tired':
        return Icons.bedtime;

      default:
        return Icons.emoji_emotions;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mood Tracker'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: ListView(
          children: [
            const Text(
              'How are you feeling today?',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            GridView.count(
              shrinkWrap: true,

              physics:
                  const NeverScrollableScrollPhysics(),

              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,

              children: [
                moodButton('😊', 'Happy'),
                moodButton('😌', 'Calm'),
                moodButton('😔', 'Sad'),
                moodButton('😡', 'Angry'),
                moodButton('😰', 'Anxious'),
                moodButton('😴', 'Tired'),
              ],
            ),

            const SizedBox(height: 30),

            const Text(
              'Reflection',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: reflectionController,
              maxLines: 5,

              decoration: InputDecoration(
                hintText:
                    'Write your thoughts here...',

                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              height: 55,

              child: ElevatedButton(
                onPressed: saveMoodData,

                child: const Text(
                  'Save Mood Entry',
                  style: TextStyle(
                    fontSize: 18,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),

            const Divider(),

            const SizedBox(height: 20),

            const Text(
              'Mood History',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            if (moodHistory.isEmpty)
              const Center(
                child: Text(
                  'No mood history yet',
                ),
              ),

            ...moodHistory.reversed.map(
              (entry) {
                return Card(
                  elevation: 4,

                  margin: const EdgeInsets.only(
                    bottom: 15,
                  ),

                  child: ListTile(
                    leading: Icon(
                      getMoodIcon(
                        entry['mood'],
                      ),
                      color: Colors.indigo,
                      size: 35,
                    ),

                    title: Text(
                      entry['mood'],
                    ),

                    subtitle: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [
                        const SizedBox(height: 5),

                        Text(
                          entry['reflection'],
                        ),

                        const SizedBox(height: 10),

                        Text(
                          entry['date'],
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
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