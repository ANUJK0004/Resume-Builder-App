class ATSResult {
  final String score;
  final List<String> matchedKeywords;
  final List<String> missingKeywords;

  ATSResult({
    required this.score,
    required this.matchedKeywords,
    required this.missingKeywords,
  });

  factory ATSResult.fromJson(Map<String, dynamic> json) {
    return ATSResult(
      score: json['score'].toString(),
      matchedKeywords: List<String>.from(json['matched_keywords'] ?? []),
      missingKeywords: List<String>.from(json['missing_keywords'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'score': score,
      'matched_keywords': matchedKeywords,
      'missing_keywords': missingKeywords,
    };
  }
}