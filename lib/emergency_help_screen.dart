import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyHelpScreen extends StatelessWidget {
  const EmergencyHelpScreen({super.key});

  static const Color _purple = Color(0xFF5B2FD6);
  static const Color _dark = Color(0xFF1E0A4D);
  static const Color _titleColor = Color(0xFF2A1470);

  // ---------------- LOGIC (unchanged) ----------------

  Future<void> _copy(BuildContext context, String text) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: text));
    messenger.showSnackBar(
      SnackBar(content: Text('Copied: $text')),
    );
  }

  Future<void> _open(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final ok = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!ok) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Could not open the link.')),
        );
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open the link.')),
      );
    }
  }

  // ---------------- LOOK ----------------

  List<BoxShadow> get _softShadow => [
        BoxShadow(
          color: _purple.withValues(alpha: 0.12),
          blurRadius: 14,
          offset: const Offset(0, 6),
        ),
      ];

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 12),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: _titleColor,
        ),
      ),
    );
  }

  Widget _contactCard({
    required BuildContext context,
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: _softShadow,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: _dark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: Colors.black54)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: onAction,
            style: OutlinedButton.styleFrom(
              foregroundColor: _purple,
              side: const BorderSide(color: _purple, width: 1.5),
              shape: const StadiumBorder(),
              textStyle: const TextStyle(fontWeight: FontWeight.bold),
            ),
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }

  Widget _step(int number, String title, String detail,
      {bool isLast = false}) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 19,
                  backgroundColor: _purple,
                  child: Text(
                    '$number',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: _purple),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: isLast ? 0 : 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: _softShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: _dark,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    detail,
                    style: const TextStyle(color: Colors.black87, height: 1.3),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dontItem(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.red.shade200),
          ),
          child: Icon(Icons.block, color: Colors.red.shade600, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(text, style: const TextStyle(height: 1.3)),
          ),
        ),
      ],
    );
  }

  Widget _dontBox(List<String> items) {
    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      children.add(_dontItem(items[i]));
      if (i != items.length - 1) {
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: Colors.red.shade100),
          ),
        );
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE9EA),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'What NOT to do',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _dark,
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Emergency Help',
          style: TextStyle(fontWeight: FontWeight.w600),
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
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE9EA),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.red.shade700,
                        size: 36,
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Text(
                          'Been scammed? Act fast. Reporting quickly gives the '
                          'best chance of stopping the money from moving further. '
                          'Do not feel ashamed: scammers fool smart people every day.',
                          style: TextStyle(height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
                _sectionTitle('Report now'),
                _contactCard(
                  context: context,
                  icon: Icons.phone_in_talk,
                  color: Colors.red.shade700,
                  title: 'Cyber Crime Helpline: 1930',
                  subtitle: 'National helpline for online financial fraud',
                  actionLabel: 'Copy',
                  onAction: () => _copy(context, '1930'),
                ),
                const SizedBox(height: 12),
                _contactCard(
                  context: context,
                  icon: Icons.language,
                  color: _purple,
                  title: 'cybercrime.gov.in',
                  subtitle: 'File an online complaint with the national portal',
                  actionLabel: 'Open',
                  onAction: () => _open(context, 'https://cybercrime.gov.in'),
                ),
                const SizedBox(height: 12),
                _contactCard(
                  context: context,
                  icon: Icons.sim_card_alert,
                  color: Colors.orange.shade800,
                  title: 'Sanchar Saathi (Chakshu)',
                  subtitle: 'Report suspicious calls, SMS and WhatsApp messages',
                  actionLabel: 'Open',
                  onAction: () =>
                      _open(context, 'https://sancharsaathi.gov.in'),
                ),
                const SizedBox(height: 12),
                _contactCard(
                  context: context,
                  icon: Icons.local_police,
                  color: Colors.blueGrey,
                  title: 'Emergency: 112',
                  subtitle: 'If you are in immediate danger or being threatened',
                  actionLabel: 'Copy',
                  onAction: () => _copy(context, '112'),
                ),
                _sectionTitle('What to do, step by step'),
                _step(
                  1,
                  'Call 1930 immediately',
                  'Tell them the amount, the time, and the account or UPI ID the '
                      'money went to. The sooner you call, the better.',
                ),
                _step(
                  2,
                  'Call your bank',
                  'Use the official number on the back of your card or on the '
                      'bank\'s real website. Ask them to block the card, UPI or '
                      'account and to report the fraudulent transaction.',
                ),
                _step(
                  3,
                  'File a complaint online',
                  'Go to cybercrime.gov.in. Keep screenshots, transaction IDs, '
                      'phone numbers and chat messages ready.',
                ),
                _step(
                  4,
                  'Secure your phone and accounts',
                  'Uninstall any remote-access app such as AnyDesk or TeamViewer, '
                      'change your banking and email passwords, and contact your '
                      'mobile operator if your SIM may be compromised.',
                ),
                _step(
                  5,
                  'Report the scam source',
                  'Report the fraud number or message through Sanchar Saathi so '
                      'it can be blocked for others.',
                  isLast: true,
                ),
                const SizedBox(height: 22),
                _dontBox(const [
                  'Do not delete the messages, call logs or screenshots.',
                  'Do not send more money, even for a "refund" or "recovery fee".',
                  'Do not trust anyone who calls to "get your money back".',
                  'Do not believe anyone who says you are under "digital arrest". '
                      'No agency arrests people over a call or video call.',
                ]),
                const SizedBox(height: 22),
                Divider(color: _purple.withValues(alpha: 0.5)),
                const SizedBox(height: 6),
                const Text(
                  'This page is general guidance. Helpline numbers and websites can '
                  'change, so confirm them on the official government sites.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: _purple),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}