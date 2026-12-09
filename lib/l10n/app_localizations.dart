import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('mr'),
  ];

  /// No description provided for @verdictTitle.
  ///
  /// In en, this message translates to:
  /// **'Overall verdict'**
  String get verdictTitle;

  /// No description provided for @verdictHigh.
  ///
  /// In en, this message translates to:
  /// **'High risk: likely a scam'**
  String get verdictHigh;

  /// No description provided for @verdictMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium risk: be careful'**
  String get verdictMedium;

  /// No description provided for @verdictLow.
  ///
  /// In en, this message translates to:
  /// **'Low risk: no strong scam signs'**
  String get verdictLow;

  /// No description provided for @verdictMixed.
  ///
  /// In en, this message translates to:
  /// **'Our checks gave mixed signals. Verify through an official source before you act.'**
  String get verdictMixed;

  /// No description provided for @verdictNoAi.
  ///
  /// In en, this message translates to:
  /// **'AI analysis was not available, so this verdict uses rule checks only.'**
  String get verdictNoAi;

  /// No description provided for @verdictReasons.
  ///
  /// In en, this message translates to:
  /// **'Main reasons'**
  String get verdictReasons;

  /// No description provided for @verdictLinkListed.
  ///
  /// In en, this message translates to:
  /// **'A link in this message is listed as malicious in URLhaus.'**
  String get verdictLinkListed;

  /// No description provided for @verdictLowNote.
  ///
  /// In en, this message translates to:
  /// **'Low risk does not mean safe. Never share your OTP or PIN.'**
  String get verdictLowNote;

  /// No description provided for @verdictBasis.
  ///
  /// In en, this message translates to:
  /// **'Combined from the rule check, AI analysis and link check.'**
  String get verdictBasis;

  /// No description provided for @catOtp.
  ///
  /// In en, this message translates to:
  /// **'OTP / credential theft'**
  String get catOtp;

  /// No description provided for @catPhishing.
  ///
  /// In en, this message translates to:
  /// **'Phishing link'**
  String get catPhishing;

  /// No description provided for @catUpiQr.
  ///
  /// In en, this message translates to:
  /// **'UPI / QR scam'**
  String get catUpiQr;

  /// No description provided for @catThreat.
  ///
  /// In en, this message translates to:
  /// **'Threats / pressure'**
  String get catThreat;

  /// No description provided for @featureScreenshotTitle.
  ///
  /// In en, this message translates to:
  /// **'Screenshot Scanner'**
  String get featureScreenshotTitle;

  /// No description provided for @featureScreenshotDesc.
  ///
  /// In en, this message translates to:
  /// **'Upload a screenshot of a suspicious message and let AI check it.'**
  String get featureScreenshotDesc;

  /// No description provided for @shotScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Screenshot'**
  String get shotScreenTitle;

  /// No description provided for @shotHeading.
  ///
  /// In en, this message translates to:
  /// **'Check a screenshot'**
  String get shotHeading;

  /// No description provided for @shotPrivacy.
  ///
  /// In en, this message translates to:
  /// **'The screenshot is sent to Gemini AI for analysis. ScamSathi does not store it. Hide private details like OTPs and account numbers first.'**
  String get shotPrivacy;

  /// No description provided for @shotPickButton.
  ///
  /// In en, this message translates to:
  /// **'Choose screenshot'**
  String get shotPickButton;

  /// No description provided for @shotChangeButton.
  ///
  /// In en, this message translates to:
  /// **'Choose another screenshot'**
  String get shotChangeButton;

  /// No description provided for @shotNoImage.
  ///
  /// In en, this message translates to:
  /// **'Please choose a screenshot first.'**
  String get shotNoImage;

  /// No description provided for @shotTooBig.
  ///
  /// In en, this message translates to:
  /// **'This image is too large. Please choose one under 5 MB.'**
  String get shotTooBig;

  /// No description provided for @shotBadType.
  ///
  /// In en, this message translates to:
  /// **'Please choose a PNG, JPG or WebP image.'**
  String get shotBadType;

  /// No description provided for @shotExtracted.
  ///
  /// In en, this message translates to:
  /// **'Text found in the screenshot'**
  String get shotExtracted;

  /// No description provided for @shotNoText.
  ///
  /// In en, this message translates to:
  /// **'No readable text was found in this image.'**
  String get shotNoText;

  /// No description provided for @featureQrTitle.
  ///
  /// In en, this message translates to:
  /// **'QR Code Scanner'**
  String get featureQrTitle;

  /// No description provided for @featureQrDesc.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR code and check the link or UPI ID inside.'**
  String get featureQrDesc;

  /// No description provided for @qrScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan QR Code'**
  String get qrScanTitle;

  /// No description provided for @qrPointCamera.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at a QR code.'**
  String get qrPointCamera;

  /// No description provided for @qrScanAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get qrScanAgain;

  /// No description provided for @qrCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission was denied. Allow camera access in your browser or phone settings, then try again.'**
  String get qrCameraDenied;

  /// No description provided for @qrCameraError.
  ///
  /// In en, this message translates to:
  /// **'Could not start the camera. Make sure no other app is using it.'**
  String get qrCameraError;

  /// No description provided for @qrKindLink.
  ///
  /// In en, this message translates to:
  /// **'Link found'**
  String get qrKindLink;

  /// No description provided for @qrKindUpi.
  ///
  /// In en, this message translates to:
  /// **'UPI payment QR code'**
  String get qrKindUpi;

  /// No description provided for @qrKindText.
  ///
  /// In en, this message translates to:
  /// **'Text QR code'**
  String get qrKindText;

  /// No description provided for @qrUpiWarning.
  ///
  /// In en, this message translates to:
  /// **'Never scan a QR code or enter your UPI PIN to RECEIVE money. A PIN is only needed to SEND money.'**
  String get qrUpiWarning;

  /// No description provided for @qrTextWarning.
  ///
  /// In en, this message translates to:
  /// **'This QR code contains plain text. Do not trust instructions inside it.'**
  String get qrTextWarning;

  /// No description provided for @qrPayee.
  ///
  /// In en, this message translates to:
  /// **'Payee name'**
  String get qrPayee;

  /// No description provided for @qrAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount requested'**
  String get qrAmount;

  /// No description provided for @qrChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get qrChecking;

  /// No description provided for @qrListed.
  ///
  /// In en, this message translates to:
  /// **'Warning: this link is listed as malicious in URLhaus.'**
  String get qrListed;

  /// No description provided for @qrNotListed.
  ///
  /// In en, this message translates to:
  /// **'Not found in URLhaus. This does not guarantee it is safe.'**
  String get qrNotListed;

  /// No description provided for @qrCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the check. Please try again.'**
  String get qrCheckFailed;

  /// No description provided for @homeBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Stay Safe. Stay Alert.'**
  String get homeBannerTitle;

  /// No description provided for @homeBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your digital companion for detecting suspicious links and learning about online scams.'**
  String get homeBannerSubtitle;

  /// No description provided for @exploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore ScamSathi'**
  String get exploreTitle;

  /// No description provided for @featureEmergencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency Help'**
  String get featureEmergencyTitle;

  /// No description provided for @featureEmergencyDesc.
  ///
  /// In en, this message translates to:
  /// **'Been scammed? See what to do right now.'**
  String get featureEmergencyDesc;

  /// No description provided for @featureLinksTitle.
  ///
  /// In en, this message translates to:
  /// **'Check Suspicious Links'**
  String get featureLinksTitle;

  /// No description provided for @featureLinksDesc.
  ///
  /// In en, this message translates to:
  /// **'Check a URL using URLhaus.'**
  String get featureLinksDesc;

  /// No description provided for @featureMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'Scam Message Checker'**
  String get featureMessageTitle;

  /// No description provided for @featureMessageDesc.
  ///
  /// In en, this message translates to:
  /// **'Analyze suspicious SMS, WhatsApp messages and emails with AI.'**
  String get featureMessageDesc;

  /// No description provided for @featureHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan History'**
  String get featureHistoryTitle;

  /// No description provided for @featureHistoryDesc.
  ///
  /// In en, this message translates to:
  /// **'View your saved scans and results.'**
  String get featureHistoryDesc;

  /// No description provided for @featureLearnTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn About Scams'**
  String get featureLearnTitle;

  /// No description provided for @featureLearnDesc.
  ///
  /// In en, this message translates to:
  /// **'Learn practical ways to protect yourself.'**
  String get featureLearnDesc;

  /// No description provided for @featureQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Scam Awareness Quiz'**
  String get featureQuizTitle;

  /// No description provided for @featureQuizDesc.
  ///
  /// In en, this message translates to:
  /// **'Test your knowledge with 10 questions.'**
  String get featureQuizDesc;

  /// No description provided for @homeFooter.
  ///
  /// In en, this message translates to:
  /// **'Never share your OTP, PIN or password with anyone.'**
  String get homeFooter;

  /// No description provided for @tooltipHistory.
  ///
  /// In en, this message translates to:
  /// **'Scan History'**
  String get tooltipHistory;

  /// No description provided for @tooltipLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get tooltipLogout;

  /// No description provided for @logoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutTitle;

  /// No description provided for @logoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout from ScamSathi?'**
  String get logoutConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get chooseLanguage;

  /// No description provided for @checkerTitle.
  ///
  /// In en, this message translates to:
  /// **'ScamSathi AI Checker'**
  String get checkerTitle;

  /// No description provided for @checkerHeading.
  ///
  /// In en, this message translates to:
  /// **'Smart Scam Detection'**
  String get checkerHeading;

  /// No description provided for @checkerSubheading.
  ///
  /// In en, this message translates to:
  /// **'Analyze suspicious messages and check their links using AI and URLhaus.'**
  String get checkerSubheading;

  /// No description provided for @checkerWhereReceived.
  ///
  /// In en, this message translates to:
  /// **'Where did you receive this message?'**
  String get checkerWhereReceived;

  /// No description provided for @platformWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp Message'**
  String get platformWhatsApp;

  /// No description provided for @platformSms.
  ///
  /// In en, this message translates to:
  /// **'SMS / Text Message'**
  String get platformSms;

  /// No description provided for @platformEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get platformEmail;

  /// No description provided for @platformOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get platformOther;

  /// No description provided for @checkerPasteLabel.
  ///
  /// In en, this message translates to:
  /// **'Paste your message'**
  String get checkerPasteLabel;

  /// No description provided for @checkerPasteHint.
  ///
  /// In en, this message translates to:
  /// **'Paste suspicious SMS, WhatsApp or email text...'**
  String get checkerPasteHint;

  /// No description provided for @analyzeButton.
  ///
  /// In en, this message translates to:
  /// **'Analyze Message & Links'**
  String get analyzeButton;

  /// No description provided for @analyzingButton.
  ///
  /// In en, this message translates to:
  /// **'Analyzing message and links...'**
  String get analyzingButton;

  /// No description provided for @analyzingNote.
  ///
  /// In en, this message translates to:
  /// **'AI analysis and URL checks are running. This may take a little time.'**
  String get analyzingNote;

  /// No description provided for @errEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter a message to analyze.'**
  String get errEmptyMessage;

  /// No description provided for @errTooLong.
  ///
  /// In en, this message translates to:
  /// **'Message must be 10,000 characters or fewer.'**
  String get errTooLong;

  /// No description provided for @errConnect.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the service. Check your network, backend server and API address.'**
  String get errConnect;

  /// No description provided for @errInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The server returned an invalid response (HTTP {code}).'**
  String errInvalidResponse(String code);

  /// No description provided for @errRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Request failed with HTTP {code}.'**
  String errRequestFailed(String code);

  /// No description provided for @errUnexpected.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get errUnexpected;

  /// No description provided for @errAiPrefix.
  ///
  /// In en, this message translates to:
  /// **'AI analysis: {message}'**
  String errAiPrefix(String message);

  /// No description provided for @errLinkPrefix.
  ///
  /// In en, this message translates to:
  /// **'Link check: {message}'**
  String errLinkPrefix(String message);

  /// No description provided for @ruleTitle.
  ///
  /// In en, this message translates to:
  /// **'Instant Rule Check'**
  String get ruleTitle;

  /// No description provided for @ruleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Runs on your device using known scam patterns.'**
  String get ruleSubtitle;

  /// No description provided for @ruleNoSignals.
  ///
  /// In en, this message translates to:
  /// **'No known scam signals found'**
  String get ruleNoSignals;

  /// No description provided for @ruleHighRisk.
  ///
  /// In en, this message translates to:
  /// **'High risk'**
  String get ruleHighRisk;

  /// No description provided for @ruleMediumRisk.
  ///
  /// In en, this message translates to:
  /// **'Medium risk'**
  String get ruleMediumRisk;

  /// No description provided for @ruleLowRisk.
  ///
  /// In en, this message translates to:
  /// **'Low risk'**
  String get ruleLowRisk;

  /// No description provided for @ruleScore.
  ///
  /// In en, this message translates to:
  /// **'Rule Score'**
  String get ruleScore;

  /// No description provided for @ruleWhy.
  ///
  /// In en, this message translates to:
  /// **'Why this was flagged'**
  String get ruleWhy;

  /// No description provided for @ruleDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This check only looks for known patterns. Scammers change their wording, so “no signals found” does not mean a message is safe.'**
  String get ruleDisclaimer;

  /// No description provided for @aiTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Analysis Result'**
  String get aiTitle;

  /// No description provided for @aiRiskHigh.
  ///
  /// In en, this message translates to:
  /// **'High Risk'**
  String get aiRiskHigh;

  /// No description provided for @aiRiskMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium Risk'**
  String get aiRiskMedium;

  /// No description provided for @aiRiskLow.
  ///
  /// In en, this message translates to:
  /// **'Low Risk'**
  String get aiRiskLow;

  /// No description provided for @aiRiskUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown Risk'**
  String get aiRiskUnknown;

  /// No description provided for @selectedSource.
  ///
  /// In en, this message translates to:
  /// **'Selected source: {platform}'**
  String selectedSource(String platform);

  /// No description provided for @aiRiskScore.
  ///
  /// In en, this message translates to:
  /// **'Risk Score'**
  String get aiRiskScore;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get notAvailable;

  /// No description provided for @aiSummary.
  ///
  /// In en, this message translates to:
  /// **'AI Summary'**
  String get aiSummary;

  /// No description provided for @noSummary.
  ///
  /// In en, this message translates to:
  /// **'No summary available.'**
  String get noSummary;

  /// No description provided for @aiCategories.
  ///
  /// In en, this message translates to:
  /// **'Possible Scam Categories'**
  String get aiCategories;

  /// No description provided for @aiWarningSigns.
  ///
  /// In en, this message translates to:
  /// **'Warning Signs'**
  String get aiWarningSigns;

  /// No description provided for @aiRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Safety Recommendations'**
  String get aiRecommendations;

  /// No description provided for @noDetails.
  ///
  /// In en, this message translates to:
  /// **'No specific details returned. Continue to use caution.'**
  String get noDetails;

  /// No description provided for @aiSavedNote.
  ///
  /// In en, this message translates to:
  /// **'Successful AI scans are saved to Scan History.'**
  String get aiSavedNote;

  /// No description provided for @linkTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Link Detection'**
  String get linkTitle;

  /// No description provided for @linkNone.
  ///
  /// In en, this message translates to:
  /// **'No recognizable links found in this message.'**
  String get linkNone;

  /// No description provided for @linkCount.
  ///
  /// In en, this message translates to:
  /// **'{count} link(s) detected'**
  String linkCount(String count);

  /// No description provided for @linkNoneDetail.
  ///
  /// In en, this message translates to:
  /// **'The message did not contain a link that this checker could recognize. This does not mean the message itself is safe.'**
  String get linkNoneDetail;

  /// No description provided for @linkUnknownUrl.
  ///
  /// In en, this message translates to:
  /// **'Unknown URL'**
  String get linkUnknownUrl;

  /// No description provided for @linkNoDetails.
  ///
  /// In en, this message translates to:
  /// **'No details available.'**
  String get linkNoDetails;

  /// No description provided for @linkStatusListed.
  ///
  /// In en, this message translates to:
  /// **'MALICIOUS URL LISTING FOUND'**
  String get linkStatusListed;

  /// No description provided for @linkStatusNotFound.
  ///
  /// In en, this message translates to:
  /// **'NOT FOUND IN URLHAUS'**
  String get linkStatusNotFound;

  /// No description provided for @linkStatusError.
  ///
  /// In en, this message translates to:
  /// **'CHECK FAILED'**
  String get linkStatusError;

  /// No description provided for @linkStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'UNKNOWN STATUS'**
  String get linkStatusUnknown;

  /// No description provided for @linkMsgListed.
  ///
  /// In en, this message translates to:
  /// **'Warning: This URL is listed in URLhaus malware reports.'**
  String get linkMsgListed;

  /// No description provided for @linkMsgNotFound.
  ///
  /// In en, this message translates to:
  /// **'This exact URL was not found in URLhaus. This does not guarantee that it is safe.'**
  String get linkMsgNotFound;

  /// No description provided for @linkUrlStatus.
  ///
  /// In en, this message translates to:
  /// **'URL status: {status}'**
  String linkUrlStatus(String status);

  /// No description provided for @linkReference.
  ///
  /// In en, this message translates to:
  /// **'URLhaus reference: {reference}'**
  String linkReference(String reference);

  /// No description provided for @linkSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count} additional link(s) were not checked.'**
  String linkSkipped(String count);

  /// No description provided for @linkDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Important: “Not found in URLhaus” does not mean a link is safe. Newly created or unreported malicious links may not be listed. Do not open suspicious links.'**
  String get linkDisclaimer;

  /// No description provided for @sigOtpRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Asks for OTP / PIN / CVV / password'**
  String get sigOtpRequestTitle;

  /// No description provided for @sigOtpRequestDesc.
  ///
  /// In en, this message translates to:
  /// **'Banks and genuine companies never ask you to share OTP, PIN, CVV or passwords.'**
  String get sigOtpRequestDesc;

  /// No description provided for @sigUrgencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Creates false urgency'**
  String get sigUrgencyTitle;

  /// No description provided for @sigUrgencyDesc.
  ///
  /// In en, this message translates to:
  /// **'Scammers rush you so you do not have time to think or verify.'**
  String get sigUrgencyDesc;

  /// No description provided for @sigKycUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'KYC update / verification pressure'**
  String get sigKycUpdateTitle;

  /// No description provided for @sigKycUpdateDesc.
  ///
  /// In en, this message translates to:
  /// **'Fake “KYC pending” messages are a very common way to steal bank details in India.'**
  String get sigKycUpdateDesc;

  /// No description provided for @sigAccountThreatTitle.
  ///
  /// In en, this message translates to:
  /// **'Threatens to block your account, card or SIM'**
  String get sigAccountThreatTitle;

  /// No description provided for @sigAccountThreatDesc.
  ///
  /// In en, this message translates to:
  /// **'Threats of blocking or closing are used to scare you into clicking or calling.'**
  String get sigAccountThreatDesc;

  /// No description provided for @sigDigitalArrestTitle.
  ///
  /// In en, this message translates to:
  /// **'Digital arrest / fake police or agency threat'**
  String get sigDigitalArrestTitle;

  /// No description provided for @sigDigitalArrestDesc.
  ///
  /// In en, this message translates to:
  /// **'No agency (CBI, police, customs, TRAI) arrests or investigates anyone over a video call or phone call.'**
  String get sigDigitalArrestDesc;

  /// No description provided for @sigUpiRefundTitle.
  ///
  /// In en, this message translates to:
  /// **'UPI / QR refund or “sent by mistake” trick'**
  String get sigUpiRefundTitle;

  /// No description provided for @sigUpiRefundDesc.
  ///
  /// In en, this message translates to:
  /// **'You never need to scan a QR code or approve a request to RECEIVE money.'**
  String get sigUpiRefundDesc;

  /// No description provided for @sigFakeJobTitle.
  ///
  /// In en, this message translates to:
  /// **'Fake job / easy-money offer'**
  String get sigFakeJobTitle;

  /// No description provided for @sigFakeJobDesc.
  ///
  /// In en, this message translates to:
  /// **'Work-from-home and task-based jobs promising high daily income are a common fraud.'**
  String get sigFakeJobDesc;

  /// No description provided for @sigPrizeLotteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Prize / lottery claim'**
  String get sigPrizeLotteryTitle;

  /// No description provided for @sigPrizeLotteryDesc.
  ///
  /// In en, this message translates to:
  /// **'You cannot win a contest you never entered. These messages aim to collect fees or personal data.'**
  String get sigPrizeLotteryDesc;

  /// No description provided for @sigCourierCustomsTitle.
  ///
  /// In en, this message translates to:
  /// **'Courier / parcel / customs problem'**
  String get sigCourierCustomsTitle;

  /// No description provided for @sigCourierCustomsDesc.
  ///
  /// In en, this message translates to:
  /// **'Fake courier and customs messages ask for a fee or lead into digital arrest scams.'**
  String get sigCourierCustomsDesc;

  /// No description provided for @sigLoanOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Instant loan offer'**
  String get sigLoanOfferTitle;

  /// No description provided for @sigLoanOfferDesc.
  ///
  /// In en, this message translates to:
  /// **'Unverified instant-loan apps often charge hidden fees or misuse your data.'**
  String get sigLoanOfferDesc;

  /// No description provided for @sigLoanHarassmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Threat to leak or misuse photos / contacts'**
  String get sigLoanHarassmentTitle;

  /// No description provided for @sigLoanHarassmentDesc.
  ///
  /// In en, this message translates to:
  /// **'Loan-app harassment often threatens to send morphed photos to your contacts. This is a crime; report it.'**
  String get sigLoanHarassmentDesc;

  /// No description provided for @sigUpfrontFeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Asks for an upfront fee'**
  String get sigUpfrontFeeTitle;

  /// No description provided for @sigUpfrontFeeDesc.
  ///
  /// In en, this message translates to:
  /// **'Genuine jobs, loans and prizes do not require you to pay a fee first.'**
  String get sigUpfrontFeeDesc;

  /// No description provided for @sigRemoteAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Asks you to install a remote-access app'**
  String get sigRemoteAccessTitle;

  /// No description provided for @sigRemoteAccessDesc.
  ///
  /// In en, this message translates to:
  /// **'Apps like AnyDesk or TeamViewer let a scammer see and control your phone or PC, including banking apps.'**
  String get sigRemoteAccessDesc;

  /// No description provided for @sigApkFileTitle.
  ///
  /// In en, this message translates to:
  /// **'Asks you to install an APK file'**
  String get sigApkFileTitle;

  /// No description provided for @sigApkFileDesc.
  ///
  /// In en, this message translates to:
  /// **'Fake bank and government apps are spread as APK files outside the Play Store.'**
  String get sigApkFileDesc;

  /// No description provided for @sigLinkShortenerTitle.
  ///
  /// In en, this message translates to:
  /// **'Uses a shortened link'**
  String get sigLinkShortenerTitle;

  /// No description provided for @sigLinkShortenerDesc.
  ///
  /// In en, this message translates to:
  /// **'Short links hide the real destination, so you cannot tell where they lead.'**
  String get sigLinkShortenerDesc;

  /// No description provided for @sigIpAddressLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Link uses a raw IP address'**
  String get sigIpAddressLinkTitle;

  /// No description provided for @sigIpAddressLinkDesc.
  ///
  /// In en, this message translates to:
  /// **'Legitimate services use domain names, not numeric IP addresses, in links.'**
  String get sigIpAddressLinkDesc;

  /// No description provided for @featureReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Community Reports'**
  String get featureReportsTitle;

  /// No description provided for @featureReportsDesc.
  ///
  /// In en, this message translates to:
  /// **'Check or report phone numbers, UPI IDs and links.'**
  String get featureReportsDesc;

  /// No description provided for @communityReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Community Reports'**
  String get communityReportsTitle;

  /// No description provided for @checkTab.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get checkTab;

  /// No description provided for @reportTab.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportTab;

  /// No description provided for @typePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get typePhone;

  /// No description provided for @typeUpi.
  ///
  /// In en, this message translates to:
  /// **'UPI ID'**
  String get typeUpi;

  /// No description provided for @typeLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get typeLink;

  /// No description provided for @valueLabel.
  ///
  /// In en, this message translates to:
  /// **'Number, UPI ID or link'**
  String get valueLabel;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Scam type'**
  String get categoryLabel;

  /// No description provided for @noteLabel.
  ///
  /// In en, this message translates to:
  /// **'What happened? (optional)'**
  String get noteLabel;

  /// No description provided for @checkButton.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get checkButton;

  /// No description provided for @reportButton.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get reportButton;

  /// No description provided for @noReports.
  ///
  /// In en, this message translates to:
  /// **'No reports yet. This does not guarantee it is safe.'**
  String get noReports;

  /// No description provided for @reportedByCount.
  ///
  /// In en, this message translates to:
  /// **'Reported by {count} people'**
  String reportedByCount(int count);

  /// No description provided for @reportThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Your report was submitted.'**
  String get reportThanks;

  /// No description provided for @alreadyReported.
  ///
  /// In en, this message translates to:
  /// **'You have already reported this.'**
  String get alreadyReported;

  /// No description provided for @invalidValue.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid value.'**
  String get invalidValue;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get somethingWentWrong;

  /// No description provided for @catBank.
  ///
  /// In en, this message translates to:
  /// **'Fake bank / KYC'**
  String get catBank;

  /// No description provided for @catLottery.
  ///
  /// In en, this message translates to:
  /// **'Lottery / prize'**
  String get catLottery;

  /// No description provided for @catJob.
  ///
  /// In en, this message translates to:
  /// **'Job scam'**
  String get catJob;

  /// No description provided for @catInvestment.
  ///
  /// In en, this message translates to:
  /// **'Investment scam'**
  String get catInvestment;

  /// No description provided for @catLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan app'**
  String get catLoan;

  /// No description provided for @catDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery / courier'**
  String get catDelivery;

  /// No description provided for @catImpersonation.
  ///
  /// In en, this message translates to:
  /// **'Impersonation'**
  String get catImpersonation;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
