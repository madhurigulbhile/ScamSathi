import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyHelpScreen extends StatelessWidget {
  const EmergencyHelpScreen({super.key});

  static const Color _purple = Color(0xFF6C3CE1);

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

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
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
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }

  Widget _step(int number, String title, String detail) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: _purple,
            child: Text(
              '$number',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(detail, style: const TextStyle(color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dontItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.block, color: Colors.red, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Help'),
        backgroundColor: const Color(0xFF6C3CE1),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded,
                    color: Colors.red.shade700, size: 30),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Been scammed? Act fast. Reporting quickly gives the '
                    'best chance of stopping the money from moving further. '
                    'Do not feel ashamed: scammers fool smart people every day.',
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
          const SizedBox(height: 10),
          _contactCard(
            context: context,
            icon: Icons.language,
            color: _purple,
            title: 'cybercrime.gov.in',
            subtitle: 'File an online complaint with the national portal',
            actionLabel: 'Open',
            onAction: () => _open(context, 'https://cybercrime.gov.in'),
          ),
          const SizedBox(height: 10),
          _contactCard(
            context: context,
            icon: Icons.sim_card_alert,
            color: Colors.orange.shade800,
            title: 'Sanchar Saathi (Chakshu)',
            subtitle: 'Report suspicious calls, SMS and WhatsApp messages',
            actionLabel: 'Open',
            onAction: () => _open(context, 'https://sancharsaathi.gov.in'),
          ),
          const SizedBox(height: 10),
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
          ),
          _sectionTitle('What NOT to do'),
          _dontItem('Do not delete the messages, call logs or screenshots.'),
          _dontItem('Do not send more money, even for a "refund" or "recovery fee".'),
          _dontItem('Do not trust anyone who calls to "get your money back".'),
          _dontItem(
            'Do not believe anyone who says you are under "digital arrest". '
            'No agency arrests people over a call or video call.',
          ),
          const SizedBox(height: 18),
          const Divider(),
          const Text(
            'This page is general guidance. Helpline numbers and websites can '
            'change, so confirm them on the official government sites.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}