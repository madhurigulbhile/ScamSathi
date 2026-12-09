import 'package:flutter/material.dart';
import 'package:scam_sathi/l10n/app_localizations.dart';
import 'auth_service.dart';
import 'services/report_service.dart';
import 'app_icons.dart';

// Look-only constants (same as the other screens).
const Color _purple = Color(0xFF5B2FD6);
const Color _dark = Color(0xFF1E0A4D);
const Color _lavender = Color(0xFFF1ECFF);
const Color _chipLavender = Color(0xFFEDE6FF);
const Color _bodyText = Color(0xFF3B2A6B);
const Color _fieldBorder = Color(0xFFD9CCFF);

const _categories = [
  'bank_kyc',
  'lottery_prize',
  'job_scam',
  'investment',
  'loan_app',
  'delivery_courier',
  'impersonation',
  'other',
];

String _categoryLabel(AppLocalizations l, String key) {
  switch (key) {
    case 'bank_kyc':
      return l.catBank;
    case 'lottery_prize':
      return l.catLottery;
    case 'job_scam':
      return l.catJob;
    case 'investment':
      return l.catInvestment;
    case 'loan_app':
      return l.catLoan;
    case 'delivery_courier':
      return l.catDelivery;
    case 'impersonation':
      return l.catImpersonation;
    default:
      return l.catOther;
  }
}

IconData _categoryIcon(String key) {
  switch (key) {
    case 'bank_kyc':
      return Icons.account_balance;
    case 'lottery_prize':
      return Icons.card_giftcard;
    case 'job_scam':
      return Icons.work_outline;
    case 'investment':
      return Icons.trending_up;
    case 'loan_app':
      return Icons.payments_outlined;
    case 'delivery_courier':
      return Icons.local_shipping_outlined;
    case 'impersonation':
      return Icons.person_search_outlined;
    default:
      return Icons.flag_outlined;
  }
}

// White rounded card with a soft purple shadow.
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

InputDecoration _fieldDecoration({
  required String label,
  Widget? prefix,
  bool alignTop = false,
}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );

  return InputDecoration(
    labelText: label,
    prefixIcon: prefix,
    filled: true,
    fillColor: _lavender,
    alignLabelWithHint: alignTop,
    labelStyle: const TextStyle(color: _bodyText),
    floatingLabelStyle: const TextStyle(
      color: _purple,
      fontWeight: FontWeight.w600,
    ),
    counterStyle: const TextStyle(color: _bodyText),
    border: border(_fieldBorder),
    enabledBorder: border(_fieldBorder),
    focusedBorder: border(_purple, 2),
  );
}

class CommunityReportsScreen extends StatelessWidget {
  const CommunityReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            l.communityReportsTitle,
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
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
            tabs: [Tab(text: l.checkTab), Tab(text: l.reportTab)],
          ),
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF1ECFF), Color(0xFFE2D7FF)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: const TabBarView(
            children: [
              _ReportCheckTab(isReport: false),
              _ReportCheckTab(isReport: true),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportCheckTab extends StatefulWidget {
  final bool isReport;
  const _ReportCheckTab({required this.isReport});

  @override
  State<_ReportCheckTab> createState() => _ReportCheckTabState();
}

class _ReportCheckTabState extends State<_ReportCheckTab> {
  final _valueController = TextEditingController();
  final _noteController = TextEditingController();
  String _type = 'phone';
  String _category = 'other';
  bool _loading = false;
  String? _error;
  String? _success;
  ReportCheckResult? _result;

  @override
  void dispose() {
    _valueController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String _errorText(AppLocalizations l, ReportException e) {
    switch (e.code) {
      case 'invalid_value':
        return l.invalidValue;
      case 'already_reported':
        return l.alreadyReported;
      default:
        return l.somethingWentWrong;
    }
  }

  Future<void> _run() async {
    final l = AppLocalizations.of(context);
    final value = _valueController.text.trim();
    if (value.isEmpty) {
      setState(() => _error = l.invalidValue);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _success = null;
      _result = null;
    });

    try {
      if (widget.isReport) {
        final token = await AuthService.getToken();
        await ReportService.submit(
          type: _type,
          value: value,
          category: _category,
          note: _noteController.text.trim(),
          token: token,
        );
        if (!mounted) return;
        setState(() => _success = l.reportThanks);
      } else {
        final result = await ReportService.check(_type, value);
        if (!mounted) return;
        setState(() => _result = result);
      }
    } on ReportException catch (e) {
      if (!mounted) return;
      setState(() => _error = _errorText(l, e));
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = l.somethingWentWrong);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ---------------- LOOK HELPERS ----------------

  Widget _shieldMascot() {
    return SizedBox(
      width: 96,
      height: 104,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.shield_rounded, size: 94, color: Color(0xFF7B52F0)),
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Icon(
              widget.isReport ? Icons.campaign_rounded : Icons.groups_rounded,
              size: 44,
              color: Colors.white,
            ),
          ),
          Positioned(
            bottom: 0,
            right: -4,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: _purple, width: 3),
              ),
              child: Icon(
                widget.isReport ? Icons.flag : Icons.search,
                color: _purple,
                size: 20,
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
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.communityReportsTitle,
                  style: const TextStyle(
                    fontSize: 25,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    color: _dark,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _purple,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    widget.isReport ? l.reportTab : l.checkTab,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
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
          _shieldMascot(),
        ],
      ),
    );
  }

  Widget _typeSelector(AppLocalizations l) {
    return SegmentedButton<String>(
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        backgroundColor: _lavender,
        foregroundColor: _purple,
        selectedBackgroundColor: _purple,
        selectedForegroundColor: Colors.white,
        side: const BorderSide(color: _fieldBorder),
        padding: const EdgeInsets.symmetric(vertical: 12),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
      ),
      segments: [
        ButtonSegment(
          value: 'phone',
          icon: const Icon(Icons.phone_outlined, size: 18),
          label: Text(l.typePhone),
        ),
        ButtonSegment(
          value: 'upi',
          icon: const Icon(Icons.currency_rupee, size: 18),
          label: Text(l.typeUpi),
        ),
        ButtonSegment(
          value: 'link',
          icon: const Icon(Icons.link, size: 18),
          label: Text(l.typeLink),
        ),
      ],
      selected: {_type},
      onSelectionChanged: (s) => setState(() {
        _type = s.first;
        _error = null;
        _success = null;
        _result = null;
      }),
    );
  }

  IconData get _valueIcon {
    switch (_type) {
      case 'upi':
        return Icons.currency_rupee;
      case 'link':
        return Icons.link;
      default:
        return Icons.phone_outlined;
    }
  }

  Widget _actionButton(AppLocalizations l) {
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
        child: ElevatedButton(
          onPressed: _loading ? null : _run,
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
          child: _loading
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(widget.isReport ? Icons.flag : Icons.search),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        widget.isReport ? l.reportButton : l.checkButton,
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
    );
  }

  Widget _messageBox({
    required IconData icon,
    required Color color,
    required String text,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ),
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
                  'Together We Stay Safe.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Every report helps protect someone else from scams.',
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

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Align(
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
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _typeSelector(l),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _valueController,
                      decoration: _fieldDecoration(
                        label: l.valueLabel,
                        prefix: Icon(_valueIcon, color: _purple),
                      ),
                    ),
                    if (widget.isReport) ...[
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: _category,
                        decoration: _fieldDecoration(
                          label: l.categoryLabel,
                          prefix: const Icon(
                            Icons.category_outlined,
                            color: _purple,
                          ),
                        ),
                        items: [
                          for (final c in _categories)
                            DropdownMenuItem(
                              value: c,
                              child: Row(
                                children: [
                                  Icon(_categoryIcon(c),
                                      size: 18, color: _purple),
                                  const SizedBox(width: 8),
                                  Text(_categoryLabel(l, c)),
                                ],
                              ),
                            ),
                        ],
                        onChanged: (v) =>
                            setState(() => _category = v ?? 'other'),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _noteController,
                        maxLength: 300,
                        maxLines: 3,
                        decoration: _fieldDecoration(
                          label: l.noteLabel,
                          alignTop: true,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    _actionButton(l),
                  ],
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              _messageBox(
                icon: Icons.error_outline,
                color: Colors.red,
                text: _error!,
              ),
            ],
            if (_success != null) ...[
              const SizedBox(height: 16),
              _messageBox(
                icon: Icons.check_circle_outline,
                color: Colors.green.shade700,
                text: _success!,
              ),
            ],
            if (_result != null) ...[
              const SizedBox(height: 16),
              _ResultCard(result: _result!),
            ],
            const SizedBox(height: 16),
            _alertBanner(),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final ReportCheckResult result;
  const _ResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    if (result.total == 0) {
      final green = Colors.green.shade700;
      return _cardShell(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Icon(Icons.verified_user_outlined, size: 46, color: green),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l.noReports,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: green,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final sorted = result.categories.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final color = result.total >= 3 ? Colors.red : Colors.orange.shade800;

    return _cardShell(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  result.total >= 3
                      ? Icons.gpp_bad
                      : Icons.warning_amber_rounded,
                  size: 46,
                  color: color,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l.reportedByCount(result.total),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in sorted)
                  Chip(
                    avatar: Icon(
                      _categoryIcon(e.key),
                      size: 17,
                      color: _purple,
                    ),
                    label: Text('${_categoryLabel(l, e.key)} (${e.value})'),
                    backgroundColor: _chipLavender,
                    side: const BorderSide(color: _fieldBorder),
                    shape: const StadiumBorder(),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}