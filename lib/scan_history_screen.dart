import 'package:flutter/material.dart';
import 'package:scam_sathi/l10n/app_localizations.dart';
import 'link_checker_screen.dart';
import 'scan_history_storage.dart';

// Look-only constants (same as the other screens).
const Color _purple = Color(0xFF5B2FD6);
const Color _dark = Color(0xFF1E0A4D);
const Color _lavender = Color(0xFFF1ECFF);
const Color _bodyText = Color(0xFF3B2A6B);
const Color _fieldBorder = Color(0xFFD9CCFF);

Color _statusColor(String status) {
  switch (status.toLowerCase()) {
    case 'high':
    case 'listed':
      return Colors.red;
    case 'medium':
    case 'not_found':
      return Colors.orange.shade800;
    case 'low':
      return Colors.green.shade700;
    default:
      return Colors.blueGrey;
  }
}

String _scanTitle(String type) {
  switch (type) {
    case 'message':
      return 'AI Message Scan';
    case 'screenshot':
      return 'Screenshot Scan';
    case 'qr':
      return 'QR Code Scan';
    default:
      return 'URL Scan';
  }
}

String _statusLabel(String status) {
  switch (status.toLowerCase()) {
    case 'listed':
      return 'Known Dangerous';
    case 'high':
      return 'High Risk';
    case 'medium':
      return 'Medium Risk';
    case 'low':
      return 'Low Risk';
    case 'not_found':
      return 'Not in Database';
    case 'upi':
      return 'UPI Payment QR';
    case 'text':
      return 'Text QR';
    default:
      return 'Unknown';
  }
}

IconData _statusIcon(String status) {
  switch (status.toLowerCase()) {
    case 'high':
    case 'listed':
      return Icons.gpp_bad;
    case 'medium':
      return Icons.warning_amber_rounded;
    case 'low':
      return Icons.verified_user_outlined;
    default:
      return Icons.help_outline;
  }
}

BoxDecoration _cardDecoration() => BoxDecoration(
  borderRadius: BorderRadius.circular(22),
  boxShadow: [
    BoxShadow(
      color: _purple.withValues(alpha: 0.12),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ],
);

class ScanHistoryScreen extends StatefulWidget {
  const ScanHistoryScreen({super.key});

  @override
  State<ScanHistoryScreen> createState() => _ScanHistoryScreenState();
}

class _ScanHistoryScreenState extends State<ScanHistoryScreen> {
  List<ScanRecord> records = [];
  bool isLoading = true;
  String _filter = 'all'; // all, link, message, screenshot, qr

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    // Show the big spinner only on the first load, not on pull-to-refresh.
    if (records.isEmpty) setState(() => isLoading = true);

    try {
      final savedRecords = await ScanHistoryStorage.getHistory();

      if (!mounted) return;

      setState(() {
        records = savedRecords;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() => isLoading = false);
      showMessage('Could not load scan history.');
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> clearHistory() async {
    if (records.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear Scan History?'),
        content: const Text('This will delete all your saved scan records.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    // If the user tapped Cancel (or closed the dialog), do nothing.
    if (confirmed != true) return;

    final cleared = await ScanHistoryStorage.clearHistory();

    if (!mounted) return;

    if (cleared) {
      setState(() => records = []);
      showMessage('Scan history cleared.');
    } else {
      showMessage('Could not clear history. Please check your connection.');
    }
  }

  String formatDate(DateTime date) {
    final local = date.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');

    return '${two(local.day)}/${two(local.month)}/${local.year} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  // ---------------- LOOK HELPERS ----------------

  Widget _statPill(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _shield() {
    return SizedBox(
      width: 96,
      height: 104,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.shield_rounded, size: 94, color: Color(0xFF7B52F0)),
          const Padding(
            padding: EdgeInsets.only(bottom: 4),
            child: Icon(Icons.history_rounded, size: 46, color: Colors.white),
          ),
          Positioned(
            bottom: 0,
            right: -4,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: _purple, width: 3),
              ),
              child: const Icon(Icons.search, color: _purple, size: 19),
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroCard() {
    final risky = records.where((r) {
      final s = r.status.toLowerCase();
      return s == 'high' || s == 'listed';
    }).length;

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
                  'Your Scan History',
                  style: TextStyle(
                    fontSize: 26,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    color: _dark,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Everything you checked is saved to your account.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.35,
                    color: _bodyText,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _statPill(
                      Icons.history,
                      '${records.length} scans',
                      _purple,
                    ),
                    _statPill(Icons.gpp_bad, '$risky risky', Colors.red),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _shield(),
        ],
      ),
    );
  }

  Widget _filterChip(String value, String label, IconData icon) {
    final selected = _filter == value;
    return ChoiceChip(
      showCheckmark: false,
      avatar: Icon(icon, size: 17, color: selected ? Colors.white : _purple),
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _filter = value),
      selectedColor: _purple,
      backgroundColor: Colors.white,
      side: const BorderSide(color: _fieldBorder),
      shape: const StadiumBorder(),
      labelStyle: TextStyle(
        color: selected ? Colors.white : _dark,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _gradientButton(String label, IconData icon, VoidCallback onPressed) {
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
        height: 52,
        child: ElevatedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon),
          label: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 26),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(26),
          decoration: _cardDecoration().copyWith(color: Colors.white),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                  color: _lavender,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.history, size: 54, color: _purple),
              ),
              const SizedBox(height: 18),
              const Text(
                'No Scan History Yet',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: _dark,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your saved scans will appear here.',
                style: TextStyle(color: _bodyText),
              ),
              const SizedBox(height: 20),
              _gradientButton('Check a URL', Icons.link, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LinkCheckerScreen()),
                ).then((_) => loadHistory());
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: _purple));
    }

    if (records.isEmpty) return _emptyState();

    final visible = _filter == 'all'
        ? records
        : records.where((r) => r.type == _filter).toList();

    return RefreshIndicator(
      color: _purple,
      onRefresh: loadHistory,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          _heroCard(),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _filterChip('all', 'All', Icons.apps),
              _filterChip('link', 'Links', Icons.link),
              _filterChip('message', 'Messages', Icons.message_outlined),
              _filterChip('screenshot', 'Screenshots', Icons.image_search),
              _filterChip('qr', 'QR Codes', Icons.qr_code_scanner),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${visible.length} saved scan(s)',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: _dark,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: clearHistory,
                icon: const Icon(Icons.delete_outline, size: 19),
                label: const Text('Clear All'),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (visible.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: _cardDecoration().copyWith(color: Colors.white),
              child: const Text(
                'No scans in this filter yet.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _bodyText),
              ),
            )
          else
            ...visible.map(
              (record) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _RecordCard(
                  record: record,
                  dateText: formatDate(record.timestamp),
                ),
              ),
            ),
          const SizedBox(height: 4),
          const Text(
            'A link that is not in a database is not guaranteed safe. '
            'Tap a scan to see more details.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  // ---------------- SCREEN UI ----------------

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.featureHistoryTitle,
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
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: loadHistory,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Clear history',
            onPressed: records.isEmpty ? null : clearHistory,
            icon: const Icon(Icons.delete_outline),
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
            child: _body(),
          ),
        ),
      ),
    );
  }
}

// One scan in the list. Tap to expand and see all the details.
class _RecordCard extends StatefulWidget {
  final ScanRecord record;
  final String dateText;

  const _RecordCard({required this.record, required this.dateText});

  @override
  State<_RecordCard> createState() => _RecordCardState();
}

class _RecordCardState extends State<_RecordCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.record;
    final isMessage = r.type == 'message' || r.type == 'screenshot';
    final color = _statusColor(r.status);
    final mainText = isMessage ? (r.scannedMessage ?? '') : r.url;

    return Container(
      decoration: _cardDecoration(),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 6, color: color),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      alignment: Alignment.topCenter,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  isMessage
                                      ? Icons.message_outlined
                                      : Icons.link,
                                  color: color,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _scanTitle(r.type),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: _dark,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      widget.dateText,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _statusIcon(r.status),
                                      size: 15,
                                      color: color,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _statusLabel(r.status),
                                      style: TextStyle(
                                        color: color,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (r.score != null) ...[
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: LinearProgressIndicator(
                                    value: r.score!.clamp(0, 100).toInt() / 100,
                                    minHeight: 8,
                                    borderRadius: BorderRadius.circular(8),
                                    color: color,
                                    backgroundColor: color.withValues(
                                      alpha: 0.15,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  '${r.score}/100',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: color,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (mainText.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: _lavender,
                                border: Border.all(color: _fieldBorder),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: _expanded
                                  ? SelectableText(
                                      mainText,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    )
                                  : Text(
                                      mainText,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Text(
                            r.message,
                            maxLines: _expanded ? null : 2,
                            overflow: _expanded
                                ? TextOverflow.visible
                                : TextOverflow.ellipsis,
                            style: const TextStyle(height: 1.35),
                          ),
                          if (r.links.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            if (_expanded) ...[
                              const Row(
                                children: [
                                  Icon(
                                    Icons.travel_explore,
                                    size: 18,
                                    color: _purple,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Detected links',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: _dark,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ...r.links.map(
                                (link) => Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: SelectableText('• $link'),
                                ),
                              ),
                            ] else
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _lavender,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${r.links.length} link(s) found',
                                    style: const TextStyle(
                                      color: _purple,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                          Align(
                            alignment: Alignment.centerRight,
                            child: Icon(
                              _expanded ? Icons.expand_less : Icons.expand_more,
                              color: _purple,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}