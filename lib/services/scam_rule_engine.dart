import 'dart:math' as math;

import '../models/risk_result.dart';

RegExp _rx(String pattern) =>
    RegExp(pattern, caseSensitive: false, dotAll: true);

class _Rule {
  _Rule({
    required this.id,
    required this.title,
    required this.explanation,
    required this.weight,
    required this.patterns,
  });

  final String id;
  final String title;
  final String explanation;
  final int weight;
  final List<RegExp> patterns;
}

class ScamRuleEngine {
  const ScamRuleEngine();

  /// Legit bank SMS often say "Do not share OTP with anyone".
  /// We remove such warning sentences first so they don't trigger the OTP rule.
  static final RegExp _warningPhrase = RegExp(
    r"\b(do not|don't|dont|never)\s+(share|disclose|give|tell|reveal)\b[^.!?\n]*",
    caseSensitive: false,
    dotAll: true,
  );

  static final List<_Rule> _rules = [
    _Rule(
      id: 'otp_request',
      title: 'Asks for OTP / PIN / CVV / password',
      explanation:
          'Banks and genuine companies never ask you to share OTP, PIN, CVV or passwords.',
      weight: 35,
      patterns: [
        _rx(r'\b(share|send|tell|give|provide|enter|forward)\b.{0,40}\b(otp|cvv|pin|password)\b'),
        _rx(r'\b(otp|cvv|pin|password)\b.{0,40}\b(share|send|tell|give|provide|forward)\b'),
        _rx(r'ओटीपी'),
      ],
    ),
    _Rule(
      id: 'urgency',
      title: 'Creates false urgency',
      explanation:
          'Scammers rush you so you do not have time to think or verify.',
      weight: 15,
      patterns: [
        _rx(r'\b(urgent(ly)?|immediately|last chance|act now|final (notice|warning)|expires? (today|soon|tonight)|within \d+ ?(hours?|hrs?|minutes?|mins?))\b'),
      ],
    ),
    _Rule(
      id: 'kyc_update',
      title: 'KYC update / verification pressure',
      explanation:
          'Fake "KYC pending" messages are a very common way to steal bank details in India.',
      weight: 25,
      patterns: [
        _rx(r'\bkyc\b.{0,60}\b(update|expire[sd]?|pending|suspend(ed)?|block(ed)?|verify|verification)\b'),
        _rx(r'\b(update|verify|complete)\b.{0,60}\bkyc\b'),
        _rx(r'केवाईसी'),
      ],
    ),
    _Rule(
      id: 'account_threat',
      title: 'Threatens to block your account, card or SIM',
      explanation:
          'Threats of blocking or closing are used to scare you into clicking or calling.',
         weight: 20,
      patterns: [
        _rx(r'\b(account|card|sim|number)\b.{0,40}\b(block(ed)?|suspen(ded|sion)|deactivat(ed|ion)|frozen|closed)\b'),
      ],
    ),
    _Rule(
      id: 'digital_arrest',
      title: 'Digital arrest / fake police or agency threat',
      explanation:
          'No agency (CBI, police, customs, TRAI) arrests or investigates anyone over a video call or phone call.',
      weight: 50,
      patterns: [
        _rx(r'\b(digital arrest|arrest warrant|money laundering|you (are|will be) arrested|narcotics|drugs? (found|seized|detected))\b'),
        _rx(r'डिजिटल अरेस्ट|गिरफ्तार'),
      ],
    ),
    _Rule(
      id: 'upi_refund_trick',
      title: 'UPI / QR refund or "sent by mistake" trick',
      explanation:
          'You never need to scan a QR code or approve a request to RECEIVE money.',
      weight: 30,
      patterns: [
        _rx(r'\b(sent|transferred|paid|credited)\b.{0,40}\b(by mistake|wrongly|wrong (number|account))\b'),
        _rx(r'\bscan\b.{0,40}\bqr\b.{0,60}\b(receive|refund|get money|claim)\b'),
      ],
    ),
    _Rule(
      id: 'fake_job',
      title: 'Fake job / easy-money offer',
      explanation:
          'Work-from-home and task-based jobs promising high daily income are a common fraud.',
      weight: 20,
      patterns: [
        _rx(r'\b(work from home|part[- ]time (job|work)|online (job|task)|data entry job|task[- ]based (job|work)|like (and|&) subscribe)\b'),
        _rx(r'\b(earn|make|income|salary)\b.{0,30}\d[\d,]{2,}\s?(per day|daily|a day|/day|per hour|per month)'),
      ],
    ),
    _Rule(
      id: 'prize_lottery',
      title: 'Prize / lottery claim',
      explanation:
          'You cannot win a contest you never entered. These messages aim to collect fees or personal data.',
      weight: 25,
      patterns: [
        _rx(r'\b(you (have )?won|lottery|lucky (draw|winner)|claim (your )?(prize|reward|gift))\b'),
        _rx(r'\bcongratulations\b.{0,40}\b(won|selected|winner)\b'),
      ],
    ),
    _Rule(
      id: 'courier_customs',
      title: 'Courier / parcel / customs problem',
      explanation:
          'Fake courier and customs messages ask for a fee or lead into digital arrest scams.',
      weight: 25,
      patterns: [
        _rx(r'\b(courier|parcel|package|shipment|fedex|dhl|india post|customs)\b.{0,60}\b(held|seized|stuck|fee|duty|undelivered|illegal)\b'),
      ],
    ),
    _Rule(
      id: 'loan_offer',
      title: 'Instant loan offer',
      explanation:
          'Unverified instant-loan apps often charge hidden fees or misuse your data.',
      weight: 20,
      patterns: [
        _rx(r'\b(instant loan|loan approved|pre-?approved loan|no cibil|without documents)\b'),
      ],
    ),
    _Rule(
      id: 'loan_harassment',
      title: 'Threat to leak or misuse photos / contacts',
      explanation:
          'Loan-app harassment often threatens to send morphed photos to your contacts. This is a crime; report it.',
      weight: 35,
      patterns: [
        _rx(r'\b(morphed|leak(ed)?|viral)\b.{0,40}\b(photos?|contacts?|pictures?)\b'),
        _rx(r'\b(photos?|contacts?|pictures?)\b.{0,40}\b(morphed|leak(ed)?|viral)\b'),
      ],
    ),
    _Rule(
      id: 'upfront_fee',
      title: 'Asks for an upfront fee',
      explanation:
          'Genuine jobs, loans and prizes do not require you to pay a fee first.',
      weight: 25,
      patterns: [
        _rx(r'\b(processing fee|registration fee|security deposit|clearance fee|customs duty|release fee)\b'),
      ],
    ),
    _Rule(
      id: 'remote_access_app',
      title: 'Asks you to install a remote-access app',
      explanation:
          'Apps like AnyDesk or TeamViewer let a scammer see and control your phone or PC, including banking apps.',
      weight: 50,
      patterns: [
        _rx(r'\b(anydesk|teamviewer|quicksupport|rustdesk|airdroid)\b'),
      ],
    ),
    _Rule(
      id: 'apk_file',
      title: 'Asks you to install an APK file',
      explanation:
          'Fake bank and government apps are spread as APK files outside the Play Store.',
      weight: 45,
      patterns: [
        _rx(r'\.apk\b'),
      ],
    ),
    _Rule(
      id: 'link_shortener',
      title: 'Uses a shortened link',
      explanation:
          'Short links hide the real destination, so you cannot tell where they lead.',
      weight: 20,
      patterns: [
        _rx(r'\b(bit\.ly|tinyurl\.com|t\.co|cutt\.ly|rb\.gy|is\.gd|shorturl\.at|goo\.gl|ow\.ly)/'),
      ],
    ),
    _Rule(
      id: 'ip_address_link',
      title: 'Link uses a raw IP address',
      explanation:
          'Legitimate services use domain names, not numeric IP addresses, in links.',
      weight: 30,
      patterns: [
        _rx(r'https?://\d{1,3}(\.\d{1,3}){3}'),
      ],
    ),
  ];

  RiskResult analyze(String input) {
    final text = input.trim();
    if (text.isEmpty) {
      return const RiskResult(score: 0, level: RiskLevel.low, signals: []);
    }

    final cleaned = text.replaceAll(_warningPhrase, ' ');
    final signals = <RiskSignal>[];

    for (final rule in _rules) {
      final matched = rule.patterns.any((p) => p.hasMatch(cleaned));
      if (matched) {
        signals.add(
          RiskSignal(
            id: rule.id,
            title: rule.title,
            explanation: rule.explanation,
            weight: rule.weight,
          ),
        );
      }
    }

    final total = signals.fold<int>(0, (sum, s) => sum + s.weight);
    final score = math.min(total, 100);

    return RiskResult(
      score: score,
      level: RiskResult.levelForScore(score),
      signals: signals,
    );
  }
}