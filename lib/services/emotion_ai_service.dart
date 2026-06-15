class EmotionRiskAssessment {
  const EmotionRiskAssessment({
    required this.score,
    required this.level,
    required this.confidence,
    required this.summary,
    required this.recommendation,
    required this.matchedSignals,
    required this.protectiveSignals,
    required this.requiresImmediateSupport,
  });

  final int score;
  final String level;
  final String confidence;
  final String summary;
  final String recommendation;
  final List<String> matchedSignals;
  final List<String> protectiveSignals;
  final bool requiresImmediateSupport;

  Map<String, dynamic> toMap() {
    return {
      'riskScore': score,
      'level': level,
      'confidence': confidence,
      'summary': summary,
      'recommendation': recommendation,
      'matchedSignals': matchedSignals,
      'protectiveSignals': protectiveSignals,
      'requiresImmediateSupport': requiresImmediateSupport,
    };
  }
}

class _RiskSignal {
  const _RiskSignal({
    required this.label,
    required this.weight,
    required this.patterns,
    this.immediate = false,
  });

  final String label;
  final int weight;
  final List<String> patterns;
  final bool immediate;
}

class EmotionAIService {
  static const String crisisHotline =
      'Philippines NCMH Crisis Hotline: 1553, 1800-1888-1553, '
      '0919-057-1553, 0966-351-4518, or 0917-899-8727.';

  static const List<_RiskSignal> _signals = [
    _RiskSignal(
      label: 'direct self-harm or suicide language',
      weight: 80,
      immediate: true,
      patterns: [
        'suicide',
        'kill myself',
        'end my life',
        'take my life',
        'want to die',
        'i want to die',
        'i wanna die',
        'self harm',
        'hurt myself',
        'cut myself',
        'overdose',
        'magpakamatay',
        'magpapakamatay',
        'gusto kong mamatay',
        'gusto ko nang mamatay',
        'ayoko nang mabuhay',
        'tapusin ang buhay',
        'tatapusin ko na',
        'saktan ang sarili',
        'sasaktan ko sarili ko',
        'papatayin ko sarili ko',
        'patayin sarili',
        'maghikog',
        'gusto ko mamatay',
        'dili na ko ganahan mabuhi',
        'patyon nako akong kaugalingon',
        'agpakamatay',
        'saan ko kayat agbiag',
        'patayen ko bagik',
      ],
    ),
    _RiskSignal(
      label: 'possible harm toward another person',
      weight: 70,
      immediate: true,
      patterns: [
        'kill someone',
        'hurt someone',
        'harm someone',
        'violent thoughts',
        'sasaktan ko',
        'saktan siya',
        'papatayin ko',
      ],
    ),
    _RiskSignal(
      label: 'hopelessness or worthlessness',
      weight: 28,
      patterns: [
        'hopeless',
        'worthless',
        'no purpose',
        'nothing matters',
        'give up',
        'wala nang pag-asa',
        'walang pag-asa',
        'wala akong kwenta',
        'walang kwenta',
        'walay pulos',
        'awan serserbik',
      ],
    ),
    _RiskSignal(
      label: 'severe sadness or emotional numbness',
      weight: 22,
      patterns: [
        'depressed',
        'depression',
        'empty',
        'numb',
        'crying',
        'always sad',
        'sad every day',
        'malungkot',
        'nalulungkot',
        'lumbay',
        'pighati',
        'subo',
        'guol',
        'naliday',
        'masurub-on',
      ],
    ),
    _RiskSignal(
      label: 'panic, fear, or anxiety',
      weight: 18,
      patterns: [
        'anxious',
        'anxiety',
        'panic',
        'panic attack',
        'fear',
        'scared',
        'can\'t breathe',
        'cannot breathe',
        'heart racing',
        'kinakabahan',
        'kabado',
        'balisa',
        'takot',
        'natatakot',
        'kulbaan',
        'nahadlok',
        'buteng',
      ],
    ),
    _RiskSignal(
      label: 'overwhelm, exhaustion, or inability to cope',
      weight: 18,
      patterns: [
        'overwhelmed',
        'exhausted',
        'burnout',
        'burned out',
        'too much',
        'can\'t handle',
        'cannot handle',
        'hindi ko kaya',
        'di ko kaya',
        'sobrang pagod',
        'pagod na pagod',
        'kapoy na kaayo',
        'dili nako kaya',
        'diak kayan',
      ],
    ),
    _RiskSignal(
      label: 'social isolation',
      weight: 14,
      patterns: [
        'alone',
        'lonely',
        'isolated',
        'no one cares',
        'no friends',
        'nag-iisa',
        'mag-isa',
        'nag-inusara',
        'agmaymaysa',
        'nagaisahanon',
      ],
    ),
    _RiskSignal(
      label: 'major functioning problem',
      weight: 18,
      patterns: [
        'can\'t go to school',
        'cannot go to school',
        'failing classes',
        'can\'t sleep',
        'cannot sleep',
        'not eating',
        'no appetite',
        'hindi na makapasok',
        'di na makapasok',
        'walang gana kumain',
      ],
    ),
    _RiskSignal(
      label: 'trauma, abuse, or unsafe situation',
      weight: 30,
      patterns: [
        'abuse',
        'abused',
        'assault',
        'trauma',
        'flashback',
        'nightmares',
        'unsafe at home',
        'inabuso',
        'binugbog',
        'sinasaktan ako',
      ],
    ),
  ];

  static const Map<String, int> _moodRisk = {
    'Happy': -8,
    'Calm': -6,
    'Neutral': 0,
    'Tired': 8,
    'Sad': 14,
    'Anxious': 16,
    'Angry': 16,
  };

  static const List<String> _protectivePatterns = [
    'i am safe',
    'i feel safe',
    'not going to hurt myself',
    'i will not hurt myself',
    'talked to my counselor',
    'talked to my parent',
    'trusted adult',
    'safe person',
    'humingi ng tulong',
    'kausap ko',
    'may tumutulong',
  ];

  static Map<String, dynamic> analyzeEmotion(String text, {String? mood}) {
    return assess(text, mood: mood).toMap();
  }

  static EmotionRiskAssessment assess(String text, {String? mood}) {
    final normalized = _normalize(text);
    final matchedSignals = <String>[];
    final protectiveSignals = <String>[];
    var score = 0;
    var hasImmediateRisk = false;

    for (final signal in _signals) {
      final matched = signal.patterns.any(
        (pattern) => _containsSignal(normalized, pattern),
      );

      if (matched) {
        matchedSignals.add(signal.label);
        score += signal.weight;
        hasImmediateRisk = hasImmediateRisk || signal.immediate;
      }
    }

    for (final pattern in _protectivePatterns) {
      if (_containsSignal(normalized, pattern)) {
        protectiveSignals.add(pattern);
      }
    }

    if (mood != null) {
      score += _moodRisk[mood] ?? 0;
    }

    if (protectiveSignals.isNotEmpty && !hasImmediateRisk) {
      score -= 10;
    }

    score = score.clamp(0, 100);

    final level = _levelFor(score, hasImmediateRisk);
    final confidence = _confidenceFor(
      score: score,
      hasImmediateRisk: hasImmediateRisk,
      signalCount: matchedSignals.length,
      textLength: normalized.length,
    );

    return EmotionRiskAssessment(
      score: score,
      level: level,
      confidence: confidence,
      summary: _summaryFor(level, matchedSignals, confidence),
      recommendation: _recommendationFor(level),
      matchedSignals: matchedSignals,
      protectiveSignals: protectiveSignals,
      requiresImmediateSupport: level == 'Critical',
    );
  }

  static String _normalize(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r"[^a-z0-9ñ\s'-]"), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static bool _containsSignal(String text, String pattern) {
    final normalizedPattern = _normalize(pattern);
    if (normalizedPattern.isEmpty || !text.contains(normalizedPattern)) {
      return false;
    }

    final negatedForms = [
      'not $normalizedPattern',
      'not feeling $normalizedPattern',
      'not thinking about $normalizedPattern',
      'not going to $normalizedPattern',
      'never $normalizedPattern',
      'hindi $normalizedPattern',
      'di $normalizedPattern',
      'wala akong balak $normalizedPattern',
    ];

    if (negatedForms.any(text.contains)) {
      return false;
    }

    return true;
  }

  static String _levelFor(int score, bool hasImmediateRisk) {
    if (hasImmediateRisk || score >= 80) return 'Critical';
    if (score >= 55) return 'High';
    if (score >= 30) return 'Moderate';
    return 'Low';
  }

  static String _confidenceFor({
    required int score,
    required bool hasImmediateRisk,
    required int signalCount,
    required int textLength,
  }) {
    if (hasImmediateRisk || signalCount >= 3 || score >= 70) return 'High';
    if (signalCount >= 2 || score >= 35 || textLength >= 120) return 'Medium';
    return 'Low';
  }

  static String _summaryFor(
    String level,
    List<String> matchedSignals,
    String confidence,
  ) {
    if (matchedSignals.isEmpty) {
      return 'No strong distress signals were detected. Confidence is $confidence because short or unclear entries can still miss important context.';
    }

    return '$level risk was assigned with $confidence confidence because the message included: ${matchedSignals.join(', ')}.';
  }

  static String _recommendationFor(String level) {
    switch (level) {
      case 'Critical':
        return 'Seek immediate help from a trusted adult, counselor, guardian, emergency service, or crisis hotline. Do not leave the student alone if there is possible danger.';
      case 'High':
        return 'Escalate to a counselor, parent or guardian, or assigned wellness staff today. Check safety directly and continue monitoring.';
      case 'Moderate':
        return 'Offer support, ask a follow-up question, encourage coping steps, and monitor the next entries for worsening patterns.';
      default:
        return 'Continue normal wellness check-ins and encourage honest reflection.';
    }
  }
}
