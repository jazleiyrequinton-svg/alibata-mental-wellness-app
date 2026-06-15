class WellnessScoreService {
  static Map<String, dynamic> calculateScore(
      String reflection,
      String mood) {
    int score = 100;

    final text = reflection.toLowerCase();

    if (text.contains("hopeless")) {
      score -= 30;
    }

    if (text.contains("exhausted")) {
      score -= 20;
    }

    if (text.contains("anxiety")) {
      score -= 20;
    }

    if (text.contains("stress")) {
      score -= 15;
    }

    if (text.contains("depressed")) {
      score -= 35;
    }

    switch (mood) {
      case "Sad":
        score -= 20;
        break;

      case "Angry":
        score -= 15;
        break;

      case "Calm":
        score += 5;
        break;

      case "Happy":
        score += 10;
        break;
    }

    if (score > 100) {
      score = 100;
    }

    if (score < 0) {
      score = 0;
    }

    String status;

    if (score >= 80) {
      status = "Stable";
    } else if (score >= 60) {
      status = "Moderate";
    } else if (score >= 40) {
      status = "Vulnerable";
    } else {
      status = "High Emotional Risk";
    }

    return {
      'score': score,
      'status': status,
    };
  }
}