import 'package:flutter/material.dart';

import '../services/emotion_ai_service.dart';

class CrisisAlertScreen extends StatefulWidget {
  const CrisisAlertScreen({super.key});

  @override
  State<CrisisAlertScreen> createState() => _CrisisAlertScreenState();
}

class _CrisisAlertScreenState extends State<CrisisAlertScreen> {
  final TextEditingController controller = TextEditingController();

  EmotionRiskAssessment? assessment;

  Color _levelColor(String level) {
    switch (level) {
      case 'Critical':
        return Colors.red.shade700;
      case 'High':
        return Colors.deepOrange;
      case 'Moderate':
        return Colors.orange.shade700;
      default:
        return Colors.green;
    }
  }

  IconData _levelIcon(String level) {
    switch (level) {
      case 'Critical':
        return Icons.warning;
      case 'High':
        return Icons.report_problem;
      case 'Moderate':
        return Icons.info;
      default:
        return Icons.check_circle;
    }
  }

  void analyzeMessage() {
    final text = controller.text.trim();

    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a message to analyze.')),
      );
      return;
    }

    setState(() {
      assessment = EmotionAIService.assess(text);
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentAssessment = assessment;
    final resultColor = currentAssessment == null
        ? Colors.grey
        : _levelColor(currentAssessment.level);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crisis Detection'),
        backgroundColor: Colors.red,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Student Wellness Risk Review',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'This tool supports early awareness for students, elders, and admins. It is not a diagnosis and does not replace professional counseling or emergency care.',
              style: TextStyle(fontSize: 15, height: 1.4),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: controller,
              maxLines: 7,
              decoration: InputDecoration(
                hintText:
                    'Paste or type the student message, reflection, or concern...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: analyzeMessage,
                icon: const Icon(Icons.health_and_safety, color: Colors.white),
                label: const Text(
                  'Review Wellness Risk',
                  style: TextStyle(color: Colors.white, fontSize: 17),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (currentAssessment != null)
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: resultColor, width: 1.5),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _levelIcon(currentAssessment.level),
                            color: resultColor,
                            size: 30,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              '${currentAssessment.level} Risk',
                              style: TextStyle(
                                color: resultColor,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            '${currentAssessment.score}/100',
                            style: TextStyle(
                              color: resultColor,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Confidence: ${currentAssessment.confidence}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        currentAssessment.summary,
                        style: const TextStyle(fontSize: 15, height: 1.45),
                      ),
                      const SizedBox(height: 16),
                      _SectionLabel(
                        icon: Icons.task_alt,
                        label: 'Recommended action',
                        color: resultColor,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currentAssessment.recommendation,
                        style: const TextStyle(fontSize: 15, height: 1.45),
                      ),
                      if (currentAssessment.requiresImmediateSupport) ...[
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            EmotionAIService.crisisHotline,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      _SignalList(
                        title: 'Detected concern areas',
                        emptyText: 'No strong concern area detected.',
                        values: currentAssessment.matchedSignals,
                        color: resultColor,
                      ),
                      const SizedBox(height: 12),
                      _SignalList(
                        title: 'Protective signals',
                        emptyText:
                            'No protective signal was found in the text.',
                        values: currentAssessment.protectiveSignals,
                        color: Colors.green,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _SignalList extends StatelessWidget {
  const _SignalList({
    required this.title,
    required this.emptyText,
    required this.values,
    required this.color,
  });

  final String title;
  final String emptyText;
  final List<String> values;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (values.isEmpty)
          Text(emptyText, style: TextStyle(color: Colors.grey.shade700))
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: values.map((value) {
              return Chip(
                label: Text(value),
                backgroundColor: color.withAlpha(28),
                side: BorderSide(color: color.withAlpha(120)),
              );
            }).toList(),
          ),
      ],
    );
  }
}
