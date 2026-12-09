import 'dart:convert';
import 'app_icons.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:scam_sathi/l10n/app_localizations.dart';

import 'config.dart';
import 'scan_history_screen.dart';
import 'scan_history_storage.dart';
import 'services/report_service.dart';

// Look-only constants (same as the other screens).
const Color _purple = Color(0xFF5B2FD6);
const Color _dark = Color(0xFF1E0A4D);
const Color _lavender = Color(0xFFF1ECFF);
const Color _bodyText = Color(0xFF3B2A6B);
const Color _fieldBorder = Color(0xFFD9CCFF);

// ---------------- LOCAL LINK CHECKS ----------------

const Set<String> _shorteners = {
  'bit.ly', 'tinyurl.com', 't.co', 'goo.gl', 'is.gd', 'cutt.ly',
  'rebrand.ly', 'shorturl.at', 'tiny.cc', 'ow.ly', 'buff.ly', 'rb.gy',
  't.ly', 'v.gd', 'shorte.st', 'bl.ink',
};

const Set<String> _riskyTlds = {
  'xyz', 'top', 'click', 'link', 'buzz', 'icu', 'vip', 'work', 'rest',
  'monster', 'cfd', 'sbs', 'cyou', 'loan', 'live', 'gq', 'tk', 'ml', 'cf',
  'ga', 'zip', 'mov',
};

const List<String> _scamWords = [
  'verify', 'login', 'secure', 'update', 'kyc', 'otp', 'refund', 'reward',
  'prize', 'claim', 'bonus', 'gift', 'lottery', 'winner', 'recharge',
  'suspend', 'blocked', 'unlock', 'confirm',
];

class _Brand {
  final String name;
  final String keyword;
  final List<String> domains;
  const _Brand(this.name, this.keyword, this.domains);
}

// Starter list. Add more brands and official domains as you like.
const List<_Brand> _brands = [
  _Brand('SBI', 'sbi', [
    'sbi.co.in', 'onlinesbi.sbi', 'onlinesbi.com', 'bank.sbi', 'sbicard.com',
    'sbilife.co.in', 'sbimf.com',
  ]),
  _Brand('HDFC Bank', 'hdfc', [
    'hdfcbank.com', 'hdfc.com', 'hdfclife.com', 'hdfcsec.com', 'hdfcergo.com',
    'hdfcfund.com',
  ]),
  _Brand('ICICI Bank', 'icici', [
    'icicibank.com', 'icicidirect.com', 'iciciprulife.com', 'icicilombard.com',
    'icicipruamc.com',
  ]),
  _Brand('Axis Bank', 'axis', ['axisbank.com', 'axismf.com']),
  _Brand('Kotak', 'kotak', ['kotak.com']),
  _Brand('Paytm', 'paytm', ['paytm.com', 'paytmbank.com']),
  _Brand('PhonePe', 'phonepe', ['phonepe.com']),
  _Brand('Amazon', 'amazon', [
    'amazon.in', 'amazon.com', 'amazon.co.uk', 'amazon.de', 'amazon.ca',
    'amazonaws.com', 'amazonpay.in', 'amazon.jobs',
  ]),
  _Brand('Flipkart', 'flipkart', ['flipkart.com']),
  _Brand('IRCTC', 'irctc', ['irctc.co.in', 'irctc.com']),
  _Brand('Aadhaar (UIDAI)', 'aadhaar', ['uidai.gov.in']),
  _Brand('Aadhaar (UIDAI)', 'aadhar', ['uidai.gov.in']),
  _Brand('Jio', 'jio', [
    'jio.com', 'jiomart.com', 'jiosaavn.com', 'jiocinema.com',
  ]),
  _Brand('Airtel', 'airtel', ['airtel.in', 'airtel.com', 'airtelbank.com']),
  _Brand('WhatsApp', 'whatsapp', ['whatsapp.com', 'whatsapp.net', 'wa.me']),
];

class _Signal {
  final String title;
  final String desc;
  final int weight;
  const _Signal(this.title, this.desc, this.weight);
}

bool _isOfficial(String host, List<String> domains) =>
    domains.any((d) => host == d || host.endsWith('.$d'));

List<_Signal> _analyzeUrl(Uri uri) {
  final signals = <_Signal>[];
  final host = uri.host.toLowerCase();
  final bareHost = host.startsWith('www.') ? host.substring(4) : host;
  final labels = host.split('.');
  final tld = labels.last;
  final tokens =
      host.split(RegExp(r'[.\-]')).where((t) => t.isNotEmpty).toList();
  final lowerPath = uri.path.toLowerCase();
  final fullText = '$host $lowerPath ${uri.query.toLowerCase()}';

  if (uri.scheme == 'http') {
    signals.add(const _Signal(
      'Not a secure connection',
      'The link starts with http, not https, so the connection is not encrypted.',
      15,
    ));
  }

  if (RegExp(r'^\d{1,3}(\.\d{1,3}){3}$').hasMatch(host)) {
    signals.add(const _Signal(
      'Uses a number address',
      'Real websites use names, not raw IP addresses. Scammers use them to hide who owns the page.',
      40,
    ));
  }

  if (uri.userInfo.isNotEmpty) {
    signals.add(const _Signal(
      'Hidden "@" trick',
      'Everything before the @ is ignored by the browser. This is used to make a fake link look real.',
      40,
    ));
  }

  if (host.contains('xn--') || host.runes.any((r) => r > 127)) {
    signals.add(const _Signal(
      'Look-alike characters',
      'The web address uses unusual characters that can imitate a real website.',
      35,
    ));
  }

  if (_shorteners.contains(bareHost)) {
    signals.add(const _Signal(
      'Shortened link',
      'A short link hides the real destination. Open it only if you trust the sender.',
      30,
    ));
  }

  if (_riskyTlds.contains(tld)) {
    signals.add(_Signal(
      'Unusual domain ending',
      'Addresses ending in .$tld are cheap to buy and often used for throwaway scam sites.',
      20,
    ));
  }

  if (labels.length >= 5) {
    signals.add(const _Signal(
      'Too many sub-parts',
      'The address has many dots, a common trick to make it look like a trusted website.',
      20,
    ));
  }

  if ('-'.allMatches(host).length >= 3) {
    signals.add(const _Signal(
      'Many hyphens in the name',
      'Long hyphenated names such as bank-kyc-update-now are typical of fake sites.',
      20,
    ));
  }

  if (uri.hasPort && uri.port != 80 && uri.port != 443) {
    signals.add(const _Signal(
      'Unusual port number',
      'Normal websites rarely use a custom port in their address.',
      15,
    ));
  }

  if (lowerPath.endsWith('.apk') || lowerPath.endsWith('.exe')) {
    signals.add(const _Signal(
      'Downloads an app file',
      'The link downloads an .apk or .exe file. Never install apps from links sent to you.',
      45,
    ));
  }

  final hits = _scamWords.where((w) => fullText.contains(w)).toList();
  if (hits.length >= 2) {
    signals.add(_Signal(
      'Scam-style words in the address',
      'The address contains words like ${hits.take(3).join(', ')}, which scammers use to create pressure.',
      25,
    ));
  }

  for (final b in _brands) {
    final mentioned =
        tokens.contains(b.keyword) ||
        (b.keyword.length >= 5 && host.contains(b.keyword));
    if (mentioned && !_isOfficial(host, b.domains)) {
      signals.add(_Signal(
        'Pretends to be a known brand',
        'The address mentions ${b.name} but does not look like its official website.',
        45,
      ));
      break;
    }
  }

  return signals;
}

// ---------------- RESULT MODELS ----------------

enum _Level { listed, high, medium, low, unknown }

class _UrlhausResult {
  final String status;
  final String message;
  final bool failed;
  const _UrlhausResult({
    required this.status,
    required this.message,
    required this.failed,
  });
}

class _LinkReport {
  final String url;
  final List<_Signal> signals;
  final int score;
  final _Level level;
  final _UrlhausResult urlhaus;
  final int? communityTotal; // null means the check was unavailable
  const _LinkReport({
    required this.url,
    required this.signals,
    required this.score,
    required this.level,
    required this.urlhaus,
    required this.communityTotal,
  });
}

Color _levelColor(_Level l) => switch (l) {
      _Level.listed => Colors.red,
      _Level.high => Colors.red,
      _Level.medium => Colors.orange.shade800,
      _Level.low => Colors.green.shade700,
      _Level.unknown => Colors.blueGrey,
    };

IconData _levelIcon(_Level l) => switch (l) {
      _Level.listed => Icons.gpp_bad,
      _Level.high => Icons.gpp_bad,
      _Level.medium => Icons.warning_amber_rounded,
      _Level.low => Icons.verified_user_outlined,
      _Level.unknown => Icons.help_outline,
    };

String _levelTitle(_Level l) => switch (l) {
      _Level.listed => 'Known Dangerous Link',
      _Level.high => 'High Risk',
      _Level.medium => 'Looks Suspicious',
      _Level.low => 'No Obvious Red Flags',
      _Level.unknown => 'Could Not Fully Verify',
    };

String _levelSummary(_Level l) => switch (l) {
      _Level.listed =>
        'This link is listed as a malware website. Do not open it.',
      _Level.high =>
        'This link has several scam warning signs. Do not open it or enter any details.',
      _Level.medium =>
        'This link has some warning signs. Verify it through the official app or website before opening.',
      _Level.low =>
        'We found no known threats and no obvious warning signs. This is not a guarantee that the link is safe.',
      _Level.unknown =>
        'The threat database could not be reached, and no obvious warning signs were found. Treat the link with care.',
    };

// ---------------- SCREEN ----------------

class LinkCheckerScreen extends StatefulWidget {
  const LinkCheckerScreen({super.key});

  @override
  State<LinkCheckerScreen> createState() => _LinkCheckerScreenState();
}

class _LinkCheckerScreenState extends State<LinkCheckerScreen> {
  final TextEditingController _urlController = TextEditingController();

  bool _loading = false;
  String? _error;
  _LinkReport? _report;
  bool _historyFailed = false;

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  // Finds the first link if the user pasted a whole message.
  String _extractUrl(String input) {
    final text = input.trim();
    final match = RegExp(
      r'(https?://[^\s]+|www\.[^\s]+)',
      caseSensitive: false,
    ).firstMatch(text);
    if (match == null) return text;
    return match.group(0)!.replaceAll(RegExp(r'[)\].,;!?]+$'), '');
  }

  Future<_UrlhausResult> _checkUrlhaus(String url) async {
    try {
      final response = await http
          .post(
            Uri.parse('$apiBase/check'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'url': url}),
          )
          .timeout(const Duration(seconds: 25));

      final decoded = jsonDecode(response.body);
      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded is Map<String, dynamic>) {
        final status = decoded['status']?.toString() ?? 'error';
        final message = decoded['message']?.toString() ?? '';
        final ok = status == 'listed' || status == 'not_found';
        return _UrlhausResult(status: status, message: message, failed: !ok);
      }
    } catch (e) {
      debugPrint('URLhaus check error: $e');
    }
    return const _UrlhausResult(status: 'error', message: '', failed: true);
  }

  Future<int?> _checkCommunity(String url) async {
    try {
      final result = await ReportService.check('link', url).timeout(
        const Duration(seconds: 15),
      );
      return result.total;
    } catch (e) {
      debugPrint('Community check error: $e');
      return null;
    }
  }

  Future<bool> _saveHistory(_LinkReport r) async {
    String? status;
    if (r.level == _Level.listed) {
      status = 'listed';
    } else if (r.level == _Level.high) {
      status = 'high';
    } else if (r.level == _Level.medium) {
      status = 'medium';
    } else if (!r.urlhaus.failed) {
      status = 'not_found';
    }

    // Failed checks are not saved, so they never show up as "safe".
    if (status == null) return true;

    final String message;
    if (r.level == _Level.listed && r.urlhaus.message.isNotEmpty) {
      message = r.urlhaus.message;
    } else if (r.signals.isEmpty) {
      message = 'Not found in URLhaus and no suspicious patterns found.';
    } else {
      message = r.signals.map((s) => s.title).join(', ');
    }

    try {
      await ScanHistoryStorage.addRecord(
        ScanRecord(
          url: r.url,
          status: status,
          message: message,
          timestamp: DateTime.now(),
          type: 'link',
          score: (r.level == _Level.low || r.level == _Level.unknown)
              ? null
              : r.score,
        ),
      );
      return true;
    } catch (e) {
      debugPrint('Could not save link scan: $e');
      return false;
    }
  }

  Future<void> _checkUrl() async {
    var entered = _extractUrl(_urlController.text);

    if (entered.isEmpty) {
      setState(() {
        _error = 'Please enter a URL.';
        _report = null;
      });
      return;
    }

    if (!entered.contains('://')) {
      entered = 'https://$entered';
    }

    final uri = Uri.tryParse(entered);

    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        !uri.host.contains('.') ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      setState(() {
        _error = 'Please enter a valid HTTP or HTTPS URL.';
        _report = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _report = null;
      _historyFailed = false;
    });

    final url = uri.toString();

    // Both online checks run at the same time.
    final urlhausFuture = _checkUrlhaus(url);
    final communityFuture = _checkCommunity(url);
    final urlhaus = await urlhausFuture;
    final community = await communityFuture;

    final signals = _analyzeUrl(uri);
    final listed = urlhaus.status == 'listed';

    if (listed) {
      signals.insert(
        0,
        const _Signal(
          'Listed in a malware database',
          'URLhaus lists this link as a website that spreads malware.',
          100,
        ),
      );
    }

    if (community != null && community > 0) {
      signals.add(_Signal(
        'Reported by the community',
        community == 1
            ? '1 person has reported this link as a scam.'
            : '$community people have reported this link as a scam.',
        community >= 3 ? 60 : 35,
      ));
    }

    final score = signals
        .fold<int>(0, (sum, s) => sum + s.weight)
        .clamp(0, 100)
        .toInt();

    final _Level level;
    if (listed) {
      level = _Level.listed;
    } else if (score >= 60) {
      level = _Level.high;
    } else if (score >= 30) {
      level = _Level.medium;
    } else if (urlhaus.failed) {
      level = _Level.unknown;
    } else {
      level = _Level.low;
    }

    final report = _LinkReport(
      url: url,
      signals: signals,
      score: score,
      level: level,
      urlhaus: urlhaus,
      communityTotal: community,
    );

    final saved = await _saveHistory(report);

    if (!mounted) return;

    setState(() {
      _report = report;
      _historyFailed = !saved;
      _loading = false;
    });
  }

  // ---------------- SHARED LOOK HELPERS ----------------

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

  Widget _statusChip(IconData icon, Color color, String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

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
            child: Icon(Icons.link_rounded, size: 52, color: Colors.white),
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
              child: const Icon(Icons.travel_explore, color: _purple, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroCard() {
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
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Check a suspicious link',
                  style: TextStyle(
                    fontSize: 27,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    color: _dark,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Paste a link or a whole message. We check threat databases and common scam tricks.',
                  style: TextStyle(fontSize: 14, height: 1.35, color: _bodyText),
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

  // ---------------- INPUT CARD ----------------

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );

  Widget _inputCard() {
    return _cardShell(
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
                  child: const Icon(Icons.link, color: Colors.white, size: 19),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Paste the link you received',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: _dark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _urlController,
              keyboardType: TextInputType.multiline,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'https://example.com',
                labelText: 'Website URL',
                prefixIcon: const Icon(Icons.travel_explore, color: _purple),
                filled: true,
                fillColor: _lavender,
                alignLabelWithHint: true,
                labelStyle: const TextStyle(color: _bodyText),
                floatingLabelStyle: const TextStyle(
                  color: _purple,
                  fontWeight: FontWeight.w600,
                ),
                border: _border(_fieldBorder),
                enabledBorder: _border(_fieldBorder),
                focusedBorder: _border(_purple, 2),
              ),
            ),
            const SizedBox(height: 14),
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
                  onPressed: _loading ? null : _checkUrl,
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
                      _loading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.verified_user),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          _loading ? 'Checking...' : 'Check URL',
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
            if (_loading) ...[
              const SizedBox(height: 14),
              const LinearProgressIndicator(
                color: _purple,
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text(
                  'Checking threat databases and the link itself...',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ---------------- RESULT CARDS ----------------

  Widget _verdictCard(_LinkReport r) {
    final color = _levelColor(r.level);

    return _cardShell(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Link Check Result', Icons.travel_explore),
            const SizedBox(height: 18),
            Row(
              children: [
                Icon(_levelIcon(r.level), size: 46, color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _levelTitle(r.level),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Risk score',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${r.score}/100',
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
              value: r.score / 100,
              minHeight: 10,
              borderRadius: BorderRadius.circular(8),
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _lavender,
                border: Border.all(color: _fieldBorder),
                borderRadius: BorderRadius.circular(14),
              ),
              child: SelectableText(
                r.url,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _levelSummary(r.level),
              style: const TextStyle(height: 1.35),
            ),
          ],
        ),
      ),
    );
  }

  Widget _signalsCard(_LinkReport r) {
    return _cardShell(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Why we flagged this', Icons.warning_amber_rounded),
            if (r.signals.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      color: Colors.green.shade700,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'No suspicious patterns found in this address.',
                      ),
                    ),
                  ],
                ),
              )
            else
              ...r.signals.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 20,
                        color: Colors.deepOrange,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              s.desc,
                              style: const TextStyle(color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _databasesCard(_LinkReport r) {
    final Widget urlhausRow;
    if (r.urlhaus.failed) {
      urlhausRow = _statusChip(
        Icons.error_outline,
        Colors.blueGrey,
        'URLhaus check is unavailable right now',
      );
    } else if (r.urlhaus.status == 'listed') {
      urlhausRow = _statusChip(
        Icons.gpp_bad,
        Colors.red,
        'Listed in URLhaus as a malware link',
      );
    } else {
      urlhausRow = _statusChip(
        Icons.help_outline,
        Colors.orange.shade800,
        'Not found in URLhaus',
      );
    }

    final total = r.communityTotal;
    final Widget communityRow;
    if (total == null) {
      communityRow = _statusChip(
        Icons.error_outline,
        Colors.blueGrey,
        'Community reports are unavailable right now',
      );
    } else if (total == 0) {
      communityRow = _statusChip(
        Icons.groups_outlined,
        Colors.green.shade700,
        'No community reports yet',
      );
    } else {
      communityRow = _statusChip(
        Icons.groups,
        total >= 3 ? Colors.red : Colors.orange.shade800,
        total == 1 ? 'Reported by 1 person' : 'Reported by $total people',
      );
    }

    return _cardShell(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Safety databases', Icons.storage_outlined),
            const SizedBox(height: 12),
            urlhausRow,
            const SizedBox(height: 10),
            communityRow,
            if (_historyFailed) ...[
              const SizedBox(height: 10),
              Text(
                'This scan could not be saved to history.',
                style: TextStyle(color: Colors.orange.shade900, fontSize: 12),
              ),
            ],
            const SizedBox(height: 14),
            const Divider(),
            const Text(
              'A link that is not in a database is not guaranteed safe. '
              'New scam links appear every day.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ScanHistoryScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.history, color: _purple),
                label: const Text(
                  'View Scan History',
                  style: TextStyle(color: _purple),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- SCREEN UI ----------------

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final report = _report;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.featureLinksTitle,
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
                _heroCard(),
                const SizedBox(height: 16),
                _inputCard(),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  _statusChip(Icons.error_outline, Colors.red, _error!),
                ],
                if (report != null) ...[
                  const SizedBox(height: 16),
                  _verdictCard(report),
                  const SizedBox(height: 16),
                  _signalsCard(report),
                  const SizedBox(height: 16),
                  _databasesCard(report),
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