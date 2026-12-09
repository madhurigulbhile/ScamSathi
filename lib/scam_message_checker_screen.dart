import 'dart:convert';
import 'scam_type_labels.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:scam_sathi/config.dart';
import 'package:scam_sathi/l10n/app_localizations.dart';
import 'package:scam_sathi/models/risk_result.dart';
import 'package:scam_sathi/services/scam_rule_engine.dart';
import 'package:scam_sathi/services/combined_verdict.dart';
import 'verdict_card.dart';
import 'app_icons.dart';

import 'scan_history_storage.dart';

class ScamMessageCheckerScreen extends StatefulWidget {
  const ScamMessageCheckerScreen({super.key});

  @override
  State<ScamMessageCheckerScreen> createState() =>
      _ScamMessageCheckerScreenState();
}

class _ScamMessageCheckerScreenState extends State<ScamMessageCheckerScreen> {
  // Look-only constants.
  static const Color _purple = Color(0xFF5B2FD6);
  static const Color _dark = Color(0xFF1E0A4D);
  static const Color _lavender = Color(0xFFF1ECFF);
  static const Color _chipLavender = Color(0xFFEDE6FF);
  static const Color _bodyText = Color(0xFF3B2A6B);

  final TextEditingController _messageController = TextEditingController();

  bool _isLoading = false;
  String? _error;
  String? _linkError;

  Map<String, dynamic>? _result;
  Map<String, dynamic>? _linkResult;

  RiskResult? _ruleResult;
  final ScamRuleEngine _ruleEngine = const ScamRuleEngine();

  // These values are sent to the backend, so they stay in English.
  String _selectedPlatform = 'WhatsApp';

  static const String _aiApiUrl = '$apiBase/api/scam-messages/analyze-message';

  static const String _linkApiUrl =
      '$apiBase/api/message-links/check-message-links';

  // ---------------- API REQUEST ----------------

  Future<Map<String, dynamic>> _postJson(
    AppLocalizations l10n,
    String url,
    Map<String, dynamic> body, {
    Duration timeout = const Duration(seconds: 130),
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(timeout);

      dynamic decoded;

      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        return {
          '_requestError': l10n.errInvalidResponse(
            response.statusCode.toString(),
          ),
        };
      }

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }

      final errorMessage = decoded is Map && decoded['error'] != null
          ? decoded['error'].toString()
          : l10n.errRequestFailed(response.statusCode.toString());

      return {'_requestError': errorMessage};
    } catch (e) {
      debugPrint('API request error: $e');

      return {'_requestError': l10n.errConnect};
    }
  }

  // ---------------- ANALYZE MESSAGE ----------------

  Future<void> _analyzeMessage() async {
    final l10n = AppLocalizations.of(context);
    final message = _messageController.text.trim();

    if (message.isEmpty) {
      setState(() {
        _error = l10n.errEmptyMessage;
        _linkError = null;
        _result = null;
        _linkResult = null;
        _ruleResult = null;
      });
      return;
    }

    if (message.length > 10000) {
      setState(() {
        _error = l10n.errTooLong;
        _linkError = null;
        _result = null;
        _linkResult = null;
        _ruleResult = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _linkError = null;
      _result = null;
      _linkResult = null;
      _ruleResult = _ruleEngine.analyze(message);
    });

    try {
      // AI analysis and link checking run together.
      final results = await Future.wait([
        _postJson(l10n, _aiApiUrl, {
          'message': message,
          'platform': _selectedPlatform,
        }),
        _postJson(l10n, _linkApiUrl, {
          'message': message,
        }, timeout: const Duration(seconds: 45)),
      ]);

      final aiData = results[0];
      final linkData = results[1];

      // Save the message scan when AI analysis succeeds.
      if (!aiData.containsKey('_requestError')) {
        try {
          final dynamic rawScore = aiData['score'];
          final dynamic rawLinks = linkData['results'];

          final List<String> detectedLinks = rawLinks is List
              ? rawLinks
                    .whereType<Map>()
                    .map((item) => item['url']?.toString() ?? '')
                    .where((url) => url.isNotEmpty)
                    .toList()
              : <String>[];

          await ScanHistoryStorage.addRecord(
            ScanRecord(
              url: '',
              status: aiData['riskLevel']?.toString() ?? 'Unknown',
              message: aiData['summary']?.toString() ?? 'No summary available.',
              timestamp: DateTime.now(),
              type: 'message',
              scannedMessage: message,
              score: rawScore is num ? rawScore.toInt() : null,
              links: detectedLinks,
            ),
          );

          debugPrint('AI scan saved to history.');
        } catch (e) {
          // A storage problem should not hide the AI result.
          debugPrint('Could not save AI scan history: $e');
        }
      }

      if (!mounted) return;

      setState(() {
        if (aiData.containsKey('_requestError')) {
          _error = aiData['_requestError'].toString();
        } else {
          _result = aiData;
        }

        if (linkData.containsKey('_requestError')) {
          _linkError = linkData['_requestError'].toString();
        } else {
          _linkResult = linkData;
        }

        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Unexpected analysis error: $e');

      if (!mounted) return;

      setState(() {
        _error = l10n.errUnexpected;
        _isLoading = false;
      });
    }
  }

  // ---------------- COLORS AND LABELS ----------------

  Color _riskColor(String level) {
    switch (level.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange.shade800;
      case 'low':
        return Colors.green.shade700;
      default:
        return Colors.blueGrey;
    }
  }

  String _aiRiskLabel(AppLocalizations l10n, String risk) {
    switch (risk.toLowerCase()) {
      case 'high':
        return l10n.aiRiskHigh;
      case 'medium':
        return l10n.aiRiskMedium;
      case 'low':
        return l10n.aiRiskLow;
      default:
        return l10n.aiRiskUnknown;
    }
  }

  String _platformLabel(AppLocalizations l10n, String value) {
    switch (value) {
      case 'WhatsApp':
        return l10n.platformWhatsApp;
      case 'SMS':
        return l10n.platformSms;
      case 'Email':
        return l10n.platformEmail;
      default:
        return l10n.platformOther;
    }
  }

  Color _linkColor(String status) {
    switch (status.toLowerCase()) {
      case 'listed':
        return Colors.red;
      case 'not_found':
        return Colors.orange.shade800;
      case 'error':
        return Colors.red.shade700;
      default:
        return Colors.blueGrey;
    }
  }

  IconData _linkIcon(String status) {
    switch (status.toLowerCase()) {
      case 'listed':
        return Icons.gpp_bad;
      case 'not_found':
        return Icons.help_outline;
      case 'error':
        return Icons.error_outline;
      default:
        return Icons.link;
    }
  }

  String _linkStatusLabel(AppLocalizations l10n, String status) {
    switch (status.toLowerCase()) {
      case 'listed':
        return l10n.linkStatusListed;
      case 'not_found':
        return l10n.linkStatusNotFound;
      case 'error':
        return l10n.linkStatusError;
      default:
        return l10n.linkStatusUnknown;
    }
  }

  String _linkMessage(
    AppLocalizations l10n,
    String status,
    String? backendMessage,
  ) {
    switch (status.toLowerCase()) {
      case 'listed':
        return l10n.linkMsgListed;
      case 'not_found':
        return l10n.linkMsgNotFound;
      default:
        return (backendMessage == null || backendMessage.isEmpty)
            ? l10n.linkNoDetails
            : backendMessage;
    }
  }

  // Rule-engine reasons are translated by their id.
  String _signalTitle(AppLocalizations l10n, RiskSignal s) {
    switch (s.id) {
      case 'otp_request':
        return l10n.sigOtpRequestTitle;
      case 'urgency':
        return l10n.sigUrgencyTitle;
      case 'kyc_update':
        return l10n.sigKycUpdateTitle;
      case 'account_threat':
        return l10n.sigAccountThreatTitle;
      case 'digital_arrest':
        return l10n.sigDigitalArrestTitle;
      case 'upi_refund_trick':
        return l10n.sigUpiRefundTitle;
      case 'fake_job':
        return l10n.sigFakeJobTitle;
      case 'prize_lottery':
        return l10n.sigPrizeLotteryTitle;
      case 'courier_customs':
        return l10n.sigCourierCustomsTitle;
      case 'loan_offer':
        return l10n.sigLoanOfferTitle;
      case 'loan_harassment':
        return l10n.sigLoanHarassmentTitle;
      case 'upfront_fee':
        return l10n.sigUpfrontFeeTitle;
      case 'remote_access_app':
        return l10n.sigRemoteAccessTitle;
      case 'apk_file':
        return l10n.sigApkFileTitle;
      case 'link_shortener':
        return l10n.sigLinkShortenerTitle;
      case 'ip_address_link':
        return l10n.sigIpAddressLinkTitle;
      default:
        return s.title;
    }
  }

  String _signalDesc(AppLocalizations l10n, RiskSignal s) {
    switch (s.id) {
      case 'otp_request':
        return l10n.sigOtpRequestDesc;
      case 'urgency':
        return l10n.sigUrgencyDesc;
      case 'kyc_update':
        return l10n.sigKycUpdateDesc;
      case 'account_threat':
        return l10n.sigAccountThreatDesc;
      case 'digital_arrest':
        return l10n.sigDigitalArrestDesc;
      case 'upi_refund_trick':
        return l10n.sigUpiRefundDesc;
      case 'fake_job':
        return l10n.sigFakeJobDesc;
      case 'prize_lottery':
        return l10n.sigPrizeLotteryDesc;
      case 'courier_customs':
        return l10n.sigCourierCustomsDesc;
      case 'loan_offer':
        return l10n.sigLoanOfferDesc;
      case 'loan_harassment':
        return l10n.sigLoanHarassmentDesc;
      case 'upfront_fee':
        return l10n.sigUpfrontFeeDesc;
      case 'remote_access_app':
        return l10n.sigRemoteAccessDesc;
      case 'apk_file':
        return l10n.sigApkFileDesc;
      case 'link_shortener':
        return l10n.sigLinkShortenerDesc;
      case 'ip_address_link':
        return l10n.sigIpAddressLinkDesc;
      default:
        return s.explanation;
    }
  }

  List<String> _stringList(dynamic value) {
    if (value is! List) return [];
    return value.map((item) => item.toString()).toList();
  }

  // ---------------- SHARED LOOK HELPERS ----------------

  // White rounded card with a soft purple shadow (replaces plain Card).
  Widget _cardShell({required Widget child}) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: _purple.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        const SizedBox(width: 0),
        Icon(icon, color: _purple, size: 22),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: _dark,
            ),
          ),
        ),
      ],
    );
  }

  Widget _bulletList(List<String> items, {bool numbered = false}) {
    if (items.isEmpty) {
      return Text(
        AppLocalizations.of(context).noDetails,
        style: const TextStyle(color: Colors.grey),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(items.length, (index) {
        return Padding(
          padding: const EdgeInsets.only(top: 9),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (numbered)
                CircleAvatar(
                  radius: 11,
                  backgroundColor: _chipLavender,
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: _purple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              else
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 19,
                  color: Colors.deepOrange,
                ),
              const SizedBox(width: 9),
              Expanded(child: Text(items[index])),
            ],
          ),
        );
      }),
    );
  }

  // Shield with a check and a magnifier, drawn with widgets (no image needed).
  Widget _searchShield() {
    return SizedBox(
      width: 104,
      height: 112,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.shield_rounded, size: 100, color: Color(0xFF7B52F0)),
          const Padding(
            padding: EdgeInsets.only(bottom: 4),
            child: Icon(Icons.check_rounded, size: 54, color: Colors.white),
          ),
          Positioned(
            bottom: 0,
            right: -4,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: _purple, width: 3),
              ),
              child: const Icon(Icons.search, color: _purple, size: 24),
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroCard(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF9F6FF), Color(0xFFE4D9FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: _purple.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.checkerHeading,
                  style: const TextStyle(
                    fontSize: 27,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    color: _dark,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.checkerSubheading,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.35,
                    color: _bodyText,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: 100,
                  height: 3,
                  decoration: BoxDecoration(
                    color: _purple,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _searchShield(),
        ],
      ),
    );
  }

  Widget _alertBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4A24C4), _dark],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _purple.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Row(
        children: [
          GlowingBulb(size: 36),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Stay Alert! Think Before You Click.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Scammers often use urgency and fear to trick you.',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          SizedBox(width: 8),
          SecureShield(size: 40),
        ],
      ),
    );
  }

  Widget _footerNote() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: const Row(
        children: [
          Icon(Icons.info, color: _purple, size: 18),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'This page helps you stay safe. Always verify before you share '
              'personal information or click on suspicious links.',
              style: TextStyle(fontSize: 12, color: _bodyText),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _fieldDecoration({String? hint, Widget? prefix, Color? fill}) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color),
    );

    return InputDecoration(
      hintText: hint,
      prefixIcon: prefix,
      filled: true,
      fillColor: fill ?? Colors.white,
      alignLabelWithHint: true,
      counterStyle: const TextStyle(color: _bodyText),
      border: border(const Color(0xFFD9CCFF)),
      enabledBorder: border(const Color(0xFFD9CCFF)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _purple, width: 2),
      ),
    );
  }

  // ---------------- COMBINED VERDICT ----------------

  Widget _buildVerdict() {
    final l10n = AppLocalizations.of(context);
    final rule = _ruleResult!;

    final dynamic rawScore = _result?['score'];
    final int? aiScore = rawScore is num ? rawScore.toInt() : null;

    final dynamic rawLinks = _linkResult?['results'];
    final bool linkListed =
        rawLinks is List &&
        rawLinks.whereType<Map>().any(
          (item) => item['status']?.toString().toLowerCase() == 'listed',
        );

    final verdict = computeVerdict(
      rule: rule,
      aiScore: aiScore,
      linkListed: linkListed,
    );

    final sorted = [...rule.signals]
      ..sort((a, b) => b.weight.compareTo(a.weight));

    final reasons = <String>[
      if (linkListed) l10n.verdictLinkListed,
      ...sorted.take(3).map((s) => _signalTitle(l10n, s)),
    ].take(3).toList();

    if (reasons.isEmpty) {
      reasons.addAll(_stringList(_result?['indicators']).take(2));
    }

    return VerdictCard(verdict: verdict, reasons: reasons);
  }

  // ---------------- RULE CHECK RESULT ----------------

  Color _ruleColor(RiskLevel level) => switch (level) {
    RiskLevel.high => Colors.red,
    RiskLevel.medium => Colors.orange.shade800,
    RiskLevel.low => Colors.green.shade700,
  };

  String _ruleLabel(AppLocalizations l10n, RiskLevel level) => switch (level) {
    RiskLevel.high => l10n.ruleHighRisk,
    RiskLevel.medium => l10n.ruleMediumRisk,
    RiskLevel.low => l10n.ruleLowRisk,
  };

  Widget _buildRuleResult() {
    final l10n = AppLocalizations.of(context);
    final rule = _ruleResult!;
    final bool noSignals = rule.signals.isEmpty;
    final Color color = noSignals ? Colors.blueGrey : _ruleColor(rule.level);

    final IconData icon = noSignals
        ? Icons.info_outline
        : rule.level == RiskLevel.high
        ? Icons.gpp_bad
        : rule.level == RiskLevel.medium
        ? Icons.warning_amber_rounded
        : Icons.info_outline;

    // Collapsed header shows the title + verdict; tap to see the details.
    return _cardShell(
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          shape: const Border(),
          collapsedShape: const Border(),
          leading: const Icon(Icons.bolt, color: _purple, size: 34),
          title: Text(
            l10n.ruleTitle,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: _dark,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(
                l10n.ruleSubtitle,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(icon, size: 30, color: color),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      noSignals
                          ? l10n.ruleNoSignals
                          : _ruleLabel(l10n, rule.level),
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.ruleScore,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${rule.score}/100',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: rule.score / 100,
              minHeight: 10,
              borderRadius: BorderRadius.circular(8),
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
            ),
            if (!noSignals) ...[
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerLeft,
                child: _sectionTitle(
                  l10n.ruleWhy,
                  Icons.warning_amber_rounded,
                ),
              ),
              ...rule.signals.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _signalTitle(l10n, s),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _signalDesc(l10n, s),
                          style: const TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            const Divider(),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.ruleDisclaimer,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- AI RESULT ----------------

  Widget _buildAiResult() {
    final l10n = AppLocalizations.of(context);
    final result = _result!;

    final risk = result['riskLevel']?.toString() ?? 'Unknown';
    final color = _riskColor(risk);
    final score = result['score'];

    final scoreValue = score is num
        ? score.toDouble().clamp(0.0, 100.0).toDouble()
        : 0.0;

    final scamTypes = _stringList(result['scamTypes']);
    final indicators = _stringList(result['indicators']);
    final recommendations = _stringList(result['recommendations']);

    return _cardShell(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle(l10n.aiTitle, Icons.auto_awesome),
            const SizedBox(height: 18),
            Row(
              children: [
                Icon(
                  risk.toLowerCase() == 'high'
                      ? Icons.gpp_bad
                      : risk.toLowerCase() == 'medium'
                      ? Icons.warning_amber_rounded
                      : Icons.verified_user_outlined,
                  size: 46,
                  color: color,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _aiRiskLabel(l10n, risk),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      Text(
                        l10n.selectedSource(
                          _platformLabel(l10n, _selectedPlatform),
                        ),
                        style: const TextStyle(color: _bodyText),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.aiRiskScore,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  score == null ? l10n.notAvailable : '$score/100',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: scoreValue / 100,
              minHeight: 10,
              borderRadius: BorderRadius.circular(8),
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 18),
              child: Divider(height: 1),
            ),
            const SizedBox(height: 16),
            _sectionTitle(l10n.aiSummary, Icons.description_outlined),
            const SizedBox(height: 8),
            Text(
              '${result['summary'] ?? l10n.noSummary}',
              style: const TextStyle(height: 1.35),
            ),
            if (scamTypes.isNotEmpty) ...[
              const SizedBox(height: 20),
              _sectionTitle(l10n.aiCategories, Icons.category_outlined),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: scamTypes.map((type) {
                  return Chip(
                    avatar: const Icon(
                      Icons.flag_outlined,
                      size: 17,
                      color: _purple,
                    ),
                    label: Text(scamTypeLabel(l10n, type)),
                    backgroundColor: _chipLavender,
                    side: const BorderSide(color: Color(0xFFD9CCFF)),
                    shape: const StadiumBorder(),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 22),
            _sectionTitle(l10n.aiWarningSigns, Icons.warning_amber_rounded),
            _bulletList(indicators),
            const SizedBox(height: 22),
            _sectionTitle(
              l10n.aiRecommendations,
              Icons.health_and_safety_outlined,
            ),
            _bulletList(recommendations, numbered: true),
            const SizedBox(height: 12),
            const Divider(),
            Row(
              children: [
                const Icon(Icons.check_circle_outline, color: Colors.green),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.aiSavedNote,
                    style: const TextStyle(color: Colors.green, fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- LINK RESULTS ----------------

  Widget _buildLinkResults() {
    final l10n = AppLocalizations.of(context);
    final data = _linkResult!;
    final dynamic rawResults = data['results'];

    final links = rawResults is List
        ? rawResults.whereType<Map>().toList()
        : <Map>[];

    final totalLinks = data['totalLinks'] is num
        ? (data['totalLinks'] as num).toInt()
        : links.length;

    return _cardShell(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle(l10n.linkTitle, Icons.travel_explore),
            const SizedBox(height: 8),
            Text(
              totalLinks == 0
                  ? l10n.linkNone
                  : l10n.linkCount(totalLinks.toString()),
              style: const TextStyle(color: Colors.grey),
            ),
            if (links.isEmpty && totalLinks == 0) ...[
              const SizedBox(height: 12),
              Text(l10n.linkNoneDetail),
            ],
            ...links.map((item) {
              final url = item['url']?.toString() ?? l10n.linkUnknownUrl;
              final status = item['status']?.toString() ?? 'unknown';
              final message = _linkMessage(
                l10n,
                status,
                item['message']?.toString(),
              );
              final color = _linkColor(status);
              final urlStatus = item['urlStatus']?.toString();
              final reference = item['reference']?.toString();

              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _lavender,
                  border: Border.all(color: const Color(0xFFD9CCFF)),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(_linkIcon(status), color: color, size: 25),
                        const SizedBox(width: 9),
                        Expanded(
                          child: SelectableText(
                            url,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _linkStatusLabel(l10n, status),
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(message),
                    if (urlStatus != null) ...[
                      const SizedBox(height: 6),
                      Text(l10n.linkUrlStatus(urlStatus)),
                    ],
                    if (reference != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        l10n.linkReference(reference),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ],
                ),
              );
            }),
            if (data['skippedLinks'] is num &&
                (data['skippedLinks'] as num) > 0) ...[
              const SizedBox(height: 12),
              Text(
                l10n.linkSkipped(data['skippedLinks'].toString()),
                style: const TextStyle(color: Colors.orange),
              ),
            ],
            const SizedBox(height: 18),
            const Divider(),
            Text(
              l10n.linkDisclaimer,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- DISPOSE ----------------

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  // ---------------- SCREEN UI ----------------

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.checkerTitle,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: _dark,
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_dark, _purple],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 14),
            child: SecureShield(size: 24),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF1ECFF), Color(0xFFE2D7FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _heroCard(l10n),
                const SizedBox(height: 16),
                _cardShell(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: _purple,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.chat_bubble,
                                color: Colors.white,
                                size: 19,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l10n.checkerWhereReceived,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: _dark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedPlatform,
                          decoration: _fieldDecoration(
                            prefix: const Icon(
                              Icons.forum_outlined,
                              color: _purple,
                            ),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'WhatsApp',
                              child: Text(l10n.platformWhatsApp),
                            ),
                            DropdownMenuItem(
                              value: 'SMS',
                              child: Text(l10n.platformSms),
                            ),
                            DropdownMenuItem(
                              value: 'Email',
                              child: Text(l10n.platformEmail),
                            ),
                            DropdownMenuItem(
                              value: 'Other',
                              child: Text(l10n.platformOther),
                            ),
                          ],
                          onChanged: _isLoading
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setState(() {
                                      _selectedPlatform = value;
                                    });
                                  }
                                },
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            const Icon(
                              Icons.edit_note,
                              color: _purple,
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.checkerPasteLabel,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: _dark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _messageController,
                          maxLines: 7,
                          maxLength: 10000,
                          decoration: _fieldDecoration(
                            hint: l10n.checkerPasteHint,
                            fill: _lavender,
                          ),
                        ),
                        const SizedBox(height: 10),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF7B52F0), _dark],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: _purple.withValues(alpha: 0.35),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: SizedBox(
                            height: 54,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _analyzeMessage,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                disabledBackgroundColor: Colors.transparent,
                                foregroundColor: Colors.white,
                                disabledForegroundColor: Colors.white70,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _isLoading
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(Icons.search),
                                  const SizedBox(width: 10),
                                  Flexible(
                                    child: Text(
                                      _isLoading
                                          ? l10n.analyzingButton
                                          : l10n.analyzeButton,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Icon(Icons.arrow_forward),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (_isLoading) ...[
                          const SizedBox(height: 14),
                          const LinearProgressIndicator(
                            color: _purple,
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: Text(
                              l10n.analyzingNote,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Card(
                    color: Colors.red.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        l10n.errAiPrefix(_error!),
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ),
                ],
                if (_linkError != null) ...[
                  const SizedBox(height: 12),
                  Card(
                    color: Colors.orange.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        l10n.errLinkPrefix(_linkError!),
                        style: TextStyle(color: Colors.orange.shade900),
                      ),
                    ),
                  ),
                ],
                if (!_isLoading && _ruleResult != null) ...[
                  const SizedBox(height: 16),
                  _buildVerdict(),
                ],
                if (_ruleResult != null) ...[
                  const SizedBox(height: 16),
                  _buildRuleResult(),
                ],
                if (_result != null) ...[
                  const SizedBox(height: 16),
                  _buildAiResult(),
                ],
                if (_linkResult != null) ...[
                  const SizedBox(height: 16),
                  _buildLinkResults(),
                ],
                const SizedBox(height: 16),
                _alertBanner(),
                const SizedBox(height: 12),
                _footerNote(),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}