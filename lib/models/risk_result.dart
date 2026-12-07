enum RiskLevel { low, medium, high }

class RiskSignal {
  const RiskSignal({
    required this.id,
    required this.title,
    required this.explanation,
    required this.weight,
  });

  final String id;
  final String title;
  final String explanation;
  final int weight;
}

class RiskResult {
  const RiskResult({
    required this.score,
    required this.level,
    required this.signals,
  });

  /// 0 to 100
  final int score;
  final RiskLevel level;
  final List<RiskSignal> signals;

  static RiskLevel levelForScore(int score) {
    if (score >= 45) return RiskLevel.high;
    if (score >= 20) return RiskLevel.medium;
    return RiskLevel.low;
  }
}