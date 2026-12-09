// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get verdictTitle => 'कुल मिलाकर नतीजा';

  @override
  String get verdictHigh => 'ज़्यादा जोखिम: स्कैम होने की संभावना';

  @override
  String get verdictMedium => 'मध्यम जोखिम: सावधान रहें';

  @override
  String get verdictLow => 'कम जोखिम: स्कैम के मज़बूत संकेत नहीं';

  @override
  String get verdictMixed =>
      'हमारी जाँचों के संकेत मिले-जुले हैं। कुछ भी करने से पहले आधिकारिक स्रोत से पुष्टि करें।';

  @override
  String get verdictNoAi =>
      'AI विश्लेषण उपलब्ध नहीं था, इसलिए यह नतीजा सिर्फ नियम-आधारित जाँच पर है।';

  @override
  String get verdictReasons => 'मुख्य कारण';

  @override
  String get verdictLinkListed =>
      'इस मैसेज का एक लिंक URLhaus में खतरनाक के रूप में दर्ज है।';

  @override
  String get verdictLowNote =>
      'कम जोखिम का मतलब सुरक्षित नहीं है। अपना OTP या PIN कभी साझा न करें।';

  @override
  String get verdictBasis =>
      'नियम-आधारित जाँच, AI विश्लेषण और लिंक जाँच को मिलाकर।';

  @override
  String get catOtp => 'OTP / पासवर्ड चोरी';

  @override
  String get catPhishing => 'फिशिंग लिंक';

  @override
  String get catUpiQr => 'UPI / QR स्कैम';

  @override
  String get catThreat => 'धमकी / दबाव';

  @override
  String get featureScreenshotTitle => 'स्क्रीनशॉट स्कैनर';

  @override
  String get featureScreenshotDesc =>
      'संदिग्ध मैसेज का स्क्रीनशॉट अपलोड करें और AI से जँचवाएँ।';

  @override
  String get shotScreenTitle => 'स्क्रीनशॉट स्कैन करें';

  @override
  String get shotHeading => 'स्क्रीनशॉट जाँचें';

  @override
  String get shotPrivacy =>
      'स्क्रीनशॉट जाँच के लिए Gemini AI को भेजा जाता है। ScamSathi इसे सेव नहीं करता। पहले OTP और अकाउंट नंबर जैसी निजी जानकारी छिपा लें।';

  @override
  String get shotPickButton => 'स्क्रीनशॉट चुनें';

  @override
  String get shotChangeButton => 'दूसरा स्क्रीनशॉट चुनें';

  @override
  String get shotNoImage => 'कृपया पहले एक स्क्रीनशॉट चुनें।';

  @override
  String get shotTooBig =>
      'यह इमेज बहुत बड़ी है। कृपया 5 MB से छोटी इमेज चुनें।';

  @override
  String get shotBadType => 'कृपया PNG, JPG या WebP इमेज चुनें।';

  @override
  String get shotExtracted => 'स्क्रीनशॉट में मिला टेक्स्ट';

  @override
  String get shotNoText => 'इस इमेज में पढ़ने लायक टेक्स्ट नहीं मिला।';

  @override
  String get featureQrTitle => 'QR कोड स्कैनर';

  @override
  String get featureQrDesc =>
      'QR कोड स्कैन करें और उसके अंदर का लिंक या UPI ID जाँचें।';

  @override
  String get qrScanTitle => 'QR कोड स्कैन करें';

  @override
  String get qrPointCamera => 'अपना कैमरा QR कोड की ओर रखें।';

  @override
  String get qrScanAgain => 'फिर से स्कैन करें';

  @override
  String get qrCameraDenied =>
      'कैमरे की अनुमति नहीं मिली। ब्राउज़र या फ़ोन की सेटिंग में कैमरा चालू करें और फिर प्रयास करें।';

  @override
  String get qrCameraError =>
      'कैमरा चालू नहीं हो सका। देखें कि कोई और ऐप उसे इस्तेमाल न कर रहा हो।';

  @override
  String get qrKindLink => 'लिंक मिला';

  @override
  String get qrKindUpi => 'UPI पेमेंट QR कोड';

  @override
  String get qrKindText => 'टेक्स्ट QR कोड';

  @override
  String get qrUpiWarning =>
      'पैसे पाने के लिए कभी QR स्कैन न करें और न ही UPI PIN डालें। PIN सिर्फ पैसे भेजने के लिए चाहिए।';

  @override
  String get qrTextWarning =>
      'इस QR कोड में सिर्फ टेक्स्ट है। इसमें लिखे निर्देशों पर भरोसा न करें।';

  @override
  String get qrPayee => 'पाने वाले का नाम';

  @override
  String get qrAmount => 'माँगी गई रकम';

  @override
  String get qrChecking => 'जाँच हो रही है...';

  @override
  String get qrListed =>
      'चेतावनी: यह लिंक URLhaus में खतरनाक के रूप में दर्ज है।';

  @override
  String get qrNotListed =>
      'URLhaus में नहीं मिला। इसका मतलब यह नहीं कि यह सुरक्षित है।';

  @override
  String get qrCheckFailed =>
      'जाँच पूरी नहीं हो सकी। कृपया फिर से प्रयास करें।';

  @override
  String get homeBannerTitle => 'सुरक्षित रहें। सतर्क रहें।';

  @override
  String get homeBannerSubtitle =>
      'संदिग्ध लिंक पहचानने और ऑनलाइन स्कैम के बारे में जानने के लिए आपका डिजिटल साथी।';

  @override
  String get exploreTitle => 'ScamSathi एक्सप्लोर करें';

  @override
  String get featureEmergencyTitle => 'आपातकालीन मदद';

  @override
  String get featureEmergencyDesc => 'ठगी हो गई? अभी क्या करना है, जानें।';

  @override
  String get featureLinksTitle => 'संदिग्ध लिंक जाँचें';

  @override
  String get featureLinksDesc => 'URLhaus से किसी URL की जाँच करें।';

  @override
  String get featureMessageTitle => 'स्कैम मैसेज चेकर';

  @override
  String get featureMessageDesc =>
      'संदिग्ध SMS, WhatsApp मैसेज और ईमेल का AI से विश्लेषण करें।';

  @override
  String get featureHistoryTitle => 'स्कैन हिस्ट्री';

  @override
  String get featureHistoryDesc => 'अपने सेव किए गए स्कैन और नतीजे देखें।';

  @override
  String get featureLearnTitle => 'स्कैम के बारे में जानें';

  @override
  String get featureLearnDesc =>
      'खुद को सुरक्षित रखने के व्यावहारिक तरीके जानें।';

  @override
  String get featureQuizTitle => 'स्कैम जागरूकता क्विज़';

  @override
  String get featureQuizDesc => '10 सवालों से अपनी जानकारी परखें।';

  @override
  String get homeFooter => 'अपना OTP, PIN या पासवर्ड किसी के साथ साझा न करें।';

  @override
  String get tooltipHistory => 'स्कैन हिस्ट्री';

  @override
  String get tooltipLogout => 'लॉगआउट';

  @override
  String get logoutTitle => 'लॉगआउट';

  @override
  String get logoutConfirm => 'क्या आप ScamSathi से लॉगआउट करना चाहते हैं?';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get chooseLanguage => 'भाषा चुनें';

  @override
  String get checkerTitle => 'ScamSathi AI चेकर';

  @override
  String get checkerHeading => 'स्मार्ट स्कैम पहचान';

  @override
  String get checkerSubheading =>
      'AI और URLhaus की मदद से संदिग्ध मैसेज और उनके लिंक जाँचें।';

  @override
  String get checkerWhereReceived => 'यह मैसेज आपको कहाँ मिला?';

  @override
  String get platformWhatsApp => 'WhatsApp मैसेज';

  @override
  String get platformSms => 'SMS / टेक्स्ट मैसेज';

  @override
  String get platformEmail => 'ईमेल';

  @override
  String get platformOther => 'अन्य';

  @override
  String get checkerPasteLabel => 'अपना मैसेज पेस्ट करें';

  @override
  String get checkerPasteHint =>
      'संदिग्ध SMS, WhatsApp या ईमेल का टेक्स्ट यहाँ पेस्ट करें...';

  @override
  String get analyzeButton => 'मैसेज और लिंक जाँचें';

  @override
  String get analyzingButton => 'मैसेज और लिंक जाँचे जा रहे हैं...';

  @override
  String get analyzingNote =>
      'AI विश्लेषण और URL जाँच चल रही है। इसमें थोड़ा समय लग सकता है।';

  @override
  String get errEmptyMessage => 'कृपया जाँचने के लिए मैसेज लिखें।';

  @override
  String get errTooLong => 'मैसेज 10,000 अक्षरों या उससे कम का होना चाहिए।';

  @override
  String get errConnect =>
      'सेवा से कनेक्ट नहीं हो सका। अपना नेटवर्क, बैकएंड सर्वर और API पता जाँचें।';

  @override
  String errInvalidResponse(String code) {
    return 'सर्वर ने अमान्य जवाब दिया (HTTP $code)।';
  }

  @override
  String errRequestFailed(String code) {
    return 'अनुरोध HTTP $code के साथ विफल रहा।';
  }

  @override
  String get errUnexpected =>
      'कोई अनपेक्षित त्रुटि हुई। कृपया दोबारा कोशिश करें।';

  @override
  String errAiPrefix(String message) {
    return 'AI विश्लेषण: $message';
  }

  @override
  String errLinkPrefix(String message) {
    return 'लिंक जाँच: $message';
  }

  @override
  String get ruleTitle => 'तुरंत नियम जाँच';

  @override
  String get ruleSubtitle => 'यह आपके डिवाइस पर ज्ञात स्कैम पैटर्न से चलती है।';

  @override
  String get ruleNoSignals => 'कोई ज्ञात स्कैम संकेत नहीं मिला';

  @override
  String get ruleHighRisk => 'उच्च जोखिम';

  @override
  String get ruleMediumRisk => 'मध्यम जोखिम';

  @override
  String get ruleLowRisk => 'कम जोखिम';

  @override
  String get ruleScore => 'नियम स्कोर';

  @override
  String get ruleWhy => 'इसे संदिग्ध क्यों माना गया';

  @override
  String get ruleDisclaimer =>
      'यह जाँच केवल ज्ञात पैटर्न देखती है। ठग अपने शब्द बदलते रहते हैं, इसलिए “कोई संकेत नहीं मिला” का मतलब यह नहीं कि मैसेज सुरक्षित है।';

  @override
  String get aiTitle => 'AI विश्लेषण का नतीजा';

  @override
  String get aiRiskHigh => 'उच्च जोखिम';

  @override
  String get aiRiskMedium => 'मध्यम जोखिम';

  @override
  String get aiRiskLow => 'कम जोखिम';

  @override
  String get aiRiskUnknown => 'अज्ञात जोखिम';

  @override
  String selectedSource(String platform) {
    return 'चुना गया स्रोत: $platform';
  }

  @override
  String get aiRiskScore => 'जोखिम स्कोर';

  @override
  String get notAvailable => 'उपलब्ध नहीं';

  @override
  String get aiSummary => 'AI सारांश';

  @override
  String get noSummary => 'कोई सारांश उपलब्ध नहीं।';

  @override
  String get aiCategories => 'संभावित स्कैम श्रेणियाँ';

  @override
  String get aiWarningSigns => 'चेतावनी के संकेत';

  @override
  String get aiRecommendations => 'सुरक्षा सुझाव';

  @override
  String get noDetails => 'कोई विशेष जानकारी नहीं मिली। सावधानी बरतते रहें।';

  @override
  String get aiSavedNote => 'सफल AI स्कैन स्कैन हिस्ट्री में सेव किए जाते हैं।';

  @override
  String get linkTitle => 'स्मार्ट लिंक पहचान';

  @override
  String get linkNone => 'इस मैसेज में कोई पहचानने योग्य लिंक नहीं मिला।';

  @override
  String linkCount(String count) {
    return '$count लिंक मिले';
  }

  @override
  String get linkNoneDetail =>
      'मैसेज में ऐसा कोई लिंक नहीं था जिसे यह चेकर पहचान सके। इसका मतलब यह नहीं कि मैसेज खुद सुरक्षित है।';

  @override
  String get linkUnknownUrl => 'अज्ञात URL';

  @override
  String get linkNoDetails => 'कोई जानकारी उपलब्ध नहीं।';

  @override
  String get linkStatusListed => 'हानिकारक URL की लिस्टिंग मिली';

  @override
  String get linkStatusNotFound => 'URLhaus में नहीं मिला';

  @override
  String get linkStatusError => 'जाँच विफल रही';

  @override
  String get linkStatusUnknown => 'स्थिति अज्ञात';

  @override
  String get linkMsgListed =>
      'चेतावनी: यह URL URLhaus की मैलवेयर रिपोर्ट में दर्ज है।';

  @override
  String get linkMsgNotFound =>
      'यह सटीक URL URLhaus में नहीं मिला। इसका मतलब यह नहीं कि यह सुरक्षित है।';

  @override
  String linkUrlStatus(String status) {
    return 'URL की स्थिति: $status';
  }

  @override
  String linkReference(String reference) {
    return 'URLhaus संदर्भ: $reference';
  }

  @override
  String linkSkipped(String count) {
    return '$count अतिरिक्त लिंक की जाँच नहीं हुई।';
  }

  @override
  String get linkDisclaimer =>
      'ज़रूरी: “URLhaus में नहीं मिला” का मतलब यह नहीं कि लिंक सुरक्षित है। नए बने या रिपोर्ट न हुए हानिकारक लिंक लिस्ट में न हों, यह हो सकता है। संदिग्ध लिंक न खोलें।';

  @override
  String get sigOtpRequestTitle => 'OTP / PIN / CVV / पासवर्ड माँगता है';

  @override
  String get sigOtpRequestDesc =>
      'बैंक और असली कंपनियाँ कभी आपसे OTP, PIN, CVV या पासवर्ड साझा करने को नहीं कहतीं।';

  @override
  String get sigUrgencyTitle => 'झूठी जल्दबाज़ी पैदा करता है';

  @override
  String get sigUrgencyDesc =>
      'ठग आपको जल्दी में डालते हैं, ताकि आपके पास सोचने या जाँचने का समय न रहे।';

  @override
  String get sigKycUpdateTitle => 'KYC अपडेट / वेरिफिकेशन का दबाव';

  @override
  String get sigKycUpdateDesc =>
      'भारत में बैंक की जानकारी चुराने का एक बहुत आम तरीका “KYC बाकी है” वाले नकली मैसेज हैं।';

  @override
  String get sigAccountThreatTitle =>
      'अकाउंट, कार्ड या SIM ब्लॉक करने की धमकी देता है';

  @override
  String get sigAccountThreatDesc =>
      'ब्लॉक या बंद करने की धमकी आपको डराकर लिंक खुलवाने या कॉल करवाने के लिए दी जाती है।';

  @override
  String get sigDigitalArrestTitle =>
      'डिजिटल अरेस्ट / नकली पुलिस या एजेंसी की धमकी';

  @override
  String get sigDigitalArrestDesc =>
      'कोई भी एजेंसी (CBI, पुलिस, कस्टम, TRAI) वीडियो कॉल या फ़ोन कॉल पर किसी को गिरफ़्तार या उसकी जाँच नहीं करती।';

  @override
  String get sigUpiRefundTitle =>
      'UPI / QR रिफ़ंड या “गलती से भेज दिए” वाली चाल';

  @override
  String get sigUpiRefundDesc =>
      'पैसे पाने के लिए आपको कभी QR कोड स्कैन करने या रिक्वेस्ट मंज़ूर करने की ज़रूरत नहीं होती।';

  @override
  String get sigFakeJobTitle => 'नकली नौकरी / आसान कमाई का ऑफ़र';

  @override
  String get sigFakeJobDesc =>
      'ज़्यादा रोज़ाना कमाई का वादा करने वाली वर्क-फ़्रॉम-होम और टास्क वाली नौकरियाँ एक आम धोखाधड़ी हैं।';

  @override
  String get sigPrizeLotteryTitle => 'इनाम / लॉटरी का दावा';

  @override
  String get sigPrizeLotteryDesc =>
      'जिस प्रतियोगिता में आपने हिस्सा ही नहीं लिया, उसे आप जीत नहीं सकते। ऐसे मैसेज फ़ीस या निजी जानकारी हड़पने के लिए होते हैं।';

  @override
  String get sigCourierCustomsTitle => 'कूरियर / पार्सल / कस्टम की समस्या';

  @override
  String get sigCourierCustomsDesc =>
      'नकली कूरियर और कस्टम मैसेज फ़ीस माँगते हैं या डिजिटल अरेस्ट स्कैम की ओर ले जाते हैं।';

  @override
  String get sigLoanOfferTitle => 'तुरंत लोन का ऑफ़र';

  @override
  String get sigLoanOfferDesc =>
      'बिना जाँचे-परखे इंस्टेंट-लोन ऐप अक्सर छिपी फ़ीस लेते हैं या आपके डेटा का गलत इस्तेमाल करते हैं।';

  @override
  String get sigLoanHarassmentTitle =>
      'फ़ोटो / कॉन्टैक्ट लीक करने या गलत इस्तेमाल की धमकी';

  @override
  String get sigLoanHarassmentDesc =>
      'लोन ऐप वाले अक्सर आपके कॉन्टैक्ट्स को एडिट की हुई फ़ोटो भेजने की धमकी देकर परेशान करते हैं। यह अपराध है, इसकी रिपोर्ट करें।';

  @override
  String get sigUpfrontFeeTitle => 'पहले से फ़ीस माँगता है';

  @override
  String get sigUpfrontFeeDesc =>
      'असली नौकरी, लोन या इनाम के लिए पहले फ़ीस देने की ज़रूरत नहीं होती।';

  @override
  String get sigRemoteAccessTitle => 'रिमोट-एक्सेस ऐप इंस्टॉल करने को कहता है';

  @override
  String get sigRemoteAccessDesc =>
      'AnyDesk या TeamViewer जैसे ऐप से ठग आपका फ़ोन या PC देख और चला सकता है, बैंकिंग ऐप समेत।';

  @override
  String get sigApkFileTitle => 'APK फ़ाइल इंस्टॉल करने को कहता है';

  @override
  String get sigApkFileDesc =>
      'नकली बैंक और सरकारी ऐप Play Store के बाहर APK फ़ाइल के रूप में फैलाए जाते हैं।';

  @override
  String get sigLinkShortenerTitle => 'छोटा किया हुआ लिंक इस्तेमाल करता है';

  @override
  String get sigLinkShortenerDesc =>
      'छोटे लिंक असली पता छिपा देते हैं, इसलिए आप समझ नहीं सकते कि वे कहाँ ले जाएँगे।';

  @override
  String get sigIpAddressLinkTitle => 'लिंक में सीधा IP एड्रेस है';

  @override
  String get sigIpAddressLinkDesc =>
      'असली सेवाएँ लिंक में डोमेन नाम इस्तेमाल करती हैं, संख्या वाले IP एड्रेस नहीं।';

  @override
  String get featureReportsTitle => 'सामुदायिक रिपोर्ट';

  @override
  String get featureReportsDesc =>
      'फ़ोन नंबर, UPI ID और लिंक जाँचें या रिपोर्ट करें।';

  @override
  String get communityReportsTitle => 'सामुदायिक रिपोर्ट';

  @override
  String get checkTab => 'जाँचें';

  @override
  String get reportTab => 'रिपोर्ट करें';

  @override
  String get typePhone => 'फ़ोन';

  @override
  String get typeUpi => 'UPI ID';

  @override
  String get typeLink => 'लिंक';

  @override
  String get valueLabel => 'नंबर, UPI ID या लिंक';

  @override
  String get categoryLabel => 'स्कैम का प्रकार';

  @override
  String get noteLabel => 'क्या हुआ? (वैकल्पिक)';

  @override
  String get checkButton => 'जाँचें';

  @override
  String get reportButton => 'रिपोर्ट भेजें';

  @override
  String get noReports =>
      'अभी तक कोई रिपोर्ट नहीं। इसका मतलब यह नहीं कि यह सुरक्षित है।';

  @override
  String reportedByCount(int count) {
    return '$count लोगों ने रिपोर्ट किया';
  }

  @override
  String get reportThanks => 'धन्यवाद! आपकी रिपोर्ट भेज दी गई है।';

  @override
  String get alreadyReported => 'आप इसकी रिपोर्ट पहले ही कर चुके हैं।';

  @override
  String get invalidValue => 'कृपया सही जानकारी दर्ज करें।';

  @override
  String get somethingWentWrong =>
      'कुछ गड़बड़ हो गई। कृपया फिर से प्रयास करें।';

  @override
  String get catBank => 'फर्जी बैंक / KYC';

  @override
  String get catLottery => 'लॉटरी / इनाम';

  @override
  String get catJob => 'नौकरी स्कैम';

  @override
  String get catInvestment => 'निवेश स्कैम';

  @override
  String get catLoan => 'लोन ऐप';

  @override
  String get catDelivery => 'डिलीवरी / कूरियर';

  @override
  String get catImpersonation => 'किसी और का रूप धरना';

  @override
  String get catOther => 'अन्य';
}
