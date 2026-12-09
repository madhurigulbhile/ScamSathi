// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get verdictTitle => 'एकूण निकाल';

  @override
  String get verdictHigh => 'जास्त धोका: स्कॅम असण्याची शक्यता';

  @override
  String get verdictMedium => 'मध्यम धोका: सावध राहा';

  @override
  String get verdictLow => 'कमी धोका: स्कॅमची ठोस चिन्हे नाहीत';

  @override
  String get verdictMixed =>
      'आमच्या तपासण्यांचे संकेत संमिश्र आहेत. काहीही करण्यापूर्वी अधिकृत स्रोताकडून खात्री करा.';

  @override
  String get verdictNoAi =>
      'AI विश्लेषण उपलब्ध नव्हते, म्हणून हा निकाल फक्त नियमांवर आधारित तपासणीवर आहे.';

  @override
  String get verdictReasons => 'मुख्य कारणे';

  @override
  String get verdictLinkListed =>
      'या मेसेजमधील एक लिंक URLhaus मध्ये धोकादायक म्हणून नोंदलेली आहे.';

  @override
  String get verdictLowNote =>
      'कमी धोका म्हणजे सुरक्षित असा नाही. तुमचा OTP किंवा PIN कधीही शेअर करू नका.';

  @override
  String get verdictBasis =>
      'नियमांवर आधारित तपासणी, AI विश्लेषण आणि लिंक तपासणी यांचा एकत्रित निकाल.';

  @override
  String get catOtp => 'OTP / पासवर्ड चोरी';

  @override
  String get catPhishing => 'फिशिंग लिंक';

  @override
  String get catUpiQr => 'UPI / QR स्कॅम';

  @override
  String get catThreat => 'धमकी / दबाव';

  @override
  String get featureScreenshotTitle => 'स्क्रीनशॉट स्कॅनर';

  @override
  String get featureScreenshotDesc =>
      'संशयास्पद मेसेजचा स्क्रीनशॉट अपलोड करा आणि AI कडून तपासा.';

  @override
  String get shotScreenTitle => 'स्क्रीनशॉट स्कॅन करा';

  @override
  String get shotHeading => 'स्क्रीनशॉट तपासा';

  @override
  String get shotPrivacy =>
      'स्क्रीनशॉट तपासणीसाठी Gemini AI ला पाठवला जातो. ScamSathi तो साठवत नाही. आधी OTP आणि अकाउंट नंबरसारखी खासगी माहिती लपवा.';

  @override
  String get shotPickButton => 'स्क्रीनशॉट निवडा';

  @override
  String get shotChangeButton => 'दुसरा स्क्रीनशॉट निवडा';

  @override
  String get shotNoImage => 'कृपया आधी एक स्क्रीनशॉट निवडा.';

  @override
  String get shotTooBig =>
      'ही इमेज खूप मोठी आहे. कृपया 5 MB पेक्षा लहान इमेज निवडा.';

  @override
  String get shotBadType => 'कृपया PNG, JPG किंवा WebP इमेज निवडा.';

  @override
  String get shotExtracted => 'स्क्रीनशॉटमध्ये सापडलेला मजकूर';

  @override
  String get shotNoText => 'या इमेजमध्ये वाचता येईल असा मजकूर सापडला नाही.';

  @override
  String get featureQrTitle => 'QR कोड स्कॅनर';

  @override
  String get featureQrDesc =>
      'QR कोड स्कॅन करा आणि त्यातील लिंक किंवा UPI ID तपासा.';

  @override
  String get qrScanTitle => 'QR कोड स्कॅन करा';

  @override
  String get qrPointCamera => 'तुमचा कॅमेरा QR कोडकडे धरा.';

  @override
  String get qrScanAgain => 'पुन्हा स्कॅन करा';

  @override
  String get qrCameraDenied =>
      'कॅमेऱ्याची परवानगी मिळाली नाही. ब्राउझर किंवा फोनच्या सेटिंगमध्ये कॅमेरा सुरू करा आणि पुन्हा प्रयत्न करा.';

  @override
  String get qrCameraError =>
      'कॅमेरा सुरू करता आला नाही. दुसरे कोणते अॅप तो वापरत नाही ना ते पाहा.';

  @override
  String get qrKindLink => 'लिंक सापडली';

  @override
  String get qrKindUpi => 'UPI पेमेंट QR कोड';

  @override
  String get qrKindText => 'टेक्स्ट QR कोड';

  @override
  String get qrUpiWarning =>
      'पैसे मिळवण्यासाठी कधीही QR स्कॅन करू नका किंवा UPI PIN टाकू नका. PIN फक्त पैसे पाठवण्यासाठी लागतो.';

  @override
  String get qrTextWarning =>
      'या QR कोडमध्ये फक्त मजकूर आहे. त्यातील सूचनांवर विश्वास ठेवू नका.';

  @override
  String get qrPayee => 'प्राप्तकर्त्याचे नाव';

  @override
  String get qrAmount => 'मागितलेली रक्कम';

  @override
  String get qrChecking => 'तपासणी सुरू आहे...';

  @override
  String get qrListed =>
      'सावधान: ही लिंक URLhaus मध्ये धोकादायक म्हणून नोंदलेली आहे.';

  @override
  String get qrNotListed =>
      'URLhaus मध्ये सापडली नाही. याचा अर्थ ती सुरक्षित आहे असा नाही.';

  @override
  String get qrCheckFailed =>
      'तपासणी पूर्ण झाली नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get homeBannerTitle => 'सुरक्षित राहा. सतर्क राहा.';

  @override
  String get homeBannerSubtitle =>
      'संशयास्पद लिंक ओळखण्यासाठी आणि ऑनलाइन फसवणुकीबद्दल जाणून घेण्यासाठी तुमचा डिजिटल साथी.';

  @override
  String get exploreTitle => 'ScamSathi एक्सप्लोर करा';

  @override
  String get featureEmergencyTitle => 'आपत्कालीन मदत';

  @override
  String get featureEmergencyDesc => 'फसवणूक झाली? आता काय करायचे ते पाहा.';

  @override
  String get featureLinksTitle => 'संशयास्पद लिंक तपासा';

  @override
  String get featureLinksDesc => 'URLhaus वापरून URL तपासा.';

  @override
  String get featureMessageTitle => 'स्कॅम मेसेज चेकर';

  @override
  String get featureMessageDesc =>
      'संशयास्पद SMS, WhatsApp मेसेज आणि ईमेलचे AI द्वारे विश्लेषण करा.';

  @override
  String get featureHistoryTitle => 'स्कॅन हिस्ट्री';

  @override
  String get featureHistoryDesc => 'तुमचे सेव्ह केलेले स्कॅन आणि निकाल पाहा.';

  @override
  String get featureLearnTitle => 'स्कॅमबद्दल जाणून घ्या';

  @override
  String get featureLearnDesc =>
      'स्वतःचे संरक्षण करण्याचे व्यावहारिक मार्ग शिका.';

  @override
  String get featureQuizTitle => 'स्कॅम जागरूकता क्विझ';

  @override
  String get featureQuizDesc => '10 प्रश्नांद्वारे तुमचे ज्ञान तपासा.';

  @override
  String get homeFooter =>
      'तुमचा OTP, PIN किंवा पासवर्ड कोणाशीही शेअर करू नका.';

  @override
  String get tooltipHistory => 'स्कॅन हिस्ट्री';

  @override
  String get tooltipLogout => 'लॉगआउट';

  @override
  String get logoutTitle => 'लॉगआउट';

  @override
  String get logoutConfirm => 'तुम्हाला ScamSathi मधून लॉगआउट करायचे आहे का?';

  @override
  String get cancel => 'रद्द करा';

  @override
  String get chooseLanguage => 'भाषा निवडा';

  @override
  String get checkerTitle => 'ScamSathi AI चेकर';

  @override
  String get checkerHeading => 'स्मार्ट स्कॅम ओळख';

  @override
  String get checkerSubheading =>
      'AI आणि URLhaus च्या मदतीने संशयास्पद मेसेज आणि त्यातील लिंक तपासा.';

  @override
  String get checkerWhereReceived => 'हा मेसेज तुम्हाला कुठे मिळाला?';

  @override
  String get platformWhatsApp => 'WhatsApp मेसेज';

  @override
  String get platformSms => 'SMS / टेक्स्ट मेसेज';

  @override
  String get platformEmail => 'ईमेल';

  @override
  String get platformOther => 'इतर';

  @override
  String get checkerPasteLabel => 'तुमचा मेसेज पेस्ट करा';

  @override
  String get checkerPasteHint =>
      'संशयास्पद SMS, WhatsApp किंवा ईमेलचा मजकूर इथे पेस्ट करा...';

  @override
  String get analyzeButton => 'मेसेज आणि लिंक तपासा';

  @override
  String get analyzingButton => 'मेसेज आणि लिंक तपासले जात आहेत...';

  @override
  String get analyzingNote =>
      'AI विश्लेषण आणि URL तपासणी सुरू आहे. यास थोडा वेळ लागू शकतो.';

  @override
  String get errEmptyMessage => 'कृपया तपासण्यासाठी मेसेज लिहा.';

  @override
  String get errTooLong =>
      'मेसेज 10,000 अक्षरांपर्यंत किंवा त्यापेक्षा कमी असावा.';

  @override
  String get errConnect =>
      'सेवेशी कनेक्ट होऊ शकले नाही. तुमचे नेटवर्क, बॅकएंड सर्व्हर आणि API पत्ता तपासा.';

  @override
  String errInvalidResponse(String code) {
    return 'सर्व्हरने अवैध प्रतिसाद दिला (HTTP $code).';
  }

  @override
  String errRequestFailed(String code) {
    return 'विनंती HTTP $code सह अयशस्वी झाली.';
  }

  @override
  String get errUnexpected => 'अनपेक्षित त्रुटी आली. कृपया पुन्हा प्रयत्न करा.';

  @override
  String errAiPrefix(String message) {
    return 'AI विश्लेषण: $message';
  }

  @override
  String errLinkPrefix(String message) {
    return 'लिंक तपासणी: $message';
  }

  @override
  String get ruleTitle => 'त्वरित नियम तपासणी';

  @override
  String get ruleSubtitle =>
      'ही तुमच्या डिव्हाइसवर ज्ञात स्कॅम पॅटर्नवरून चालते.';

  @override
  String get ruleNoSignals => 'कोणतेही ज्ञात स्कॅम संकेत आढळले नाहीत';

  @override
  String get ruleHighRisk => 'उच्च धोका';

  @override
  String get ruleMediumRisk => 'मध्यम धोका';

  @override
  String get ruleLowRisk => 'कमी धोका';

  @override
  String get ruleScore => 'नियम स्कोअर';

  @override
  String get ruleWhy => 'हे संशयास्पद का मानले गेले';

  @override
  String get ruleDisclaimer =>
      'ही तपासणी फक्त ज्ञात पॅटर्न शोधते. ठग त्यांचे शब्द बदलत राहतात, म्हणून “कोणतेही संकेत आढळले नाहीत” याचा अर्थ मेसेज सुरक्षित आहे असा नाही.';

  @override
  String get aiTitle => 'AI विश्लेषणाचा निकाल';

  @override
  String get aiRiskHigh => 'उच्च धोका';

  @override
  String get aiRiskMedium => 'मध्यम धोका';

  @override
  String get aiRiskLow => 'कमी धोका';

  @override
  String get aiRiskUnknown => 'अज्ञात धोका';

  @override
  String selectedSource(String platform) {
    return 'निवडलेला स्रोत: $platform';
  }

  @override
  String get aiRiskScore => 'धोका स्कोअर';

  @override
  String get notAvailable => 'उपलब्ध नाही';

  @override
  String get aiSummary => 'AI सारांश';

  @override
  String get noSummary => 'सारांश उपलब्ध नाही.';

  @override
  String get aiCategories => 'संभाव्य स्कॅम श्रेणी';

  @override
  String get aiWarningSigns => 'इशाऱ्याचे संकेत';

  @override
  String get aiRecommendations => 'सुरक्षा सूचना';

  @override
  String get noDetails =>
      'कोणतीही विशिष्ट माहिती मिळाली नाही. सावधगिरी बाळगत राहा.';

  @override
  String get aiSavedNote =>
      'यशस्वी AI स्कॅन स्कॅन हिस्ट्रीमध्ये सेव्ह केले जातात.';

  @override
  String get linkTitle => 'स्मार्ट लिंक ओळख';

  @override
  String get linkNone =>
      'या मेसेजमध्ये ओळखता येईल अशी कोणतीही लिंक आढळली नाही.';

  @override
  String linkCount(String count) {
    return '$count लिंक आढळल्या';
  }

  @override
  String get linkNoneDetail =>
      'मेसेजमध्ये ही तपासणी ओळखू शकेल अशी लिंक नव्हती. याचा अर्थ मेसेज स्वतः सुरक्षित आहे असा नाही.';

  @override
  String get linkUnknownUrl => 'अज्ञात URL';

  @override
  String get linkNoDetails => 'माहिती उपलब्ध नाही.';

  @override
  String get linkStatusListed => 'हानिकारक URL ची नोंद आढळली';

  @override
  String get linkStatusNotFound => 'URLhaus मध्ये आढळले नाही';

  @override
  String get linkStatusError => 'तपासणी अयशस्वी झाली';

  @override
  String get linkStatusUnknown => 'स्थिती अज्ञात';

  @override
  String get linkMsgListed =>
      'इशारा: ही URL URLhaus च्या मालवेअर अहवालांमध्ये नोंदलेली आहे.';

  @override
  String get linkMsgNotFound =>
      'हीच URL URLhaus मध्ये आढळली नाही. याचा अर्थ ती सुरक्षित आहे असे नाही.';

  @override
  String linkUrlStatus(String status) {
    return 'URL ची स्थिती: $status';
  }

  @override
  String linkReference(String reference) {
    return 'URLhaus संदर्भ: $reference';
  }

  @override
  String linkSkipped(String count) {
    return '$count अतिरिक्त लिंक तपासल्या गेल्या नाहीत.';
  }

  @override
  String get linkDisclaimer =>
      'महत्त्वाचे: “URLhaus मध्ये आढळले नाही” याचा अर्थ लिंक सुरक्षित आहे असा नाही. नव्याने तयार झालेल्या किंवा तक्रार न झालेल्या हानिकारक लिंक यादीत नसू शकतात. संशयास्पद लिंक उघडू नका.';

  @override
  String get sigOtpRequestTitle => 'OTP / PIN / CVV / पासवर्ड मागतो';

  @override
  String get sigOtpRequestDesc =>
      'बँका आणि खऱ्या कंपन्या तुम्हाला कधीही OTP, PIN, CVV किंवा पासवर्ड शेअर करायला सांगत नाहीत.';

  @override
  String get sigUrgencyTitle => 'खोटी घाई निर्माण करतो';

  @override
  String get sigUrgencyDesc =>
      'ठग तुम्हाला घाईत टाकतात, म्हणजे तुम्हाला विचार करायला किंवा पडताळणी करायला वेळ मिळत नाही.';

  @override
  String get sigKycUpdateTitle => 'KYC अपडेट / पडताळणीचा दबाव';

  @override
  String get sigKycUpdateDesc =>
      'भारतात बँकेची माहिती चोरण्याचा अतिशय सामान्य मार्ग म्हणजे “KYC बाकी आहे” असे बनावट मेसेज.';

  @override
  String get sigAccountThreatTitle =>
      'अकाउंट, कार्ड किंवा SIM ब्लॉक करण्याची धमकी देतो';

  @override
  String get sigAccountThreatDesc =>
      'ब्लॉक किंवा बंद करण्याची धमकी तुम्हाला घाबरवून लिंक उघडायला किंवा कॉल करायला लावण्यासाठी दिली जाते.';

  @override
  String get sigDigitalArrestTitle =>
      'डिजिटल अरेस्ट / बनावट पोलीस किंवा एजन्सीची धमकी';

  @override
  String get sigDigitalArrestDesc =>
      'कोणतीही एजन्सी (CBI, पोलीस, कस्टम्स, TRAI) व्हिडिओ कॉल किंवा फोन कॉलवर कोणालाही अटक करत नाही किंवा त्याची चौकशी करत नाही.';

  @override
  String get sigUpiRefundTitle =>
      'UPI / QR परतावा किंवा “चुकून पाठवले” ही युक्ती';

  @override
  String get sigUpiRefundDesc =>
      'पैसे मिळवण्यासाठी तुम्हाला कधीही QR कोड स्कॅन करण्याची किंवा रिक्वेस्ट मंजूर करण्याची गरज नसते.';

  @override
  String get sigFakeJobTitle => 'बनावट नोकरी / सोप्या कमाईची ऑफर';

  @override
  String get sigFakeJobDesc =>
      'जास्त रोजच्या कमाईचे आमिष दाखवणाऱ्या वर्क-फ्रॉम-होम आणि टास्कवर आधारित नोकऱ्या ही सामान्य फसवणूक आहे.';

  @override
  String get sigPrizeLotteryTitle => 'बक्षीस / लॉटरीचा दावा';

  @override
  String get sigPrizeLotteryDesc =>
      'ज्या स्पर्धेत तुम्ही भाग घेतलाच नाही ती तुम्ही जिंकू शकत नाही. असे मेसेज फी किंवा वैयक्तिक माहिती मिळवण्यासाठी असतात.';

  @override
  String get sigCourierCustomsTitle => 'कुरिअर / पार्सल / कस्टम्सची समस्या';

  @override
  String get sigCourierCustomsDesc =>
      'बनावट कुरिअर आणि कस्टम्स मेसेज फी मागतात किंवा डिजिटल अरेस्ट स्कॅमकडे घेऊन जातात.';

  @override
  String get sigLoanOfferTitle => 'त्वरित कर्जाची ऑफर';

  @override
  String get sigLoanOfferDesc =>
      'पडताळणी न केलेले इन्स्टंट-लोन अॅप्स अनेकदा छुपी फी आकारतात किंवा तुमच्या डेटाचा गैरवापर करतात.';

  @override
  String get sigLoanHarassmentTitle =>
      'फोटो / कॉन्टॅक्ट्स लीक करण्याची किंवा गैरवापराची धमकी';

  @override
  String get sigLoanHarassmentDesc =>
      'लोन अॅपवाले अनेकदा तुमच्या कॉन्टॅक्ट्सना एडिट केलेले फोटो पाठवण्याची धमकी देऊन त्रास देतात. हा गुन्हा आहे, याची तक्रार करा.';

  @override
  String get sigUpfrontFeeTitle => 'आधीच फी मागतो';

  @override
  String get sigUpfrontFeeDesc =>
      'खऱ्या नोकऱ्या, कर्जे किंवा बक्षिसांसाठी आधी फी भरावी लागत नाही.';

  @override
  String get sigRemoteAccessTitle => 'रिमोट-अॅक्सेस अॅप इन्स्टॉल करायला सांगतो';

  @override
  String get sigRemoteAccessDesc =>
      'AnyDesk किंवा TeamViewer सारख्या अॅप्समुळे ठग तुमचा फोन किंवा PC पाहू आणि चालवू शकतो, बँकिंग अॅप्ससह.';

  @override
  String get sigApkFileTitle => 'APK फाइल इन्स्टॉल करायला सांगतो';

  @override
  String get sigApkFileDesc =>
      'बनावट बँक आणि सरकारी अॅप्स Play Store च्या बाहेर APK फाइल म्हणून पसरवली जातात.';

  @override
  String get sigLinkShortenerTitle => 'लहान केलेली लिंक वापरतो';

  @override
  String get sigLinkShortenerDesc =>
      'लहान लिंक खरा पत्ता लपवतात, त्यामुळे त्या कुठे घेऊन जातील हे तुम्हाला कळत नाही.';

  @override
  String get sigIpAddressLinkTitle => 'लिंकमध्ये थेट IP अॅड्रेस आहे';

  @override
  String get sigIpAddressLinkDesc =>
      'खऱ्या सेवा लिंकमध्ये डोमेन नावे वापरतात, संख्यात्मक IP अॅड्रेस नाही.';

  @override
  String get featureReportsTitle => 'समुदाय अहवाल';

  @override
  String get featureReportsDesc =>
      'फोन नंबर, UPI ID आणि लिंक तपासा किंवा तक्रार करा.';

  @override
  String get communityReportsTitle => 'समुदाय अहवाल';

  @override
  String get checkTab => 'तपासा';

  @override
  String get reportTab => 'तक्रार करा';

  @override
  String get typePhone => 'फोन';

  @override
  String get typeUpi => 'UPI ID';

  @override
  String get typeLink => 'लिंक';

  @override
  String get valueLabel => 'नंबर, UPI ID किंवा लिंक';

  @override
  String get categoryLabel => 'स्कॅमचा प्रकार';

  @override
  String get noteLabel => 'काय झाले? (पर्यायी)';

  @override
  String get checkButton => 'तपासा';

  @override
  String get reportButton => 'तक्रार पाठवा';

  @override
  String get noReports =>
      'अद्याप कोणतीही तक्रार नाही. म्हणजे हे सुरक्षित आहे असे नाही.';

  @override
  String reportedByCount(int count) {
    return '$count लोकांनी तक्रार केली';
  }

  @override
  String get reportThanks => 'धन्यवाद! तुमची तक्रार पाठवली गेली आहे.';

  @override
  String get alreadyReported => 'तुम्ही याची तक्रार आधीच केली आहे.';

  @override
  String get invalidValue => 'कृपया योग्य माहिती टाका.';

  @override
  String get somethingWentWrong =>
      'काहीतरी चूक झाली. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get catBank => 'बनावट बँक / KYC';

  @override
  String get catLottery => 'लॉटरी / बक्षीस';

  @override
  String get catJob => 'नोकरी स्कॅम';

  @override
  String get catInvestment => 'गुंतवणूक स्कॅम';

  @override
  String get catLoan => 'लोन अॅप';

  @override
  String get catDelivery => 'डिलिव्हरी / कुरिअर';

  @override
  String get catImpersonation => 'दुसऱ्याचे सोंग घेणे';

  @override
  String get catOther => 'इतर';
}
