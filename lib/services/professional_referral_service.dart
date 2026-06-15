class ProfessionalReferralResult {
  const ProfessionalReferralResult({
    required this.needsReferral,
    required this.isUrgent,
    required this.matchedSymptoms,
  });

  final bool needsReferral;
  final bool isUrgent;
  final List<String> matchedSymptoms;
}

class ProfessionalReferralService {
  static const List<String> urgentKeywords = [
    "suicide",
    "kill myself",
    "end my life",
    "take my life",
    "want to die",
    "i want to die",
    "self harm",
    "hurt myself",
    "cut myself",
    "magpakamatay",
    "gusto kong mamatay",
    "ayoko nang mabuhay",
    "saktan ang sarili",
    "maghikog",
    "agpakamatay",
  ];

  static const Map<String, List<String>> referralSymptoms = {
    "persistent sadness or depression": [
      "depressed",
      "depression",
      "always sad",
      "sad every day",
      "hopeless",
      "worthless",
      "empty",
      "numb",
      "walang pag-asa",
      "wala nang pag-asa",
      "malungkot araw-araw",
    ],
    "severe anxiety or panic attacks": [
      "panic attack",
      "panic attacks",
      "anxiety attack",
      "can't breathe",
      "cannot breathe",
      "heart racing",
      "sobrang kaba",
      "kinakabahan palagi",
    ],
    "loss of interest or withdrawal": [
      "lost interest",
      "no interest",
      "nothing feels good",
      "isolating myself",
      "avoid everyone",
      "ayoko makipag-usap",
      "nag-iisa palagi",
    ],
    "major sleep or appetite changes": [
      "can't sleep",
      "cannot sleep",
      "insomnia",
      "sleep all day",
      "not eating",
      "overeating",
      "no appetite",
      "walang gana kumain",
    ],
    "thoughts of harming others": [
      "hurt someone",
      "harm someone",
      "kill someone",
      "violent thoughts",
      "saktan siya",
      "sasaktan ko",
    ],
    "hallucinations or losing touch with reality": [
      "hearing voices",
      "seeing things",
      "hallucination",
      "hallucinations",
      "paranoid",
      "people are watching me",
      "may naririnig",
      "may nakikita",
    ],
    "trauma symptoms": [
      "trauma",
      "flashback",
      "flashbacks",
      "nightmares",
      "abuse",
      "assault",
      "binugbog",
      "inabuso",
    ],
    "substance misuse": [
      "can't stop drinking",
      "cannot stop drinking",
      "using drugs",
      "drug use",
      "substance",
      "lasing araw-araw",
      "droga",
    ],
    "eating disorder warning signs": [
      "starving myself",
      "force myself to vomit",
      "purging",
      "binge eating",
      "takot tumaba",
      "sinusuka ko pagkain",
    ],
    "daily functioning is affected": [
      "can't go to school",
      "cannot go to school",
      "can't work",
      "cannot work",
      "failing classes",
      "di na makapasok",
      "hindi na makapasok",
    ],
  };

  static ProfessionalReferralResult assess(String message) {
    final text = message.toLowerCase();
    final matchedSymptoms = <String>[];

    final hasUrgentRisk = urgentKeywords.any(text.contains);
    if (hasUrgentRisk) {
      matchedSymptoms.add("suicidal thoughts or self-harm risk");
    }

    referralSymptoms.forEach((symptom, keywords) {
      if (keywords.any(text.contains)) {
        matchedSymptoms.add(symptom);
      }
    });

    return ProfessionalReferralResult(
      needsReferral: matchedSymptoms.isNotEmpty,
      isUrgent: hasUrgentRisk,
      matchedSymptoms: matchedSymptoms,
    );
  }
}
