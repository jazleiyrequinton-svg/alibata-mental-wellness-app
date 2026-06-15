import 'package:flutter/material.dart';
import '../services/emotion_ai_service.dart';
import '../services/openai_service.dart';

class AICounselorScreen extends StatefulWidget {
  const AICounselorScreen({super.key});

  @override
  State<AICounselorScreen> createState() => _AICounselorScreenState();
}

class _AICounselorScreenState extends State<AICounselorScreen> {
  final TextEditingController controller = TextEditingController();

  final List<Map<String, String>> messages = [];

  bool isLoading = false;

  Future<void> sendMessage() async {
    if (controller.text.trim().isEmpty) return;

    final userMessage = controller.text.trim();
    final assessment = EmotionAIService.assess(userMessage);

    setState(() {
      messages.add({'sender': 'user', 'message': userMessage});

      isLoading = true;
    });

    controller.clear();

    if (assessment.level == 'Critical' || assessment.level == 'High') {
      setState(() {
        messages.add({
          'sender': 'ai',
          'message':
              "I'm concerned about what you shared. This may need ${assessment.level.toLowerCase()} support.\n\n${assessment.recommendation}\n\nDetected concern areas: ${assessment.matchedSignals.join(', ')}.\n\n${EmotionAIService.crisisHotline}\n\nPlease contact a trusted adult, counselor, parent or guardian, or emergency support now if anyone may be in danger.",
        });
        isLoading = false;
      });
      return;
    }

    try {
      final response = await OpenAIService.sendMessage(userMessage);
      final safetyNote = assessment.level == 'Moderate'
          ? "\n\nWellness note: I noticed possible ${assessment.matchedSignals.join(', ')}. ${assessment.recommendation}"
          : "";

      setState(() {
        messages.add({'sender': 'ai', 'message': '$response$safetyNote'});
      });
    } catch (e) {
      setState(() {
        messages.add({
          'sender': 'ai',
          'message':
              "I could not connect to the online counselor right now, but I can still help you reflect.\n\n${assessment.recommendation}\n\nIf the feeling becomes unsafe or urgent, contact a trusted adult, counselor, guardian, or crisis support immediately.",
        });
      });
    }

    setState(() {
      isLoading = false;
    });
  }

  Widget chatBubble(String sender, String message) {
    final isUser = sender == "user";

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(14),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: isUser ? Colors.deepPurple : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          message,
          style: TextStyle(
            color: isUser ? Colors.white : Colors.black,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Counselor"),
        backgroundColor: Colors.deepPurple,
      ),

      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.amber.shade200),
            ),
            child: const Text(
              "AI responses are wellness support only. They do not replace a guidance counselor, psychologist, doctor, emergency service, or trusted adult.",
              style: TextStyle(fontSize: 14),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];

                return chatBubble(msg['sender']!, msg['message']!);
              },
            ),
          ),

          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(10),
              child: CircularProgressIndicator(),
            ),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha((0.1 * 255).round()),
                  blurRadius: 5,
                ),
              ],
            ),

            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: "Talk to the AI counselor...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                IconButton(
                  onPressed: isLoading ? null : sendMessage,
                  icon: const Icon(Icons.send, color: Colors.deepPurple),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
