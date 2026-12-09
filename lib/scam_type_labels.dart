import 'package:scam_sathi/l10n/app_localizations.dart';

/// Turns a short scam type id from the backend into a translated label.
String scamTypeLabel(AppLocalizations l10n, String id) {
  switch (id) {
    case 'bank_kyc':
      return l10n.catBank;
    case 'lottery_prize':
      return l10n.catLottery;
    case 'otp_theft':
      return l10n.catOtp;
    case 'phishing_link':
      return l10n.catPhishing;
    case 'upi_qr':
      return l10n.catUpiQr;
    case 'job_scam':
      return l10n.catJob;
    case 'investment':
      return l10n.catInvestment;
    case 'loan_app':
      return l10n.catLoan;
    case 'delivery_courier':
      return l10n.catDelivery;
    case 'impersonation':
      return l10n.catImpersonation;
    case 'threat_pressure':
      return l10n.catThreat;
    default:
      return l10n.catOther;
  }
}