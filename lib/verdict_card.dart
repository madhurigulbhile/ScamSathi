import 'package:flutter/material.dart';
import 'package:scam_sathi/l10n/app_localizations.dart';
import 'package:scam_sathi/models/risk_result.dart';
import 'package:scam_sathi/services/combined_verdict.dart';

/// Translated title for a rule-engine signal.
String ruleSignalTitle(AppLocalizations l10n, RiskSignal s) {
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

class VerdictCard extends StatelessWidget {
  const VerdictCard({
    super.key,
    required this.verdict,
    required this.reasons,
  });

  final CombinedVerdict verdict;
  final List<String> reasons;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final Color color;
    final IconData icon;
    final String title;

    switch (verdict.level) {
      case RiskLevel.high:
        color = Colors.red;
        icon = Icons.gpp_bad;
        title = l10n.verdictHigh;
        break;
      case RiskLevel.medium:
        color = Colors.orange.shade800;
        icon = Icons.warning_amber_rounded;
        title = l10n.verdictMedium;
        break;
      case RiskLevel.low:
        color = Colors.green.shade700;
        icon = Icons.verified_user_outlined;
        title = l10n.verdictLow;
        break;
    }

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.verdictTitle,
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(icon, size: 46, color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.aiRiskScore,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${verdict.score}/100',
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
              value: verdict.score / 100,
              minHeight: 9,
              borderRadius: BorderRadius.circular(8),
              color: color,
              backgroundColor: Colors.grey.shade200,
            ),
            if (verdict.mixedSignals) ...[
              const SizedBox(height: 14),
              Text(l10n.verdictMixed),
            ],
            if (!verdict.aiAvailable) ...[
              const SizedBox(height: 14),
              Text(
                l10n.verdictNoAi,
                style: const TextStyle(color: Colors.black54),
              ),
            ],
            if (reasons.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(
                l10n.verdictReasons,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              ...reasons.map(
                (text) => Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('•  '),
                      Expanded(child: Text(text)),
                    ],
                  ),
                ),
              ),
            ],
            if (verdict.level == RiskLevel.low) ...[
              const SizedBox(height: 14),
              Text(
                l10n.verdictLowNote,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
            const SizedBox(height: 14),
            Text(
              l10n.verdictBasis,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}