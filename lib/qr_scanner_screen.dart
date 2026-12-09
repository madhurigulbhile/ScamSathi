import 'dart:async';
import 'dart:convert';
import 'app_icons.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:scam_sathi/l10n/app_localizations.dart';

import 'config.dart';
import 'scan_history_storage.dart';
import 'services/report_service.dart';

enum _QrKind { link, upi, text }

class _QrContent {
  final _QrKind kind;
  final String raw;
  final String? link;
  final String? upiId;
  final String? payeeName;
  final String? amount;

  const _QrContent({
    required this.kind,
    required this.raw,
    this.link,
    this.upiId,
    this.payeeName,
    this.amount,
  });
}

_QrContent _parseQr(String raw) {
  final text = raw.trim();
  final lower = text.toLowerCase();

  // UPI payment QR: upi://pay?pa=name@bank&pn=Name&am=100
  if (lower.startsWith('upi://')) {
    String? pa;
    String? pn;
    String? am;
    final uri = Uri.tryParse(text);
    if (uri != null) {
      pa = uri.queryParameters['pa'];
      pn = uri.queryParameters['pn'];
      am = uri.queryParameters['am'];
    } else {
      final match = RegExp(r'pa=([^&]+)').firstMatch(text);
      pa = match?.group(1);
    }
    pa = pa?.trim();
    return _QrContent(
      kind: _QrKind.upi,
      raw: text,
      upiId: (pa == null || pa.isEmpty) ? null : pa,
      payeeName: pn,
      amount: am,
    );
  }

  // Normal web link
  if (lower.startsWith('http://') || lower.startsWith('https://')) {
    final uri = Uri.tryParse(text);
    if (uri != null && uri.host.contains('.')) {
      return _QrContent(kind: _QrKind.link, raw: text, link: text);
    }
  }

  // Domain without http, like "example.com/offer"
  final domainLike = RegExp(
    r'^(www\.)?[a-z0-9-]+(\.[a-z0-9-]+)+(/\S*)?$',
    caseSensitive: false,
  );
  if (domainLike.hasMatch(text)) {
    return _QrContent(kind: _QrKind.link, raw: text, link: 'https://$text');
  }

  return _QrContent(kind: _QrKind.text, raw: text);
}

// Draws the four white scanner corners over the camera.
class _FramePainter extends CustomPainter {
  final Color color;
  const _FramePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    const len = 34.0;
    final r = Offset.zero & size;

    void corner(Offset c, double dx, double dy) {
      canvas.drawLine(c, c + Offset(dx * len, 0), paint);
      canvas.drawLine(c, c + Offset(0, dy * len), paint);
    }

    corner(r.topLeft, 1, 1);
    corner(r.topRight, -1, 1);
    corner(r.bottomLeft, 1, -1);
    corner(r.bottomRight, -1, -1);
  }

  @override
  bool shouldRepaint(covariant _FramePainter old) => old.color != color;
}

class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  // Look-only constants (same as the other checker screens).
  static const Color _purple = Color(0xFF5B2FD6);
  static const Color _dark = Color(0xFF1E0A4D);
  static const Color _lavender = Color(0xFFF1ECFF);
  static const Color _bodyText = Color(0xFF3B2A6B);

  final MobileScannerController _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  bool _handled = false;
  _QrContent? _content;
  bool _checking = false;

  String? _urlhausStatus;
  bool _urlhausFailed = false;

  int? _communityTotal;
  bool _communityFailed = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ---------------- LOGIC (unchanged) ----------------

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_handled) return;

    String? value;
    for (final barcode in capture.barcodes) {
      final v = barcode.rawValue;
      if (v != null && v.trim().isNotEmpty) {
        value = v;
        break;
      }
    }
    if (value == null) return;

    _handled = true;

    try {
      await _controller.stop();
    } catch (_) {}

    if (!mounted) return;

    final content = _parseQr(value);
    setState(() {
      _content = content;
      _checking = content.kind != _QrKind.text;
      _urlhausStatus = null;
      _urlhausFailed = false;
      _communityTotal = null;
      _communityFailed = false;
    });

    await _runChecks(content);
  }

   Future<void> _saveQrRecord({
    required String url,
    required String status,
    required String message,
  }) async {
    try {
      await ScanHistoryStorage.addRecord(
        ScanRecord(
          url: url,
          status: status,
          message: message,
          timestamp: DateTime.now(),
          type: 'qr',
        ),
      );
    } catch (_) {}
  }

  Future<void> _runChecks(_QrContent c) async {
    if (c.kind == _QrKind.link && c.link != null) {
      final urlhausFuture = _checkUrlhaus(c.link!);
      final communityFuture = _checkCommunity('link', c.link!);
      await urlhausFuture;
      await communityFuture;
    } else if (c.kind == _QrKind.upi) {
      final parts = <String>['UPI payment QR code.'];
      if ((c.payeeName ?? '').isNotEmpty) parts.add('Payee: ${c.payeeName}.');
      if ((c.amount ?? '').isNotEmpty) parts.add('Amount: ₹${c.amount}.');
      parts.add('Never scan a QR code to receive money.');
      await _saveQrRecord(
        url: c.upiId ?? c.raw,
        status: 'upi',
        message: parts.join(' '),
      );
      if (c.upiId != null) await _checkCommunity('upi', c.upiId!);
    } else {
      await _saveQrRecord(
        url: c.raw,
        status: 'text',
        message: 'Plain text QR code. It has no link or payment inside.',
      );
    }

    if (!mounted) return;
    setState(() => _checking = false);
  }
  Future<void> _checkUrlhaus(String link) async {
    String status = 'error';
    String message = 'Could not verify this URL.';
    bool failed = true;

    try {
      final response = await http
          .post(
            Uri.parse('$apiBase/check'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'url': link}),
          )
          .timeout(const Duration(seconds: 25));

      final decoded = jsonDecode(response.body);
      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded is Map<String, dynamic>) {
        status = decoded['status']?.toString() ?? 'error';
        message = decoded['message']?.toString() ?? message;
        failed = false;
      }
    } catch (_) {}

    // Save to scan history, same as the link checker does
    try {
      await ScanHistoryStorage.addRecord(
        ScanRecord(
          url: link,
          status: status,
          message: message,
          timestamp: DateTime.now(),
          type: 'qr',
        ),
      );
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _urlhausStatus = status;
      _urlhausFailed = failed;
    });
  }

  Future<void> _checkCommunity(String type, String value) async {
    try {
      final result = await ReportService.check(type, value);
      if (!mounted) return;
      setState(() => _communityTotal = result.total);
    } catch (_) {
      if (!mounted) return;
      setState(() => _communityFailed = true);
    }
  }

  Future<void> _scanAgain() async {
    setState(() {
      _content = null;
      _checking = false;
      _urlhausStatus = null;
      _urlhausFailed = false;
      _communityTotal = null;
      _communityFailed = false;
      _handled = false;
    });

    try {
      await _controller.start();
    } catch (_) {}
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

  Widget _scannerShield() {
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
              child: const Icon(
                Icons.qr_code_scanner,
                color: _purple,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroCard(AppLocalizations l) {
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
                  l.qrScanTitle,
                  style: const TextStyle(
                    fontSize: 27,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    color: _dark,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  l.qrPointCamera,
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
          _scannerShield(),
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
                  'Stay Alert! Think Before You Pay.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Never scan a QR code to receive money.',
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

  // A rounded colored result line, like "Reported by 3 users".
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

  // Lavender box for the scanned text, link, UPI ID, etc.
  Widget _valueBox(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _lavender,
        border: Border.all(color: const Color(0xFFD9CCFF)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );
  }

  // ---------------- CAMERA ----------------

  Widget _buildCamera(AppLocalizations l) {
    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(controller: _controller, onDetect: _onDetect),
        if (_content == null)
          const Positioned.fill(
            child: Padding(
              padding: EdgeInsets.all(34),
              child: CustomPaint(painter: _FramePainter(Colors.white)),
            ),
          ),
        ValueListenableBuilder<MobileScannerState>(
          valueListenable: _controller,
          builder: (context, state, _) {
            final error = state.error;
            if (error == null) return const SizedBox.shrink();

            final denied =
                error.errorCode == MobileScannerErrorCode.permissionDenied;

            return Container(
              color: _dark.withValues(alpha: 0.92),
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.no_photography_outlined,
                      color: Colors.white70,
                      size: 44,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      denied ? l.qrCameraDenied : l.qrCameraError,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        if (_content != null)
          Container(
            color: _dark.withValues(alpha: 0.6),
            child: const Center(
              child: Icon(
                Icons.check_circle_rounded,
                color: Colors.white,
                size: 76,
              ),
            ),
          ),
      ],
    );
  }

  // ---------------- CHECK ROWS ----------------

  Widget _communityRow(AppLocalizations l) {
    if (_communityFailed) {
      return _statusChip(Icons.error_outline, Colors.blueGrey, l.qrCheckFailed);
    }
    final total = _communityTotal;
    if (total == null) return const SizedBox.shrink();
    if (total == 0) {
      return _statusChip(
        Icons.groups_outlined,
        Colors.green.shade700,
        l.noReports,
      );
    }
    return _statusChip(
      Icons.groups,
      total >= 3 ? Colors.red : Colors.orange.shade800,
      l.reportedByCount(total),
    );
  }

  Widget _urlhausRow(AppLocalizations l) {
    if (_urlhausFailed) {
      return _statusChip(Icons.error_outline, Colors.blueGrey, l.qrCheckFailed);
    }
    switch (_urlhausStatus) {
      case 'listed':
        return _statusChip(Icons.gpp_bad, Colors.red, l.qrListed);
      case 'not_found':
        return _statusChip(
          Icons.help_outline,
          Colors.orange.shade800,
          l.qrNotListed,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  // ---------------- RESULT ----------------

  Widget _buildResult(AppLocalizations l, _QrContent c) {
    final String title;
    final IconData icon;
    switch (c.kind) {
      case _QrKind.link:
        title = l.qrKindLink;
        icon = Icons.link;
        break;
      case _QrKind.upi:
        title = l.qrKindUpi;
        icon = Icons.currency_rupee;
        break;
      case _QrKind.text:
        title = l.qrKindText;
        icon = Icons.text_snippet_outlined;
        break;
    }

    return _cardShell(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: _purple,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 21),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _dark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (c.kind == _QrKind.link)
              _valueBox(
                SelectableText(
                  c.link ?? c.raw,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            if (c.kind == _QrKind.upi) ...[
              _statusChip(
                Icons.warning_amber_rounded,
                Colors.red,
                l.qrUpiWarning,
              ),
              const SizedBox(height: 12),
              _valueBox(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (c.upiId != null)
                      SelectableText(
                        '${l.typeUpi}: ${c.upiId}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    if ((c.payeeName ?? '').isNotEmpty) ...[
                      const SizedBox(height: 6),
                      SelectableText('${l.qrPayee}: ${c.payeeName}'),
                    ],
                    if ((c.amount ?? '').isNotEmpty) ...[
                      const SizedBox(height: 6),
                      SelectableText('${l.qrAmount}: ₹${c.amount}'),
                    ],
                  ],
                ),
              ),
            ],
            if (c.kind == _QrKind.text) ...[
              _valueBox(SelectableText(c.raw)),
              const SizedBox(height: 12),
              _statusChip(
                Icons.info_outline,
                Colors.orange.shade800,
                l.qrTextWarning,
              ),
            ],
            if (_checking) ...[
              const SizedBox(height: 16),
              const LinearProgressIndicator(
                color: _purple,
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  l.qrChecking,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            ],
            if (c.kind == _QrKind.link) ...[
              const SizedBox(height: 12),
              _urlhausRow(l),
            ],
            if (c.kind != _QrKind.text) ...[
              const SizedBox(height: 10),
              _communityRow(l),
            ],
          ],
        ),
      ),
    );
  }

  Widget _scanAgainButton(AppLocalizations l) {
    return DecoratedBox(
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
        child: ElevatedButton.icon(
          onPressed: _scanAgain,
          icon: const Icon(Icons.refresh),
          label: Text(
            l.qrScanAgain,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- SCREEN UI ----------------

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l.qrScanTitle,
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
                _heroCard(l),
                const SizedBox(height: 16),
                _cardShell(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(height: 320, child: _buildCamera(l)),
                    ),
                  ),
                ),
                if (_content != null) ...[
                  const SizedBox(height: 16),
                  _buildResult(l, _content!),
                  const SizedBox(height: 14),
                  _scanAgainButton(l),
                ],
                const SizedBox(height: 16),
                _alertBanner(),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}