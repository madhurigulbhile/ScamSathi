import 'dart:math' as math;

import '../models/risk_result.dart';

class CombinedVerdict {
  const CombinedVerdict({
    required this.level,
    required this.score,
    required this.linkListed,
    required this.aiAvailable,
    required this.mixedSignals,
  });

  final RiskLevel level;
  final int score;
  final bool linkListed;
  final bool aiAvailable;
  final bool mixedSignals;
}

/// Same cut-offs the backend uses for the AI score.
RiskLevel aiLevelForScore(int score) {
  if (score >= 70) return RiskLevel.high;
  if (score >= 30) return RiskLevel.medium;
  return RiskLevel.low;
}

// Keeps the shown score consistent with the shown level.
int _fitScoreToLevel(int score, RiskLevel level) {
  switch (level) {
    case RiskLevel.high:
      return math.min(math.max(score, 70), 100);
    case RiskLevel.medium:
      return math.min(math.max(score, 30), 69);
    case RiskLevel.low:
      return math.min(math.max(score, 0), 29);
  }
}

CombinedVerdict computeVerdict({
  required RiskResult rule,
  int? aiScore,
  bool linkListed = false,
}) {
  // A link confirmed as malicious always wins.
  if (linkListed) {
    return CombinedVerdict(
      level: RiskLevel.high,
      score: 100,
      linkListed: true,
      aiAvailable: aiScore != null,
      mixedSignals: false,
    );
  }

  // AI not available: use the rule check only.
  if (aiScore == null) {
    return CombinedVerdict(
      level: rule.level,
      score: _fitScoreToLevel(rule.score, rule.level),
      linkListed: false,
      aiAvailable: false,
      mixedSignals: false,
    );
  }

  final ai = aiLevelForScore(aiScore);
  final r = rule.level;

  RiskLevel level;
  bool mixed = false;

  if (ai == RiskLevel.high) {
    level = RiskLevel.high;
  } else if (ai == RiskLevel.medium) {
    level = r == RiskLevel.high ? RiskLevel.high : RiskLevel.medium;
  } else {
    if (r == RiskLevel.high) {
      level = RiskLevel.medium;
      mixed = true;
    } else {
      level = RiskLevel.low;
    }
  }

  final blended = ((aiScore * 0.65) + (rule.score * 0.35)).round();

  return CombinedVerdict(
    level: level,
    score: _fitScoreToLevel(blended, level),
    linkListed: false,
    aiAvailable: true,
    mixedSignals: mixed,
  );
}