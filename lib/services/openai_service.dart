import 'emotion_ai_service.dart';

class OpenAIService {
  static const String _nationalMentalHealthHotline =
      "National Center for Mental Health (NCMH) 24/7 Crisis Hotline:\n"
      "- 1553\n"
      "- 1800-1888-1553\n"
      "- 0919-057-1553\n"
      "- 0966-351-4518\n"
      "- 0917-899-8727 / 0917-899-USAP\n"
      "For learners, you may also contact the DepEd Learners TeleSafe Helpline: #33733.";

  static Future<String> sendMessage(String message) async {
    final text = message.toLowerCase();
    final assessment = EmotionAIService.assess(message);
    final supportReminder =
        "\n\nReminder: I can support reflection and coping steps, but I do not replace professional counseling or emergency help.";

    if (assessment.level == 'Critical') {
      return "I'm really concerned about what you shared. Your message shows signs that need immediate help from a mental health professional or emergency support.\n\nPlease contact a trusted adult, school counselor, parent/guardian, local emergency service, or a crisis hotline right now. If you might hurt yourself or someone else, do not stay alone.\n\n$_nationalMentalHealthHotline\n\nDetected concern: ${assessment.matchedSignals.join(", ")}.";
    }

    if (assessment.level == 'High') {
      return "Thank you for telling me. Based on what you shared, it may be best to talk with a mental health professional, guidance counselor, psychologist, or trusted healthcare provider today.\n\nConcern areas detected: ${assessment.matchedSignals.join(", ")}.\n\nIf you need immediate support, you can contact:\n$_nationalMentalHealthHotline\n\nI can still support you with calming steps, but a professional can properly assess your condition and give the right care.";
    }

    if (assessment.level == 'Moderate') {
      return "Thank you for being honest. I noticed possible signs of ${assessment.matchedSignals.join(", ")}.\n\nFor the next few minutes, try this: pause, take three slow breaths, name what happened, and choose one safe person or small action that can support you.\n\n${assessment.recommendation}$supportReminder";
    }

    if (text.contains("sad") || text.contains("depressed")) {
      return "I'm sorry you're feeling this way. For the next 10 minutes, try one small step: name the feeling, write what triggered it, and message one trusted person if you need company. What is one safe activity you can do after this chat?$supportReminder";
    }

    if (text.contains("stress") || text.contains("anxiety")) {
      return "Stress can feel overwhelming. Try this sequence: breathe in for 4 counts, breathe out for 6 counts, list 3 things you can control today, then choose the easiest next task. Which task can you start with for 5 minutes?$supportReminder";
    }

    if (text.contains("angry")) {
      return "It is okay to feel angry. Pause before acting, step away if possible, and write what outcome you want before responding. What response would protect both your feelings and the relationship?$supportReminder";
    }

    if (text.contains("happy")) {
      return "That is good to hear. Notice what helped create this feeling, then repeat or share one healthy habit that supported it. What action can you do again this week?";
    }

    if (text.contains("alone")) {
      return "Feeling alone can be heavy. Choose one support option now: send a short message to a trusted friend, talk with a family member, or ask for time with a guidance professional. Who is the safest person to contact first?$supportReminder";
    }

    return "Thank you for sharing your feelings. Try turning this into a reflection: What happened, what did you feel, what choice do you have next, and who can support you if it becomes difficult?$supportReminder";
  }
}
