// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get verdictTitle => 'Overall verdict';

  @override
  String get verdictHigh => 'High risk: likely a scam';

  @override
  String get verdictMedium => 'Medium risk: be careful';

  @override
  String get verdictLow => 'Low risk: no strong scam signs';

  @override
  String get verdictMixed =>
      'Our checks gave mixed signals. Verify through an official source before you act.';

  @override
  String get verdictNoAi =>
      'AI analysis was not available, so this verdict uses rule checks only.';

  @override
  String get verdictReasons => 'Main reasons';

  @override
  String get verdictLinkListed =>
      'A link in this message is listed as malicious in URLhaus.';

  @override
  String get verdictLowNote =>
      'Low risk does not mean safe. Never share your OTP or PIN.';

  @override
  String get verdictBasis =>
      'Combined from the rule check, AI analysis and link check.';

  @override
  String get catOtp => 'OTP / credential theft';

  @override
  String get catPhishing => 'Phishing link';

  @override
  String get catUpiQr => 'UPI / QR scam';

  @override
  String get catThreat => 'Threats / pressure';

  @override
  String get featureScreenshotTitle => 'Screenshot Scanner';

  @override
  String get featureScreenshotDesc =>
      'Upload a screenshot of a suspicious message and let AI check it.';

  @override
  String get shotScreenTitle => 'Scan Screenshot';

  @override
  String get shotHeading => 'Check a screenshot';

  @override
  String get shotPrivacy =>
      'The screenshot is sent to Gemini AI for analysis. ScamSathi does not store it. Hide private details like OTPs and account numbers first.';

  @override
  String get shotPickButton => 'Choose screenshot';

  @override
  String get shotChangeButton => 'Choose another screenshot';

  @override
  String get shotNoImage => 'Please choose a screenshot first.';

  @override
  String get shotTooBig =>
      'This image is too large. Please choose one under 5 MB.';

  @override
  String get shotBadType => 'Please choose a PNG, JPG or WebP image.';

  @override
  String get shotExtracted => 'Text found in the screenshot';

  @override
  String get shotNoText => 'No readable text was found in this image.';

  @override
  String get featureQrTitle => 'QR Code Scanner';

  @override
  String get featureQrDesc =>
      'Scan a QR code and check the link or UPI ID inside.';

  @override
  String get qrScanTitle => 'Scan QR Code';

  @override
  String get qrPointCamera => 'Point your camera at a QR code.';

  @override
  String get qrScanAgain => 'Scan again';

  @override
  String get qrCameraDenied =>
      'Camera permission was denied. Allow camera access in your browser or phone settings, then try again.';

  @override
  String get qrCameraError =>
      'Could not start the camera. Make sure no other app is using it.';

  @override
  String get qrKindLink => 'Link found';

  @override
  String get qrKindUpi => 'UPI payment QR code';

  @override
  String get qrKindText => 'Text QR code';

  @override
  String get qrUpiWarning =>
      'Never scan a QR code or enter your UPI PIN to RECEIVE money. A PIN is only needed to SEND money.';

  @override
  String get qrTextWarning =>
      'This QR code contains plain text. Do not trust instructions inside it.';

  @override
  String get qrPayee => 'Payee name';

  @override
  String get qrAmount => 'Amount requested';

  @override
  String get qrChecking => 'Checking...';

  @override
  String get qrListed =>
      'Warning: this link is listed as malicious in URLhaus.';

  @override
  String get qrNotListed =>
      'Not found in URLhaus. This does not guarantee it is safe.';

  @override
  String get qrCheckFailed => 'Could not complete the check. Please try again.';

  @override
  String get homeBannerTitle => 'Stay Safe. Stay Alert.';

  @override
  String get homeBannerSubtitle =>
      'Your digital companion for detecting suspicious links and learning about online scams.';

  @override
  String get exploreTitle => 'Explore ScamSathi';

  @override
  String get featureEmergencyTitle => 'Emergency Help';

  @override
  String get featureEmergencyDesc => 'Been scammed? See what to do right now.';

  @override
  String get featureLinksTitle => 'Check Suspicious Links';

  @override
  String get featureLinksDesc => 'Check a URL using URLhaus.';

  @override
  String get featureMessageTitle => 'Scam Message Checker';

  @override
  String get featureMessageDesc =>
      'Analyze suspicious SMS, WhatsApp messages and emails with AI.';

  @override
  String get featureHistoryTitle => 'Scan History';

  @override
  String get featureHistoryDesc => 'View your saved scans and results.';

  @override
  String get featureLearnTitle => 'Learn About Scams';

  @override
  String get featureLearnDesc => 'Learn practical ways to protect yourself.';

  @override
  String get featureQuizTitle => 'Scam Awareness Quiz';

  @override
  String get featureQuizDesc => 'Test your knowledge with 10 questions.';

  @override
  String get homeFooter => 'Never share your OTP, PIN or password with anyone.';

  @override
  String get tooltipHistory => 'Scan History';

  @override
  String get tooltipLogout => 'Logout';

  @override
  String get logoutTitle => 'Logout';

  @override
  String get logoutConfirm => 'Are you sure you want to logout from ScamSathi?';

  @override
  String get cancel => 'Cancel';

  @override
  String get chooseLanguage => 'Choose language';

  @override
  String get checkerTitle => 'ScamSathi AI Checker';

  @override
  String get checkerHeading => 'Smart Scam Detection';

  @override
  String get checkerSubheading =>
      'Analyze suspicious messages and check their links using AI and URLhaus.';

  @override
  String get checkerWhereReceived => 'Where did you receive this message?';

  @override
  String get platformWhatsApp => 'WhatsApp Message';

  @override
  String get platformSms => 'SMS / Text Message';

  @override
  String get platformEmail => 'Email';

  @override
  String get platformOther => 'Other';

  @override
  String get checkerPasteLabel => 'Paste your message';

  @override
  String get checkerPasteHint =>
      'Paste suspicious SMS, WhatsApp or email text...';

  @override
  String get analyzeButton => 'Analyze Message & Links';

  @override
  String get analyzingButton => 'Analyzing message and links...';

  @override
  String get analyzingNote =>
      'AI analysis and URL checks are running. This may take a little time.';

  @override
  String get errEmptyMessage => 'Please enter a message to analyze.';

  @override
  String get errTooLong => 'Message must be 10,000 characters or fewer.';

  @override
  String get errConnect =>
      'Could not connect to the service. Check your network, backend server and API address.';

  @override
  String errInvalidResponse(String code) {
    return 'The server returned an invalid response (HTTP $code).';
  }

  @override
  String errRequestFailed(String code) {
    return 'Request failed with HTTP $code.';
  }

  @override
  String get errUnexpected => 'An unexpected error occurred. Please try again.';

  @override
  String errAiPrefix(String message) {
    return 'AI analysis: $message';
  }

  @override
  String errLinkPrefix(String message) {
    return 'Link check: $message';
  }

  @override
  String get ruleTitle => 'Instant Rule Check';

  @override
  String get ruleSubtitle => 'Runs on your device using known scam patterns.';

  @override
  String get ruleNoSignals => 'No known scam signals found';

  @override
  String get ruleHighRisk => 'High risk';

  @override
  String get ruleMediumRisk => 'Medium risk';

  @override
  String get ruleLowRisk => 'Low risk';

  @override
  String get ruleScore => 'Rule Score';

  @override
  String get ruleWhy => 'Why this was flagged';

  @override
  String get ruleDisclaimer =>
      'This check only looks for known patterns. Scammers change their wording, so “no signals found” does not mean a message is safe.';

  @override
  String get aiTitle => 'AI Analysis Result';

  @override
  String get aiRiskHigh => 'High Risk';

  @override
  String get aiRiskMedium => 'Medium Risk';

  @override
  String get aiRiskLow => 'Low Risk';

  @override
  String get aiRiskUnknown => 'Unknown Risk';

  @override
  String selectedSource(String platform) {
    return 'Selected source: $platform';
  }

  @override
  String get aiRiskScore => 'Risk Score';

  @override
  String get notAvailable => 'N/A';

  @override
  String get aiSummary => 'AI Summary';

  @override
  String get noSummary => 'No summary available.';

  @override
  String get aiCategories => 'Possible Scam Categories';

  @override
  String get aiWarningSigns => 'Warning Signs';

  @override
  String get aiRecommendations => 'Safety Recommendations';

  @override
  String get noDetails =>
      'No specific details returned. Continue to use caution.';

  @override
  String get aiSavedNote => 'Successful AI scans are saved to Scan History.';

  @override
  String get linkTitle => 'Smart Link Detection';

  @override
  String get linkNone => 'No recognizable links found in this message.';

  @override
  String linkCount(String count) {
    return '$count link(s) detected';
  }

  @override
  String get linkNoneDetail =>
      'The message did not contain a link that this checker could recognize. This does not mean the message itself is safe.';

  @override
  String get linkUnknownUrl => 'Unknown URL';

  @override
  String get linkNoDetails => 'No details available.';

  @override
  String get linkStatusListed => 'MALICIOUS URL LISTING FOUND';

  @override
  String get linkStatusNotFound => 'NOT FOUND IN URLHAUS';

  @override
  String get linkStatusError => 'CHECK FAILED';

  @override
  String get linkStatusUnknown => 'UNKNOWN STATUS';

  @override
  String get linkMsgListed =>
      'Warning: This URL is listed in URLhaus malware reports.';

  @override
  String get linkMsgNotFound =>
      'This exact URL was not found in URLhaus. This does not guarantee that it is safe.';

  @override
  String linkUrlStatus(String status) {
    return 'URL status: $status';
  }

  @override
  String linkReference(String reference) {
    return 'URLhaus reference: $reference';
  }

  @override
  String linkSkipped(String count) {
    return '$count additional link(s) were not checked.';
  }

  @override
  String get linkDisclaimer =>
      'Important: “Not found in URLhaus” does not mean a link is safe. Newly created or unreported malicious links may not be listed. Do not open suspicious links.';

  @override
  String get sigOtpRequestTitle => 'Asks for OTP / PIN / CVV / password';

  @override
  String get sigOtpRequestDesc =>
      'Banks and genuine companies never ask you to share OTP, PIN, CVV or passwords.';

  @override
  String get sigUrgencyTitle => 'Creates false urgency';

  @override
  String get sigUrgencyDesc =>
      'Scammers rush you so you do not have time to think or verify.';

  @override
  String get sigKycUpdateTitle => 'KYC update / verification pressure';

  @override
  String get sigKycUpdateDesc =>
      'Fake “KYC pending” messages are a very common way to steal bank details in India.';

  @override
  String get sigAccountThreatTitle =>
      'Threatens to block your account, card or SIM';

  @override
  String get sigAccountThreatDesc =>
      'Threats of blocking or closing are used to scare you into clicking or calling.';

  @override
  String get sigDigitalArrestTitle =>
      'Digital arrest / fake police or agency threat';

  @override
  String get sigDigitalArrestDesc =>
      'No agency (CBI, police, customs, TRAI) arrests or investigates anyone over a video call or phone call.';

  @override
  String get sigUpiRefundTitle => 'UPI / QR refund or “sent by mistake” trick';

  @override
  String get sigUpiRefundDesc =>
      'You never need to scan a QR code or approve a request to RECEIVE money.';

  @override
  String get sigFakeJobTitle => 'Fake job / easy-money offer';

  @override
  String get sigFakeJobDesc =>
      'Work-from-home and task-based jobs promising high daily income are a common fraud.';

  @override
  String get sigPrizeLotteryTitle => 'Prize / lottery claim';

  @override
  String get sigPrizeLotteryDesc =>
      'You cannot win a contest you never entered. These messages aim to collect fees or personal data.';

  @override
  String get sigCourierCustomsTitle => 'Courier / parcel / customs problem';

  @override
  String get sigCourierCustomsDesc =>
      'Fake courier and customs messages ask for a fee or lead into digital arrest scams.';

  @override
  String get sigLoanOfferTitle => 'Instant loan offer';

  @override
  String get sigLoanOfferDesc =>
      'Unverified instant-loan apps often charge hidden fees or misuse your data.';

  @override
  String get sigLoanHarassmentTitle =>
      'Threat to leak or misuse photos / contacts';

  @override
  String get sigLoanHarassmentDesc =>
      'Loan-app harassment often threatens to send morphed photos to your contacts. This is a crime; report it.';

  @override
  String get sigUpfrontFeeTitle => 'Asks for an upfront fee';

  @override
  String get sigUpfrontFeeDesc =>
      'Genuine jobs, loans and prizes do not require you to pay a fee first.';

  @override
  String get sigRemoteAccessTitle => 'Asks you to install a remote-access app';

  @override
  String get sigRemoteAccessDesc =>
      'Apps like AnyDesk or TeamViewer let a scammer see and control your phone or PC, including banking apps.';

  @override
  String get sigApkFileTitle => 'Asks you to install an APK file';

  @override
  String get sigApkFileDesc =>
      'Fake bank and government apps are spread as APK files outside the Play Store.';

  @override
  String get sigLinkShortenerTitle => 'Uses a shortened link';

  @override
  String get sigLinkShortenerDesc =>
      'Short links hide the real destination, so you cannot tell where they lead.';

  @override
  String get sigIpAddressLinkTitle => 'Link uses a raw IP address';

  @override
  String get sigIpAddressLinkDesc =>
      'Legitimate services use domain names, not numeric IP addresses, in links.';

  @override
  String get featureReportsTitle => 'Community Reports';

  @override
  String get featureReportsDesc =>
      'Check or report phone numbers, UPI IDs and links.';

  @override
  String get communityReportsTitle => 'Community Reports';

  @override
  String get checkTab => 'Check';

  @override
  String get reportTab => 'Report';

  @override
  String get typePhone => 'Phone';

  @override
  String get typeUpi => 'UPI ID';

  @override
  String get typeLink => 'Link';

  @override
  String get valueLabel => 'Number, UPI ID or link';

  @override
  String get categoryLabel => 'Scam type';

  @override
  String get noteLabel => 'What happened? (optional)';

  @override
  String get checkButton => 'Check';

  @override
  String get reportButton => 'Submit report';

  @override
  String get noReports => 'No reports yet. This does not guarantee it is safe.';

  @override
  String reportedByCount(int count) {
    return 'Reported by $count people';
  }

  @override
  String get reportThanks => 'Thank you! Your report was submitted.';

  @override
  String get alreadyReported => 'You have already reported this.';

  @override
  String get invalidValue => 'Please enter a valid value.';

  @override
  String get somethingWentWrong => 'Something went wrong. Please try again.';

  @override
  String get catBank => 'Fake bank / KYC';

  @override
  String get catLottery => 'Lottery / prize';

  @override
  String get catJob => 'Job scam';

  @override
  String get catInvestment => 'Investment scam';

  @override
  String get catLoan => 'Loan app';

  @override
  String get catDelivery => 'Delivery / courier';

  @override
  String get catImpersonation => 'Impersonation';

  @override
  String get catOther => 'Other';
}
