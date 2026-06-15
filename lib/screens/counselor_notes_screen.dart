import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CounselorNotesScreen extends StatefulWidget {
  const CounselorNotesScreen({super.key});

  @override
  State<CounselorNotesScreen> createState() =>
      _CounselorNotesScreenState();
}

class _CounselorNotesScreenState
    extends State<CounselorNotesScreen> {
  final TextEditingController studentController =
      TextEditingController();

  final TextEditingController notesController =
      TextEditingController();

  final TextEditingController recommendationController =
      TextEditingController();

  List<Map<String, dynamic>> sessionNotes = [];

  @override
  void initState() {
    super.initState();
    loadSessionNotes();
  }

  Future<void> saveSessionNote() async {
    final prefs = await SharedPreferences.getInstance();

    final note = {
      'student': studentController.text,
      'notes': notesController.text,
      'recommendation':
          recommendationController.text,
      'date': DateFormat(
        'MMM dd, yyyy – hh:mm a',
      ).format(DateTime.now()),
    };

    sessionNotes.add(note);

    await prefs.setString(
      'session_notes',
      jsonEncode(sessionNotes),
    );

    studentController.clear();
    notesController.clear();
    recommendationController.clear();

    loadSessionNotes();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Counselor note saved successfully',
          ),
        ),
      );
    }
  }

  Future<void> loadSessionNotes() async {
    final prefs = await SharedPreferences.getInstance();

    final data =
        prefs.getString('session_notes');

    if (data != null) {
      final decoded =
          jsonDecode(data) as List;

      setState(() {
        sessionNotes =
            decoded.cast<Map<String, dynamic>>();
      });
    }
  }

  Widget buildField(
    String label,
    TextEditingController controller,
    int lines,
  ) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        TextField(
          controller: controller,
          maxLines: lines,

          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(15),
            ),
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Counselor Session Notes',
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: ListView(
          children: [
            const Text(
              'Session Documentation',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            buildField(
              'Student Name',
              studentController,
              1,
            ),

            buildField(
              'Session Notes',
              notesController,
              5,
            ),

            buildField(
              'Recommendations',
              recommendationController,
              4,
            ),

            SizedBox(
              height: 55,

              child: ElevatedButton(
                onPressed: saveSessionNote,

                child: const Text(
                  'Save Session Note',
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
              'Counseling Records',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            if (sessionNotes.isEmpty)
              const Center(
                child: Text(
                  'No counseling records yet',
                ),
              ),

            ...sessionNotes.reversed.map(
              (note) {
                return Card(
                  elevation: 5,

                  margin:
                      const EdgeInsets.only(
                    bottom: 15,
                  ),

                  child: Padding(
                    padding:
                        const EdgeInsets.all(15),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.person,
                              color: Colors.indigo,
                            ),

                            const SizedBox(width: 10),

                            Text(
                              note['student'],
                              style:
                                  const TextStyle(
                                fontSize: 20,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),

                        const Text(
                          'Session Notes',
                          style: TextStyle(
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(note['notes']),

                        const SizedBox(height: 15),

                        const Text(
                          'Recommendations',
                          style: TextStyle(
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          note['recommendation'],
                        ),

                        const SizedBox(height: 15),

                        Text(
                          note['date'],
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