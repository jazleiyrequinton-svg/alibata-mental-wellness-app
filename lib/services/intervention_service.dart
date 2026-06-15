class InterventionService {
  static List<String> getInterventions(String mood) {
    switch (mood) {
      case "Sad":
        return [
          "Talk to someone you trust.",
          "Write 3 positive things about today.",
          "Take a short walk outside.",
          "Identify one problem you can solve today and one support person you can ask for help.",
        ];

      case "Angry":
        return [
          "Practice deep breathing for 2 minutes.",
          "Pause before reacting emotionally.",
          "Try progressive muscle relaxation.",
          "Write two possible responses and choose the one that prevents harm.",
        ];

      case "Calm":
        return [
          "Maintain your healthy routines.",
          "Practice gratitude journaling.",
          "Support someone emotionally today.",
          "Plan one creative wellness activity you can repeat this week.",
        ];

      default:
        return [
          "Keep monitoring your emotions.",
          "Practice mindfulness regularly.",
          "Stay hydrated and rest well.",
          "Use the reflection journal to connect your feeling with a real-life decision.",
        ];
    }
  }
}
