// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'एग्रीएआई निदान';

  @override
  String get commonCancel => 'रद्द करें';

  @override
  String get commonMenu => 'मेनू';

  @override
  String get commonNext => 'आगे बढ़ें';

  @override
  String get commonSave => 'सुरक्षित करें';

  @override
  String get commonDelete => 'हटाएं';

  @override
  String get commonMore => 'और विकल्प';

  @override
  String get commonViewReport => 'पीडीएफ रिपोर्ट देखें';

  @override
  String get navHome => 'डैशबोर्ड';

  @override
  String get navDisease => 'पत्ती विज़न';

  @override
  String get navIntegrated => 'एकीकृत सलाह';

  @override
  String get chatTitle => 'AgriAI से चैट करें';

  @override
  String get chatThinking => 'एग्रीएआई जवाब तैयार कर रहा है...';

  @override
  String get chatSubtitle => 'फसल के स्वास्थ्य और खेती पर उपयोगी जवाब पाएं।';

  @override
  String get chatWelcomeTitle => 'आपका कृषि सहायक';

  @override
  String get chatWelcomeGreeting =>
      'नमस्ते! AgriAI चैट में आपका स्वागत है। आज मैं आपकी कैसे मदद कर सकता हूँ?';

  @override
  String get chatWelcomeBody =>
      'अंग्रेज़ी, गुजराती या हिंदी में सवाल पूछें। जवाब AgriAI की फसल और मिट्टी संबंधी जानकारी पर आधारित हैं।';

  @override
  String get chatTryAsking => 'यह पूछकर देखें';

  @override
  String get chatSuggestionDisease => 'पत्तियों की बीमारी की पहचान कैसे करूं?';

  @override
  String get chatSuggestionSoil => 'मिट्टी का स्वास्थ्य खराब हो तो क्या करें?';

  @override
  String get chatSuggestionCropCare => 'मैं अपनी फसल की पैदावार कैसे बढ़ाऊं?';

  @override
  String get chatInputHint => 'अपनी फसल के बारे में पूछें...';

  @override
  String get chatNewConversation => 'नई बातचीत शुरू करें';

  @override
  String get chatConnectionRequired =>
      'चैट करने से पहले AgriAI सर्वर से जुड़ें। आगे बढ़ने के लिए साइन इन करें या खाता बनाएं।';

  @override
  String get chatSignIn => 'साइन इन करें';

  @override
  String get chatCreateAccount => 'खाता बनाएं';

  @override
  String chatResponseFailed(Object details) {
    return 'संदेश नहीं भेजा जा सका: $details';
  }

  @override
  String get chatSources => 'ज्ञान के स्रोत';

  @override
  String get navNotes => 'खेत की नोट्स';

  @override
  String get navMarketPrices => 'मंडी भाव';

  @override
  String get notesTitle => 'खेत की नोट्स';

  @override
  String get notesSyncNow => 'नोट्स सिंक करें';

  @override
  String get notesNew => 'नई नोट';

  @override
  String get notesSaveAs => 'नोट के रूप में सहेजें';

  @override
  String get notesSavedToast => 'नोट इस डिवाइस पर सुरक्षित है।';

  @override
  String get notesSaveFailed => 'नोट सुरक्षित नहीं हो सका। फिर कोशिश करें।';

  @override
  String get notesDelete => 'नोट हटाएं';

  @override
  String get notesDeleteConfirm => 'यह नोट और इसकी तस्वीरें हट जाएंगी।';

  @override
  String get notesEmptyTitle => 'अभी कोई नोट नहीं';

  @override
  String get notesEmptyBody =>
      'खेत में देखी गई बात बोलें या लिखें, और जरूरत हो तो फोटो जोड़ें।';

  @override
  String get notesSynced => 'नोट आपके खाते में सिंक हो गए।';

  @override
  String get notesSyncPending =>
      'इस डिवाइस पर सुरक्षित। कनेक्शन मिलने पर सिंक होंगे।';

  @override
  String get notesEdit => 'नोट संपादित करें';

  @override
  String get notesTitleField => 'नोट का शीर्षक';

  @override
  String get notesTitleHint => 'उदाहरण: गेहूं के पत्तों पर धब्बे';

  @override
  String get notesTranscriptField => 'आपने क्या देखा?';

  @override
  String get notesTranscriptHint => 'फसल, लक्षण या खेत की स्थिति बताएं।';

  @override
  String get notesSpeechUnavailable =>
      'इस डिवाइस पर आवाज़ से लिखना उपलब्ध नहीं है।';

  @override
  String get notesSpeak => 'बोलकर नोट जोड़ें';

  @override
  String get notesStopSpeaking => 'सुनना बंद करें';

  @override
  String get notesTakePhoto => 'फोटो लें';

  @override
  String get notesChoosePhoto => 'फोटो चुनें';

  @override
  String get notesPhotoFailed => 'फोटो लोड नहीं हुई। फिर कोशिश करें।';

  @override
  String get notesPhotoTitle => 'फ़ोटो';

  @override
  String get notesPhotoDownload => 'डिवाइस में सेव करें';

  @override
  String get notesPhotoSaved => 'फ़ोटो आपकी गैलरी में सेव हो गई।';

  @override
  String get notesPhotoSaveFailed => 'फ़ोटो सेव नहीं हो सकी। फिर कोशिश करें।';

  @override
  String get notesPrivateHint =>
      'आपके नोट और तस्वीरें केवल आपके खाते में दिखेंगी।';

  @override
  String get marketPricesTitle => 'मंडी भाव';

  @override
  String get marketPricesSubtitle => 'मंडियों में फसल के ताज़ा भाव देखें';

  @override
  String get marketPricesSearch => 'फसल, मंडी या जिले से खोजें';

  @override
  String get marketPricesLoading => 'मंडी भाव लोड हो रहे हैं…';

  @override
  String get marketPricesError =>
      'मंडी भाव नहीं मिल सके। इंटरनेट जांचकर फिर कोशिश करें।';

  @override
  String get marketPricesEmpty => 'अभी मंडी भाव उपलब्ध नहीं हैं।';

  @override
  String get marketPricesNoMatches => 'आपकी खोज से कोई भाव नहीं मिला।';

  @override
  String get marketPricesRefresh => 'भाव अपडेट करें';

  @override
  String get marketPricesUpdated => 'अपडेट';

  @override
  String get marketPricesModal => 'मॉडल भाव';

  @override
  String get marketPricesRange => 'न्यूनतम–अधिकतम';

  @override
  String get marketPricesDate => 'भाव की तारीख';

  @override
  String get marketPricesRetry => 'फिर कोशिश करें';

  @override
  String get marketPricesSource => 'सार्वजनिक मंडी भाव Farmer.in से';

  @override
  String get soilLabFindButton => 'मिट्टी जांच केंद्र खोजें';

  @override
  String get soilLabTitle => 'मिट्टी जांच प्रयोगशालाएं';

  @override
  String get soilLabSearchHint => 'लैब, शहर या जिले से खोजें';

  @override
  String get soilLabAllGujarat => 'पूरा गुजरात';

  @override
  String get soilLabLoadFailed => 'प्रयोगशालाओं की सूची लोड नहीं हो सकी।';

  @override
  String get soilLabNoDistrictMatch =>
      'आपके सेव किए जिले में कोई लैब नहीं मिली। अधिक देखने के लिए पूरा गुजरात चुनें।';

  @override
  String get soilLabNoResults => 'इस खोज से कोई लैब नहीं मिली।';

  @override
  String get soilLabVerifyNotice =>
      'सूची में दी जानकारी बदल सकती है। जाने से पहले पुष्टि करें।';

  @override
  String get soilLabPincode => 'पिन';

  @override
  String get soilLabPhone => 'फोन';

  @override
  String get soilLabCopyLocation => 'स्थान कॉपी करें';

  @override
  String get soilLabLocationCopied => 'स्थान कॉपी हो गया';

  @override
  String get navHistory => 'इतिहास';

  @override
  String get navProfile => 'किसान प्रोफ़ाइल';

  @override
  String get navSettings => 'सेटिंग्स';

  @override
  String get navHelp => 'सहायता एवं कृषि ज्ञान';

  @override
  String get onboardingTitle1 => 'सटीक पत्ती रोग निदान';

  @override
  String get onboardingDesc1 =>
      'अमरूद, पपीता, बैंगन, अरंडी और जीरा में 40 रोग श्रेणियों की पहचान ग्रेड-सीएएम हीटमैप व्याख्या के साथ।';

  @override
  String get onboardingTitle2 => 'मृदा स्वास्थ्य और एसएचएपी विश्लेषण';

  @override
  String get onboardingDesc2 =>
      '23 भौतिक-रासायनिक और स्पेक्ट्रल सेंसर मापदंडों का एक्सजीबूस्ट और एसएचएपी द्वारा गहन मूल्यांकन।';

  @override
  String get onboardingTitle3 => 'मल्टीमॉडल एकीकृत निर्णय';

  @override
  String get onboardingDesc3 =>
      'पत्ती रोग और मिट्टी के पोषक तत्वों को 122 कृषि नियमों के साथ मिलाकर सटीक उर्वरक और कीटनाशक सिफारिशें।';

  @override
  String get onboardingGetStarted => 'शुरू करें';

  @override
  String get onboardingSkip => 'छोड़ें';

  @override
  String get langEnglish => 'English (अंग्रेज़ी)';

  @override
  String get langHindi => 'हिन्दी (Hindi)';

  @override
  String get langGujarati => 'ગુજરાતી (गुजराती)';

  @override
  String get dashboardTitle => 'एग्रीएआई किसान पोर्टल';

  @override
  String get dashboardViewAll => 'सभी देखें';

  @override
  String get cropGuava => 'अमरूद (Guava)';

  @override
  String get cropPapaya => 'पपीता (Papaya)';

  @override
  String get cropBrinjal => 'बैंगन (Brinjal)';

  @override
  String get cropCastor => 'अरंडी (Castor)';

  @override
  String get cropCumin => 'जीरा (Cumin)';

  @override
  String get diseaseRunInference => 'पत्ती का स्वास्थ्य जाँचें';

  @override
  String get soilScreenTitle => 'मिट्टी स्वास्थ्य और पोषक तत्व विश्लेषण';

  @override
  String get soilSelectCrop => 'बोई गई फसल चुनें';

  @override
  String get soilPh => 'पीएच मान (pH)';

  @override
  String get soilConductivity => 'विद्युत चालकता (EC µS/cm)';

  @override
  String get soilNitrogen => 'नाइट्रोजन (N) kg/ha';

  @override
  String get soilPhosphorus => 'फास्फोरस (P) kg/ha';

  @override
  String get soilPotassium => 'पोटेशियम (K) kg/ha';

  @override
  String get soilCopper => 'तांबा / कॉपर (Cu) ppm';

  @override
  String get soilFerrous => 'लोहा / फेरस (Fe) ppm';

  @override
  String get soilManganese => 'मैंगनीज (Mn) ppm';

  @override
  String get soilSulphur => 'सल्फर / गंधक (S) ppm';

  @override
  String get soilZinc => 'जस्ता / जिंक (Zn) ppm';

  @override
  String get soilLai => 'पत्ती क्षेत्र सूचकांक (LAI)';

  @override
  String get soilTii => 'थर्मल इन्फ्रारेड सूचकांक (TII)';

  @override
  String get soilAri => 'एंथोसायनिन सूचकांक (ARI)';

  @override
  String get soilRbi => 'रेड-ब्लू सूचकांक (RBI)';

  @override
  String get soilCri => 'कैरोटीनॉयड सूचकांक (CRI)';

  @override
  String get soilFai => 'फोलियर अवशोषण सूचकांक (FAI)';

  @override
  String get soilMri => 'नमी परावर्तन सूचकांक (MRI)';

  @override
  String get soilHci => 'ह्यूमिक संरचना सूचकांक (HCI)';

  @override
  String get soilCnRatio => 'कार्बन-नाइट्रोजन अनुपात (C/N)';

  @override
  String get soilResultTitle => 'मिट्टी स्वास्थ्य परिणाम';

  @override
  String get soilStatusHealthy => 'स्वस्थ मिट्टी की स्थिति';

  @override
  String get soilStatusUnhealthy => 'अस्वस्थ / सुधार योग्य मिट्टी';

  @override
  String get soilStatusInconclusive => 'निष्कर्ष स्पष्ट नहीं — लैब जाँच आवश्यक';

  @override
  String soilInconclusiveHelp(Object features) {
    return 'ये रीडिंग मॉडल के प्रशिक्षण डेटा से बाहर हैं: $features। मॉडल विश्वसनीय स्वस्थ/अस्वस्थ परिणाम नहीं दे सकता। कृपया मिट्टी की प्रयोगशाला में जाँच करवाएँ।';
  }

  @override
  String soilInconclusiveSpeech(Object crop) {
    return '$crop के लिए मिट्टी की रिपोर्ट। इन रीडिंग के लिए मॉडल विश्वसनीय परिणाम नहीं दे सकता। कृपया मिट्टी की प्रयोगशाला में जाँच करवाएँ।';
  }

  @override
  String soilResultSpeechSummary(
    Object crop,
    Object status,
    Object probability,
  ) {
    return '$crop के लिए मिट्टी की रिपोर्ट। कुल स्थिति $status है और स्वास्थ्य स्कोर $probability प्रतिशत है।';
  }

  @override
  String soilInsightFeatureValue(Object feature, Object value, Object unit) {
    return '$feature: $value $unit';
  }

  @override
  String get soilBadgeHigh => 'अधिक ⚠';

  @override
  String get soilBadgeLow => 'कम ⬇';

  @override
  String get soilBadgeOptimal => 'उपयुक्त ✓';

  @override
  String get soilBadgeAcidicLow => 'अम्लीय (कम) ⬇';

  @override
  String get soilBadgeAlkalineHigh => 'क्षारीय (अधिक) ⚠';

  @override
  String get soilBadgeCheck => 'जाँचें ⚠';

  @override
  String get soilAdviceEcHigh =>
      'अधिक नमक पोषक तत्वों का अवशोषण रोकता है — साफ पानी से धोएँ या जिप्सम डालें।';

  @override
  String get soilAdviceEcLow =>
      'घुले हुए लवण बहुत कम हैं — संतुलित जैविक खाद या NPK डालें।';

  @override
  String get soilAdviceEcOptimal =>
      'स्वस्थ जड़ों की वृद्धि के लिए नमक का स्तर सुरक्षित है।';

  @override
  String get soilAdvicePhLow =>
      'मिट्टी अम्लीय है — pH संतुलित करने के लिए कृषि चूना डालें।';

  @override
  String get soilAdvicePhHigh =>
      'मिट्टी क्षारीय है — जिप्सम या जैविक खाद डालें।';

  @override
  String get soilAdvicePhOptimal =>
      'पोषक तत्वों के अवशोषण के लिए pH उपयुक्त सीमा में है।';

  @override
  String get soilAdviceNitrogenLow =>
      'नाइट्रोजन कम है — यूरिया या नाइट्रोजन युक्त जैविक खाद डालें।';

  @override
  String get soilAdviceNitrogenHigh =>
      'नाइट्रोजन अधिक है — पत्तियों की अत्यधिक वृद्धि रोकने के लिए यूरिया कम करें।';

  @override
  String get soilAdviceNitrogenOptimal =>
      'नाइट्रोजन का स्तर स्वस्थ वनस्पति वृद्धि में सहायक है।';

  @override
  String get soilAdvicePhosphorusLow =>
      'फॉस्फोरस कम है — जड़ों के पास DAP या SSP डालें।';

  @override
  String get soilAdvicePhosphorusOptimal =>
      'मजबूत जड़ों के विकास के लिए फॉस्फोरस पर्याप्त है।';

  @override
  String get soilAdvicePotassiumLow =>
      'पोटैशियम कम है — फल की गुणवत्ता और रोग प्रतिरोध के लिए MOP/SOP डालें।';

  @override
  String get soilAdvicePotassiumOptimal =>
      'पोटैशियम जल संतुलन और फसल की सहनशीलता बनाए रखता है।';

  @override
  String get soilAdviceSulphurLow =>
      'सल्फर कम है — एलिमेंटल सल्फर या जिप्सम डालें।';

  @override
  String get soilAdviceSulphurOptimal =>
      'प्रोटीन और तेल के निर्माण के लिए सल्फर पर्याप्त है।';

  @override
  String get soilAdviceZincLow =>
      'जिंक की कमी — जिंक सल्फेट (ZnSO4) मिट्टी में डालें या पत्तियों पर छिड़कें।';

  @override
  String get soilAdviceZincOptimal => 'जिंक का स्तर स्वस्थ सीमा में है।';

  @override
  String get soilAdviceIronLow =>
      'आयरन की कमी — जैविक पदार्थ के साथ फेरस सल्फेट (FeSO4) डालें।';

  @override
  String get soilAdviceIronOptimal =>
      'क्लोरोफिल उत्पादन के लिए आयरन पर्याप्त है।';

  @override
  String get soilAdviceGenericOptimal => 'स्वीकार्य सीमा में है।';

  @override
  String get soilAdviceGenericCheck =>
      'इस मान के लिए मिट्टी में सुधार करने पर विचार करें।';

  @override
  String get integratedScreenTitle => 'एकीकृत बहुविध परामर्श';

  @override
  String get integratedSummary => 'कृषि वैज्ञानिक सारांश';

  @override
  String get integratedAdvisory => 'किसान सलाह';

  @override
  String get historyScreenTitle => 'निदान इतिहास और अभिलेखागार';

  @override
  String get historyAllCrops => 'सभी फसलें';

  @override
  String get profileScreenTitle => 'किसान प्रोफ़ाइल और खेत विवरण';

  @override
  String get profileFarmerName => 'किसान का नाम';

  @override
  String get profileFarmLocation => 'खेत का स्थान / गांव';

  @override
  String get profileTotalArea => 'कुल रकबा (एकड़)';

  @override
  String get profileSaveSuccess => 'प्रोफ़ाइल सफलतापूर्वक सुरक्षित की गई';

  @override
  String get profileMyReports => 'मेरी रिपोर्ट';

  @override
  String get profileMyReportsSubtitle => 'निदान PDF देखें और डाउनलोड करें';

  @override
  String get profileReportsTitle => 'मेरी निदान रिपोर्ट';

  @override
  String get profileReportsEmpty =>
      'अभी डाउनलोड करने योग्य रिपोर्ट नहीं हैं। रिपोर्ट बनाने के लिए मिट्टी और छवि का एकीकृत निदान करें।';

  @override
  String get profileReportsLoginRequired =>
      'अपनी व्यक्तिगत रिपोर्ट देखने के लिए ऑनलाइन किसान खाते में साइन इन करें।';

  @override
  String get profileReportsError =>
      'रिपोर्ट लोड नहीं हो सकीं। कनेक्शन जांचें और फिर से प्रयास करें।';

  @override
  String get settingsScreenTitle => 'सिस्टम सेटिंग्स और नेटवर्क';

  @override
  String get settingsApiUrl => 'बैकएंड सर्वर यूआरएल (URL)';

  @override
  String get settingsApiHint =>
      'Android Emulator: http://10.0.2.2:8000/api; उसी Wi-Fi पर फोन: अपने लैपटॉप का LAN IP डालें; सार्वजनिक सर्वर के लिए HTTPS आवश्यक है';

  @override
  String get settingsSecurityNotice =>
      'HTTP केवल विश्वसनीय स्थानीय/निजी नेटवर्क पर उपयोग करें; सार्वजनिक सर्वर के लिए HTTPS आवश्यक है। HTTP पर क्रेडेंशियल एन्क्रिप्ट नहीं होते।';

  @override
  String get settingsInvalidUrl =>
      'मान्य सर्वर URL दर्ज करें। HTTP केवल स्थानीय/निजी होस्ट के लिए है; सार्वजनिक सर्वर के लिए HTTPS उपयोग करें।';

  @override
  String get settingsLanguage => 'ऐप की भाषा';

  @override
  String get settingsTheme => 'डार्क मोड थीम';

  @override
  String get settingsConnOnline => 'एग्रीएआई बैकएंड सर्वर से जुड़ा हुआ है';

  @override
  String get settingsConnOffline => 'बैकएंड सर्वर से संपर्क नहीं हो सका';

  @override
  String get authWelcomeTitle => 'AgriAI में आपका स्वागत है';

  @override
  String get authWelcomeSubtitle => 'जारी रखने के लिए साइन इन करें';

  @override
  String get authEmailLabel => 'ईमेल पता';

  @override
  String get authPasswordLabel => 'पासवर्ड';

  @override
  String get authRememberMe => 'मुझे याद रखें';

  @override
  String get authForgotPassword => 'पासवर्ड भूल गए?';

  @override
  String get authLogin => 'लॉग इन';

  @override
  String get authNoAccount => 'खाता नहीं है?';

  @override
  String get authCreateAccount => 'खाता बनाएं';

  @override
  String get authRegisterTitle => 'अपना खाता बनाएं';

  @override
  String get authFullName => 'पूरा नाम';

  @override
  String get authMobile => 'व्हाट्सऐप नंबर';

  @override
  String get authWhatsappOptIn =>
      'मैं WhatsApp पर पंजीकरण की पुष्टि और निदान रिपोर्ट प्राप्त करने के लिए सहमत हूँ।';

  @override
  String get profileWhatsappNotifications => 'WhatsApp सूचनाएँ';

  @override
  String get profileWhatsappNotificationsDescription =>
      'AgriAI को इस नंबर पर पंजीकरण की पुष्टि और निदान PDF भेजने की अनुमति दें।';

  @override
  String get pdfWhatsAppConsentRequired =>
      'रिपोर्ट भेजने से पहले प्रोफ़ाइल में WhatsApp सूचनाएँ चालू करें।';

  @override
  String get pdfWhatsAppSetupRequired =>
      'पहले प्रोफ़ाइल में WhatsApp नंबर जोड़ें और रिपोर्ट भेजने की अनुमति दें।';

  @override
  String pdfWhatsAppConfirm(Object crop, Object sampleId, Object number) {
    return '$crop की निदान PDF (नमूना $sampleId) WhatsApp नंबर $number पर भेजें?';
  }

  @override
  String get authConfirmPassword => 'पासवर्ड की पुष्टि करें';

  @override
  String get authState => 'राज्य';

  @override
  String get authDistrict => 'ज़िला (वैकल्पिक)';

  @override
  String get authVillageCity => 'गांव / शहर (वैकल्पिक)';

  @override
  String get authCountry => 'देश';

  @override
  String get authCountryRequired => 'कृपया अपना देश दर्ज करें।';

  @override
  String get authAlreadyAccount => 'पहले से खाता है?';

  @override
  String get authPasswordRequirements =>
      'कम से कम 8 अक्षर, जिनमें बड़े-छोटे अक्षर और एक अंक हो।';

  @override
  String get authEmailRequired => 'कृपया अपना ईमेल पता दर्ज करें।';

  @override
  String get authEmailInvalid => 'कृपया मान्य ईमेल पता दर्ज करें।';

  @override
  String get authPasswordRequired => 'पासवर्ड आवश्यक है।';

  @override
  String get authNameRequired => 'कृपया अपना नाम दर्ज करें।';

  @override
  String get authMobileInvalid => 'कृपया मान्य मोबाइल नंबर दर्ज करें।';

  @override
  String get authStateRequired => 'कृपया अपना राज्य दर्ज करें।';

  @override
  String get authPasswordsMismatch => 'पासवर्ड मेल नहीं खाते।';

  @override
  String get authPasswordWeak =>
      'कम से कम 8 अक्षर, बड़े-छोटे अक्षर और एक अंक इस्तेमाल करें।';

  @override
  String get authAccountExists => 'इस ईमेल से खाता पहले से मौजूद है।';

  @override
  String get authMobileExists => 'इस मोबाइल नंबर से खाता पहले से मौजूद है।';

  @override
  String get authInvalidCredentials => 'ईमेल या पासवर्ड गलत है।';

  @override
  String get authNetworkError =>
      'नेटवर्क कनेक्शन विफल हुआ। अपना कनेक्शन और सर्वर पता जांचें।';

  @override
  String get authSomethingWrong => 'कुछ गलत हुआ। कृपया फिर से प्रयास करें।';

  @override
  String get authRegistrationSuccess =>
      'खाता बन गया। जारी रखने के लिए साइन इन करें।';

  @override
  String get authRegistrationSuccessWhatsapp =>
      'खाता बन गया और WhatsApp पुष्टि भेज दी गई। जारी रखने के लिए साइन इन करें।';

  @override
  String get authRegistrationSuccessWhatsAppPending =>
      'खाता बन गया, लेकिन WhatsApp पुष्टि नहीं भेजी जा सकी। जारी रखने के लिए साइन इन करें.';

  @override
  String get authLoading => 'साइन इन हो रहा है...';

  @override
  String get authSecureConnectionRequired =>
      'HTTP से साइन-इन केवल स्थानीय/निजी होस्ट के लिए है। सार्वजनिक सर्वर के लिए HTTPS उपयोग करें।';

  @override
  String get authRegistering => 'आपका खाता बनाया जा रहा है...';

  @override
  String get authShowPassword => 'पासवर्ड दिखाएं';

  @override
  String get authHidePassword => 'पासवर्ड छिपाएं';

  @override
  String get authForgotTitle => 'पासवर्ड रीसेट करें';

  @override
  String get authForgotDescription =>
      'अपने AgriAI खाते से जुड़ा ईमेल दर्ज करें। खाता होने पर रीसेट कोड भेजा जाएगा।';

  @override
  String get authResetCodeDescription =>
      'अपने ईमेल पर भेजा गया 8-अंकों का कोड दर्ज करें और नया पासवर्ड चुनें।';

  @override
  String get authResetCodeLabel => '8-अंकों का रीसेट कोड';

  @override
  String get authResetSubmit => 'पासवर्ड रीसेट का अनुरोध करें';

  @override
  String get authResetConfirm => 'पासवर्ड रीसेट करें';

  @override
  String get authResetResend => 'कोड फिर से भेजें';

  @override
  String get authResetCodeSent =>
      'इस पते पर खाता होने पर रीसेट कोड भेजा जाएगा।';

  @override
  String get authResetInvalidCode =>
      'रीसेट कोड अमान्य है या समाप्त हो गया है। नया कोड मांगें।';

  @override
  String get authResetSuccess =>
      'पासवर्ड बदल गया। अब नए पासवर्ड से साइन इन करें।';

  @override
  String get authResetNotConfigured =>
      'इस सर्वर पर पासवर्ड रीसेट सेट नहीं है। कोई ईमेल नहीं भेजा गया।';

  @override
  String get authEmailUnavailable =>
      'ईमेल नहीं भेजा जा सका। कृपया बाद में फिर प्रयास करें।';

  @override
  String get authLogout => 'लॉग आउट';

  @override
  String get authLogoutConfirmMessage =>
      'क्या आप AgriAI से लॉग आउट करना चाहते हैं?';

  @override
  String get authLanguageSelectionLabel => 'भाषा चुनें';

  @override
  String get profileState => 'राज्य';

  @override
  String get profileDistrict => 'ज़िला';

  @override
  String get profileFarmName => 'खेत का नाम';

  @override
  String get profileCrops => 'उगाई जाने वाली फसलें';

  @override
  String get profileOtherCrops => 'अन्य फसलें (अल्पविराम से अलग करें)';

  @override
  String get profileIrrigation => 'सिंचाई का तरीका';

  @override
  String get profileExperience => 'खेती का अनुभव (वर्ष)';

  @override
  String get profileRequired => 'यह जानकारी आवश्यक है।';

  @override
  String get profileAreaInvalid => 'खेत का मान्य क्षेत्रफल दर्ज करें।';

  @override
  String get profileSaveError =>
      'आपकी प्रोफ़ाइल सहेजी नहीं जा सकी। कृपया फिर से प्रयास करें।';

  @override
  String get commonRequired => 'आवश्यक';

  @override
  String get commonEnterNumber => 'संख्या दर्ज करें';

  @override
  String get commonUnknown => 'अज्ञात';

  @override
  String get commonYes => 'हाँ';

  @override
  String get commonNo => 'नहीं';

  @override
  String dashboardWelcomeFarmer(Object farmerName) {
    return 'स्वागत है, $farmerName!';
  }

  @override
  String get dashboardDiagnosticTools => 'निदान के AI उपकरण';

  @override
  String get dashboardWeatherSetup => 'स्थानीय मौसम सेट करें';

  @override
  String get dashboardWeatherSetupSubtitle =>
      'आज का मौसम और उपयोगी चेतावनियाँ देखें।';

  @override
  String get dashboardWeatherToday => 'आज का मौसम';

  @override
  String get resultViewCareSteps => 'देखभाल के तरीके देखें';

  @override
  String get resultViewFertilizerPlan => 'खाद की योजना देखें';

  @override
  String get resultAskAgriai => 'AgriAI से पूछें';

  @override
  String get resultOpenPdf => 'PDF खोलें / डाउनलोड करें';

  @override
  String get resultSavedToHistory => 'आपके इतिहास में सहेजा गया';

  @override
  String get leafStagePreparingImage => 'तस्वीर तैयार हो रही है';

  @override
  String get leafStageCheckingLeaf => 'पत्ते की जाँच हो रही है';

  @override
  String get leafStagePreparingResult => 'नतीजा तैयार हो रहा है';

  @override
  String get dashboardLeafTool => 'पत्ती रोग विज़न पहचान';

  @override
  String get dashboardLeafToolDesc =>
      'Grad-CAM हीटमैप के साथ 40 रोगजनकीय वर्गों में डीप CNN विज़न वर्गीकरण।';

  @override
  String get dashboardSoilTool => 'मृदा स्वास्थ्य एवं SHAP एनालिटिक्स';

  @override
  String get dashboardSoilToolDesc =>
      'XGBoost डिसीजन ट्री का उपयोग करके भौतिक-रासायनिक और स्पेक्ट्रल सेंसर मापदंडों का मूल्यांकन।';

  @override
  String get dashboardAdvisoryTool => 'पूर्ण मल्टीमॉडल निर्णय सलाह';

  @override
  String get dashboardAdvisoryToolDesc =>
      'एकीकृत कृषि सिफारिशें उत्पन्न करने के लिए पत्ती रोग के पूर्वानुमान और मिट्टी की बुद्धिमत्ता का संयोजन।';

  @override
  String get dashboardSupportedModels => 'समर्थित फसल मॉडल';

  @override
  String get dashboardRecentFieldDiagnoses => 'हाल के खेत निदान';

  @override
  String get dashboardArchives => 'अभिलेख';

  @override
  String get dashboardEmptyHistory =>
      'अभी कोई निदान रिकॉर्ड नहीं है। पत्ती रोग या एकीकृत सलाह आज़माएँ!';

  @override
  String get diseaseTargetCrop => 'लक्षित उगाई गई फसल:';

  @override
  String get diseaseStepCrop => 'फसल चुनें';

  @override
  String get diseaseStepPhoto => 'पत्ती की फोटो जोड़ें';

  @override
  String get diseaseStepAnalyze => 'नतीजा देखें';

  @override
  String diseaseInferenceError(Object details) {
    return 'पहचान में त्रुटि: $details';
  }

  @override
  String get diseaseRunningInference =>
      'पत्ती में बीमारी के लक्षण जाँच रहे हैं…';

  @override
  String get diseaseTopThree => 'शीर्ष 3 संभावित परिणाम';

  @override
  String get diseaseProtectionRemedy => 'निर्धारित सुरक्षा उपाय देखें';

  @override
  String diseaseCropConfidence(Object crop, Object confidence) {
    return 'फसल: $crop  •  विश्वास: $confidence%';
  }

  @override
  String soilAnalysisError(Object details) {
    return 'मिट्टी विश्लेषण में त्रुटि: $details';
  }

  @override
  String get soilResetDefaults => 'डिफ़ॉल्ट रीसेट करें';

  @override
  String get soilHealthyPreset => 'स्वस्थ नमूना';

  @override
  String get soilSalinityPreset => 'लवणता मामला';

  @override
  String get soilStartWithSample =>
      'नमूने से शुरू करें या अपनी मिट्टी की रीडिंग दर्ज करें।';

  @override
  String get soilChemistrySection => 'पोषक तत्व और मिट्टी का रसायन';

  @override
  String get soilChemistryDescription =>
      'मिट्टी जाँच से pH, चालकता और मुख्य पोषक तत्व दर्ज करें।';

  @override
  String get soilMicronutrientsDescription =>
      'मापी गई सांद्रता ppm में दर्ज करें।';

  @override
  String get soilAnalyzing => 'मिट्टी के स्वास्थ्य का मूल्यांकन हो रहा है…';

  @override
  String get soilAnalyze => 'मिट्टी के स्वास्थ्य का विश्लेषण करें';

  @override
  String get soilAssessment => 'मिट्टी के स्वास्थ्य का आकलन';

  @override
  String get soilAssessmentDescription =>
      'मिट्टी जाँच के 10 माप दर्ज करें। हर फ़ील्ड के पास दिए गए इकाइयों का उपयोग करें।';

  @override
  String soilStatusLabel(Object status) {
    return 'मिट्टी की स्थिति: $status';
  }

  @override
  String soilCropHealthyProbability(Object crop, Object probability) {
    return 'फसल: $crop  •  स्वस्थ होने की संभावना: $probability%';
  }

  @override
  String get soilShapExplanation =>
      'XGBoost मिट्टी स्वास्थ्य वर्गीकरण पर प्रत्येक सेंसर रीडिंग का प्रभाव:';

  @override
  String get soilNoShapFeatures => 'कोई SHAP विशेषता उत्पन्न नहीं हुई।';

  @override
  String get soilAmendments => 'निर्धारित मिट्टी सुधार देखें';

  @override
  String integratedError(Object details) {
    return 'मल्टीमॉडल विश्लेषण में त्रुटि: $details';
  }

  @override
  String get integratedStepCrop => 'अपनी फसल चुनें';

  @override
  String get integratedSameField => 'एक ही खेत का नमूना';

  @override
  String get integratedSameFieldHint =>
      'जब पत्ती और मिट्टी की रीडिंग एक ही खेत से हों, तब चुनें।';

  @override
  String get integratedStepLeaf => 'पत्ती का फोटो जोड़ें';

  @override
  String get integratedStepSoil => 'मिट्टी सेंसर रीडिंग';

  @override
  String get integratedReadingsHint =>
      'इस सलाह में मिट्टी और स्पेक्ट्रल की 19 प्रतिनिधि रीडिंग शामिल हैं।';

  @override
  String get integratedMoreReadings => 'मिट्टी की 3 और रीडिंग';

  @override
  String get integratedCombining => 'फसल और मिट्टी के आँकड़े मिलाए जा रहे हैं…';

  @override
  String get integratedGenerate => 'एकीकृत सलाह बनाएँ';

  @override
  String get integratedIntroTitle => 'एकीकृत कृषि सलाह';

  @override
  String get integratedIntroDescription =>
      'खेत-विशिष्ट आकलन के लिए पत्ती रोग पहचान और मिट्टी विश्लेषण को मिलाएँ।';

  @override
  String integratedSampleLabel(Object sampleId) {
    return 'नमूना: $sampleId';
  }

  @override
  String integratedCropPaired(Object crop, Object paired) {
    return 'फसल: $crop  •  युग्मित: $paired';
  }

  @override
  String integratedRiskLabel(Object risk) {
    return '$risk जोखिम';
  }

  @override
  String get integratedGuardrailAlerts => 'कृषि सुरक्षा चेतावनियाँ';

  @override
  String get integratedFertilizerList => 'निर्धारित उर्वरक और मिट्टी सुधार';

  @override
  String integratedRateAdvisory(Object dosage, Object advisory) {
    return 'मात्रा: $dosage\nसलाह: $advisory';
  }

  @override
  String imagePickerError(Object details) {
    return 'फोटो चयनकर्ता नहीं खुला। $details';
  }

  @override
  String get imageRemove => 'फोटो हटाएँ';

  @override
  String get imageChooseAnother => 'दूसरा चुनें';

  @override
  String get imageTakePhoto => 'फोटो लें';

  @override
  String get imageChooseGallery => 'गैलरी से चुनें';

  @override
  String get imageOpening => 'फ़ोटो खुल रहे हैं…';

  @override
  String get imageSelected => 'चुनी गई पत्ती की छवि';

  @override
  String get gradcamUnavailable =>
      'इस परिणाम के लिए Grad-CAM हीटमैप उपलब्ध नहीं है।';

  @override
  String get gradcamRenderFailed => 'हीटमैप छवि दिखाई नहीं जा सकी।';

  @override
  String get gradcamLoadFailed => 'हीटमैप छवि लोड नहीं हो सकी।';

  @override
  String get gradcamCompare => 'तुलना करें';

  @override
  String get gradcamOriginal => 'मूल फोटो';

  @override
  String get gradcamOnly => 'हीटमैप';

  @override
  String get gradcamIntensity => 'हीटमैप तीव्रता:';

  @override
  String get gradcamHighInfluence => 'उच्च रोग प्रभाव (घाव)';

  @override
  String get gradcamHealthyBackground => 'स्वस्थ / पत्ती की पृष्ठभूमि';

  @override
  String get historyRefreshRecords => 'रिकॉर्ड रीफ़्रेश करें';

  @override
  String get historyFilterCropLabel => 'फसल फ़िल्टर:';

  @override
  String get historyEmptyTitle => 'कोई निदान रिकॉर्ड नहीं मिला।';

  @override
  String get historyEmptyDescription =>
      'परिणाम संग्रहित करने के लिए पत्ती या मिट्टी का निदान करें।';

  @override
  String get historyDeleteTitle => 'रिकॉर्ड हटाएँ';

  @override
  String historyDeleteMessage(Object sampleId) {
    return 'निदान रिकॉर्ड $sampleId हटाएँ?';
  }

  @override
  String historyDateLabel(Object date) {
    return 'तारीख: $date';
  }

  @override
  String historyRiskLabel(Object risk) {
    return 'जोखिम: $risk';
  }

  @override
  String historyConfidenceLabel(Object confidence) {
    return 'विश्वास: $confidence%';
  }

  @override
  String historySampleLabel(Object sampleId) {
    return 'नमूना ID: $sampleId';
  }

  @override
  String historyLeafDiagnosis(Object diagnosis) {
    return 'पत्ती निदान: $diagnosis';
  }

  @override
  String historySoilHealth(Object status) {
    return 'मिट्टी का स्वास्थ्य: $status';
  }

  @override
  String get historyAgronomicSynthesis => 'कृषि संश्लेषण';

  @override
  String get historyViewPdf => 'PDF रिपोर्ट देखें';

  @override
  String get historyViewOfficialPdf => 'आधिकारिक निदान PDF देखें';

  @override
  String get pdfShareReport => 'रिपोर्ट साझा करें';

  @override
  String pdfCropRisk(Object crop, Object risk) {
    return 'लक्षित फसल: $crop  •  जोखिम: $risk';
  }

  @override
  String get pdfSummaryTitle => 'कृषि निदान सारांश';

  @override
  String get pdfFallbackSummary =>
      'EfficientNetB0 CNN और XGBoost मिट्टी मॉडल से तैयार मल्टीमॉडल रिपोर्ट।';

  @override
  String get pdfEndpoint => 'आधिकारिक रिपोर्ट पता:';

  @override
  String get pdfBackendAvailable => 'रिपोर्ट बैकएंड डेटाबेस में उपलब्ध है';

  @override
  String pdfOpening(Object url) {
    return 'PDF दस्तावेज़ खुल रहा है: $url';
  }

  @override
  String get pdfDownloadOpen => 'आधिकारिक PDF डाउनलोड / खोलें';

  @override
  String get pdfEmailReport => 'WhatsApp पर रिपोर्ट भेजें';

  @override
  String get pdfEmailSent => 'रिपोर्ट आपके WhatsApp नंबर पर भेज दी गई।';

  @override
  String get pdfEmailNotConfigured => 'इस सर्वर पर WhatsApp सेवा सेट नहीं है।';

  @override
  String get pdfEmailFailed =>
      'रिपोर्ट WhatsApp पर नहीं भेजी जा सकी। कृपया बाद में फिर प्रयास करें।';

  @override
  String get prescriptionTitle => 'नुस्खे का विवरण';

  @override
  String get prescriptionDefaultTitle => 'उपचार उपाय';

  @override
  String get prescriptionDefaultDosage => 'मानक मात्रा';

  @override
  String get prescriptionDefaultAction => 'निर्धारित कार्रवाई';

  @override
  String get prescriptionDefaultAdvisory =>
      'लेबल पर दिए निर्देशों का पालन करें।';

  @override
  String prescriptionCropCategory(Object crop, Object category) {
    return 'फसल: $crop  •  श्रेणी: $category';
  }

  @override
  String get prescriptionDosageTitle => 'निर्धारित मात्रा और प्रयोग दर';

  @override
  String get prescriptionAdvisoryTitle => 'कृषि क्षेत्र सलाह';

  @override
  String get prescriptionRationaleTitle => 'कारण';

  @override
  String get prescriptionPrecaution =>
      'कृषि विशेषज्ञ की सावधानी: प्रयोग के समय सुरक्षा मास्क पहनें। पत्तियों को झुलसने से बचाने के लिए सुबह (6:00–9:00) या देर दोपहर में छिड़काव करें।';

  @override
  String get prescriptionGypsumCompost => 'कृषि जिप्सम / जैविक बायो-कम्पोस्ट';

  @override
  String get prescriptionGypsumAcidifyingCompost =>
      'कृषि जिप्सम / अम्लीय जैविक कम्पोस्ट';

  @override
  String prescriptionBroadcastIncorporation(Object amount) {
    return '$amount किग्रा/हेक्टेयर छिड़ककर मिट्टी में मिलाएँ';
  }

  @override
  String prescriptionBroadcastFlush(Object amount) {
    return '$amount किग्रा/हेक्टेयर छिड़ककर अधिक सिंचाई से लवण बहाएँ';
  }

  @override
  String get prescriptionCounterbalanceIons =>
      'बुवाई से पहले मिट्टी के आयनिक असंतुलन को ठीक करें।';

  @override
  String get prescriptionLeachSalts =>
      'खनिज उर्वरक डालने से पहले घुलनशील लवणों को पानी से बहाएँ।';

  @override
  String get prescriptionSuboptimalSoil =>
      'सेंसर के मान मिट्टी की स्थिति उपयुक्त न होने का संकेत देते हैं।';

  @override
  String get prescriptionSalinityBarrier =>
      'लवणता का दबाव जड़ों द्वारा अवशोषण रोकता है।';

  @override
  String get prescriptionNoFertilizer => 'उर्वरक नहीं';

  @override
  String get prescriptionStopFertilizerIrrigate =>
      'उर्वरक डालना रोकें और सिंचाई करें';

  @override
  String get cropLibraryTitle => 'फसल रोग पुस्तकालय';

  @override
  String get cropOptimalPh => 'उपयुक्त pH';

  @override
  String get cropOptimalEc => 'उपयुक्त EC';

  @override
  String get cropRecognizedConditions => 'पहचाने गए रोग और स्थितियाँ:';

  @override
  String get cropDescriptionGuava =>
      'एक मूल्यवान फल फसल, जिसमें रतुआ, फफूंद संक्रमण, एन्थ्रेक्नोज़, शैवाल पत्ती धब्बा और पोषक तत्वों की कमी हो सकती है।';

  @override
  String get cropDescriptionPapaya =>
      'तेज़ी से बढ़ने वाली उष्णकटिबंधीय फल फसल, जिसमें सर्कोस्पोरा और एन्थ्रेक्नोज़, जीवाणु पत्ती धब्बा, काला धब्बा, पत्ती मुड़ना, मोज़ेक और पोषक तत्वों की कमी हो सकती है।';

  @override
  String get cropDescriptionBrinjal =>
      'व्यापक रूप से उगाई जाने वाली सब्ज़ी फसल, जिसमें पत्ती धब्बा, पत्ती मुड़ना, छोटी पत्ती, मोज़ेक, मुरझाना, कीट नुकसान और पोषक तत्वों की कमी हो सकती है।';

  @override
  String get cropDescriptionCastor =>
      'एक प्रमुख तिलहन फसल, जिसमें मुरझाना, अल्टरनेरिया और जीवाणु पत्ती झुलसा, सर्कोस्पोरा पत्ती धब्बा, कीट और पोटैशियम की कमी हो सकती है।';

  @override
  String get cropDescriptionCumin =>
      'एक मूल्यवान मसाला फसल, जिसमें मुरझाना, चूर्णिल आसिता, अल्टरनेरिया झुलसा और कीट नुकसान हो सकता है।';

  @override
  String get languageChooseTitle => 'भाषा चुनें';

  @override
  String get languagePreferred => 'पसंदीदा भाषा चुनें';

  @override
  String get languageDescription =>
      'AgriAI अंग्रेज़ी, हिंदी और गुजराती में फसल निदान रिपोर्ट और सलाह देता है।';

  @override
  String get languageEnglishSubtitle => 'डिफ़ॉल्ट अंतरराष्ट्रीय प्रारूप';

  @override
  String get languageHindiSubtitle => 'हिंदी में संपूर्ण कृषि मार्गदर्शन';

  @override
  String get languageGujaratiSubtitle => 'किसान-अनुकूल गुजराती मार्गदर्शन';

  @override
  String get languageConfirm => 'पुष्टि करें और जारी रखें';

  @override
  String get settingsTestSuccess =>
      'AgriAI बैकएंड सर्वर से सफलतापूर्वक जुड़ गया!';

  @override
  String settingsTestFailed(Object url) {
    return 'कनेक्शन विफल। जाँचें कि सर्वर चल रहा है: $url';
  }

  @override
  String get settingsTestInsecure =>
      'HTTP से साइन-इन केवल स्थानीय/निजी होस्ट के लिए है। सार्वजनिक सर्वर के लिए HTTPS उपयोग करें।';

  @override
  String get settingsBackendConfig => 'बैकएंड सर्वर कॉन्फ़िगरेशन';

  @override
  String get settingsQuickPresets => 'त्वरित विकल्प:';

  @override
  String get settingsTestingLink => 'कनेक्शन जाँचा जा रहा है…';

  @override
  String get settingsSaveTest => 'सहेजें और कनेक्शन जाँचें';

  @override
  String get settingsDarkModeHint =>
      'खेत में सीधी धूप के लिए स्पष्टता बेहतर करें';

  @override
  String get settingsVersion => 'AgriAI ऐप संस्करण';

  @override
  String get settingsVersionDescription =>
      'v1.0.0 (EfficientNetB0 + XGBoost मल्टीमॉडल)';

  @override
  String get helpTitle => 'कृषि और AI दिशानिर्देश';

  @override
  String get helpMultimodalEngine => 'मल्टीमॉडल AI निर्णय इंजन';

  @override
  String get helpEngineDescription =>
      'AgriAI पत्ती छवि पहचान को मिट्टी की उर्वरता विश्लेषण से जोड़ता है। सिफारिशों से पहले नियम कृषि-वैज्ञानिक उपयुक्तता जाँचते हैं।';

  @override
  String get helpLeafPhoto => 'पत्ती की तस्वीर लेने की विधि';

  @override
  String get helpLeafTip1 =>
      'चमक और गहरी छाया से बचने के लिए उजली, अप्रत्यक्ष धूप में तस्वीर लें।';

  @override
  String get helpLeafTip2 => 'मुख्य रोगग्रस्त भाग को छवि के बीच में रखें।';

  @override
  String get helpLeafTip3 =>
      'कौन-से पत्ती भाग ने परिणाम को प्रभावित किया, यह Grad-CAM हीटमैप से देखें।';

  @override
  String get helpSoilSampling => 'मिट्टी नमूना और सेंसर नियम';

  @override
  String get helpSoilTip1 =>
      'जड़ क्षेत्र में 15–20 सेमी गहराई पर ज़िगज़ैग तरीके से 5–10 नमूने लें।';

  @override
  String get helpSoilTip2 =>
      'प्रयोगशाला या प्रोब परीक्षण से पहले नमूनों को हवा में सुखाकर छानें।';

  @override
  String get helpSoilTip3 =>
      'पोषक तत्वों की कमी पहचानने के लिए SHAP योगदान देखें।';

  @override
  String get helpSalinityHazard => 'लवणता और क्षारीयता चेतावनी';

  @override
  String get helpSalinityDescription =>
      'अधिक विद्युत चालकता या pH से पानी और पोषक तत्वों का अवशोषण घट सकता है। सुधारक डालने से पहले स्थानीय कृषि सलाह लें।';

  @override
  String get helpSupportedCrops => 'समर्थित फसलें और रोग';

  @override
  String get diseaseResultTitleScreen => 'पत्ती दृष्टि निदान';

  @override
  String get diseaseVisionTitle => 'पत्ती रोग दृष्टि';

  @override
  String get diseaseSelectPhotoFirst => 'पहले पत्ती का फोटो चुनें या लें।';

  @override
  String get integratedResultTitle => 'एकीकृत मल्टीमॉडल सलाह';

  @override
  String resultRecordTitle(Object sampleId) {
    return 'रिकॉर्ड: $sampleId';
  }

  @override
  String resultRiskLabel(Object risk) {
    return '$risk जोखिम';
  }

  @override
  String resultFeatureValue(Object feature, Object value) {
    return '$feature (मान: $value)';
  }

  @override
  String get imageAddPrompt => 'फसल की पत्ती का फोटो जोड़ें';

  @override
  String get imagePhotoInstructions =>
      'एक प्रभावित पत्ती की साफ़, अच्छी रोशनी वाली फोटो लें। धुंधलापन और छाया से बचें।';

  @override
  String get imageCropTitleOptional => 'फोटो काटें (वैकल्पिक)';

  @override
  String get imageCropOptionalHint =>
      'सुझाया गया क्रॉप तैयार है। फ्रेम को पत्ती के आसपास रखें या पूरी फोटो इस्तेमाल करें।';

  @override
  String get imageUseFullImage => 'पूरी फोटो इस्तेमाल करें';

  @override
  String get imageSkipCrop => 'क्रॉप छोड़ें';

  @override
  String get imageCropAndSave => 'क्रॉप करें और सहेजें';

  @override
  String prescriptionTargetDosage(Object target, Object dosage) {
    return 'लक्ष्य: $target\nमात्रा: $dosage';
  }

  @override
  String get displaySoilAmendment => 'मिट्टी सुधार';

  @override
  String get displayNoChemical => 'रासायनिक उर्वरक नहीं';

  @override
  String get displaySupplement => 'पोषक तत्व पूरक';

  @override
  String get displayImmediateApplication => 'तत्काल प्रयोग';

  @override
  String get displayStandardUrgency => 'सामान्य';

  @override
  String get integratedPlantProtectionTitle =>
      'पौध संरक्षण और जैव-नियंत्रण नुस्खे';

  @override
  String integratedWarningCropMismatch(Object crop, Object disease) {
    return 'फसल मेल नहीं खाती: चुनी गई $crop, जबकि छवि में $disease है। सिफारिशें गलत हो सकती हैं।';
  }

  @override
  String integratedWarningLowConfidence(Object confidence) {
    return 'पत्ती पहचान पर विश्वास कम है ($confidence%)। प्राकृतिक रोशनी में स्पष्ट फोटो लें।';
  }

  @override
  String get integratedWarningUnpaired =>
      'पत्ती की छवि और मिट्टी की जाँच अलग खेतों से हो सकती है; संयुक्त सिफारिश सत्यापित नहीं है।';

  @override
  String integratedWarningSalinity(Object ec, Object ph) {
    return 'लवणता या क्षारीयता अधिक है (EC $ec µS/cm, pH $ph)। रासायनिक उर्वरक रोकें और स्थानीय कृषि सलाह लें।';
  }

  @override
  String integratedWarningSoilModelLimit(Object features) {
    return 'मिट्टी के माप मॉडल की सीमा से बाहर हैं: $features। परिणाम अनिश्चित है; मिट्टी की प्रयोगशाला से पुष्टि करें।';
  }

  @override
  String integratedSummaryOptimal(Object crop) {
    return '$crop की पत्तियाँ स्वस्थ और मिट्टी संतुलित है। नियमित फसल देखभाल और सिंचाई जारी रखें।';
  }

  @override
  String integratedSummaryBiotic(Object disease) {
    return 'पत्ती रोगकारक मिला ($disease)। मिट्टी के पोषक तत्व स्थिर हैं। लक्षित पौध संरक्षण करें; अतिरिक्त उर्वरक न डालें।';
  }

  @override
  String integratedSummarySoilDeficit(Object crop) {
    return '$crop में पोषक तत्वों की कमी है। निर्धारित मिट्टी सुधार लागू करें।';
  }

  @override
  String integratedSummaryCompleted(Object crop) {
    return '$crop का मल्टीमॉडल आकलन पूरा हुआ। पौध संरक्षण और मिट्टी स्वास्थ्य मार्गदर्शन देखें।';
  }

  @override
  String get displayPositiveImpact => 'स्वस्थ वर्गीकरण का समर्थन करता है';

  @override
  String get displayNegativeImpact => 'स्वस्थ वर्गीकरण को घटाता है';

  @override
  String get commonFarmer => 'किसान';

  @override
  String get displayRiskLow => 'कम';

  @override
  String get displayRiskModerate => 'मध्यम';

  @override
  String get displayRiskHigh => 'उच्च';

  @override
  String get displayRiskSevere => 'गंभीर';

  @override
  String get displayDiseaseHealthy => 'स्वस्थ';

  @override
  String get displayDiseaseEarlyLeafSpot => 'प्रारंभिक पत्ती धब्बा';

  @override
  String get displayDiseaseWilt => 'मुरझाने का रोग';

  @override
  String get displayDiseaseLeafCurl => 'पत्ती मुड़ने का रोग';

  @override
  String get displayDiseaseLittleLeaf => 'छोटी पत्ती रोग';

  @override
  String get displayDiseaseMagnesiumDeficiency => 'मैग्नीशियम की कमी';

  @override
  String get displayDiseaseMosaic => 'मोज़ेक रोग';

  @override
  String get displayDiseaseNitrogenDeficiency => 'नाइट्रोजन की कमी';

  @override
  String get displayDiseasePestDamage => 'कीट से नुकसान';

  @override
  String get displayDiseasePotassiumDeficiency => 'पोटैशियम की कमी';

  @override
  String get displayDiseaseAlternariaBlight => 'अल्टरनेरिया पत्ती झुलसा';

  @override
  String get displayDiseaseBacterialBlight => 'जीवाणु पत्ती झुलसा';

  @override
  String get displayDiseaseCercosporaSpot => 'सर्कोस्पोरा पत्ती धब्बा';

  @override
  String get displayDiseaseInsectInfection => 'कीट संक्रमण';

  @override
  String get displayDiseasePowderyMildew => 'चूर्णिल आसिता';

  @override
  String get displayDiseaseAlgalSpot => 'शैवाल पत्ती धब्बा';

  @override
  String get displayDiseaseAnthracnose => 'एन्थ्रेक्नोज़';

  @override
  String get displayDiseaseFungalInfection => 'फफूंद संक्रमण';

  @override
  String get displayDiseasePhosphorusDeficiency => 'फॉस्फोरस की कमी';

  @override
  String get displayDiseaseBacterialSpot => 'जीवाणु पत्ती धब्बा';

  @override
  String get displayDiseaseBlackSpot => 'काला धब्बा रोग';

  @override
  String get displayDiseaseRust => 'रतुआ रोग';

  @override
  String get displayDiseaseAnthracnoseCercospora =>
      'एन्थ्रेक्नोज़ / सर्कोस्पोरा';

  @override
  String get displayCopperOxychloride => 'कॉपर ऑक्सीक्लोराइड';

  @override
  String get displayProtectionBroadSpectrumCopper =>
      'प्रमाणित व्यापक-प्रभावी जैव-फफूंदनाशक / कॉपर ऑक्सीक्लोराइड';

  @override
  String get displayProtectionBiofungicideCopper =>
      'प्रमाणित जैव-फफूंदनाशक / कॉपर ऑक्सीक्लोराइड';

  @override
  String displayProtectionDosagePerLiter(Object amount) {
    return '$amount gm/L पानी';
  }

  @override
  String displayProtectionDosageFoliar(Object amount) {
    return '$amount gm/L पानी में पत्तियों पर छिड़काव';
  }

  @override
  String get displayProtectionIsolateAndSpray =>
      'संक्रमित पत्तियों को अलग करें और सुबह जल्दी या देर शाम छिड़काव करें।';

  @override
  String reportSummaryTitle(Object sampleId) {
    return 'रिपोर्ट सारांश: $sampleId';
  }

  @override
  String get reportShareSuccess =>
      'रिपोर्ट सारांश और लिंक क्लिपबोर्ड पर कॉपी हो गया।';

  @override
  String reportSavedSuccess(Object path) {
    return 'PDF सहेजा गया: $path';
  }

  @override
  String reportDownloadFailed(Object error) {
    return 'PDF डाउनलोड विफल: $error';
  }

  @override
  String reportSavedTo(Object path) {
    return 'यहाँ सहेजा गया: $path';
  }

  @override
  String get profilePersonalDetails => 'व्यक्तिगत विवरण';

  @override
  String get profileFarmDetails => 'खेत का विवरण';

  @override
  String get soilDeficientPreset => 'पोषक तत्वों की कमी';

  @override
  String get soilQuickFillLabel => 'त्वरित भरें (यदि सटीक दशमलव न हों):';

  @override
  String get soilLevelLow => 'कम';

  @override
  String get soilLevelMedium => 'मध्यम (आदर्श)';

  @override
  String get soilLevelHigh => 'अधिक';

  @override
  String get soilAdvancedReadings => 'सूक्ष्म पोषक तत्व';

  @override
  String soilReadingsProgress(int count) {
    return '10 में से $count माप दर्ज';
  }

  @override
  String get soilPhRangeError => 'pH का मान 0 से 14 के बीच दर्ज करें।';

  @override
  String get soilNonNegativeError => 'शून्य या धनात्मक मान दर्ज करें।';

  @override
  String get soilClearInputs => 'मिट्टी के सभी माप साफ़ करें';

  @override
  String integratedProgressStep(Object current, Object total) {
    return 'चरण $current / $total';
  }

  @override
  String get integratedSalinePreset => 'लवणीय / उच्च EC';

  @override
  String integratedIdealRange(Object range) {
    return 'आदर्श: $range';
  }

  @override
  String get historyRenameTooltip => 'परीक्षण का नाम बदलें';

  @override
  String get historyRenameTitle => 'परीक्षण रिकॉर्ड का नाम बदलें';

  @override
  String get historyRenameHint =>
      'उदा. उत्तरी प्लॉट अमरूद पत्ती / प्लॉट 2 मिट्टी';

  @override
  String get resultListenReport => 'रिपोर्ट सुनें';

  @override
  String get resultStopAudio => 'ऑडियो रोकें';

  @override
  String get resultListenDiagnosis => 'निदान सुनें';

  @override
  String get soilWhatReportMeans => 'आपकी मिट्टी रिपोर्ट का अर्थ';

  @override
  String get soilTechnicalDetails => 'तकनीकी / वैज्ञानिक विवरण (SHAP)';

  @override
  String get imageCrop => 'क्रॉप करें';

  @override
  String get farmPlannerTitle => 'फार्म प्लानर';

  @override
  String get farmPlannerSubtitle =>
      'आपके खेत के लिए स्थानीय मौसम, फसल कैलेंडर और कीट मार्गदर्शन।';

  @override
  String get farmPlannerOpen => 'प्लानर खोलें';

  @override
  String get farmPlannerLoading => 'आपका फार्म प्लान तैयार हो रहा है…';

  @override
  String get farmPlannerLoadError =>
      'खेत का प्लान लोड नहीं हो सका। इंटरनेट जाँचकर फिर कोशिश करें।';

  @override
  String get farmPlannerRetry => 'फिर कोशिश करें';

  @override
  String get farmPlannerWeatherTitle => 'स्थानीय मौसम चेतावनी';

  @override
  String get farmPlannerWeatherUnavailableTitle =>
      'मौसम पूर्वानुमान उपलब्ध नहीं है';

  @override
  String get farmPlannerWeatherUnavailableBody =>
      'थोड़ी देर बाद फिर कोशिश करें। फसल कैलेंडर और कीट मार्गदर्शन उपलब्ध हैं।';

  @override
  String get farmPlannerWeatherNoLocation =>
      'स्थानीय मौसम पाने के लिए प्रोफ़ाइल में गाँव या शहर और जिला जोड़ें।';

  @override
  String get farmPlannerWeatherNotFound =>
      'सहेजा गया स्थान नहीं मिला। प्रोफ़ाइल में गाँव, जिला और राज्य जाँचें।';

  @override
  String get farmPlannerWeatherPrivacyNotice =>
      'इस पूर्वानुमान के लिए अनुमानित स्थान (लगभग 1 किमी) AgriAI और Open-Meteo को भेजा जाता है।';

  @override
  String get farmPlannerWeatherSource =>
      'मौसम डेटा: Open-Meteo.com · CC BY 4.0';

  @override
  String get farmPlannerWeatherUpdated => 'अपडेट';

  @override
  String get farmPlannerSavedDataNotice =>
      'सहेजी गई खेती की जानकारी दिखाई जा रही है। नई जानकारी के लिए रिफ़्रेश करें।';

  @override
  String get farmPlannerWeatherNow => 'अभी की स्थिति';

  @override
  String get farmPlannerWeatherOutlook => 'अगले 3 दिन';

  @override
  String get farmPlannerWeatherHigh => 'अधिकतम';

  @override
  String get farmPlannerWeatherLow => 'न्यूनतम';

  @override
  String get farmPlannerWeatherRain => 'बारिश';

  @override
  String get farmPlannerWeatherWind => 'हवा';

  @override
  String get farmPlannerWeatherHumidity => 'नमी';

  @override
  String get farmPlannerWeatherFeelsLike => 'महसूस होने वाला तापमान';

  @override
  String get farmPlannerCopySource => 'स्रोत लिंक कॉपी करें';

  @override
  String get farmPlannerSourceCopied => 'स्रोत लिंक कॉपी किया गया';

  @override
  String get farmPlannerLocation => 'सहेजा गया खेत का स्थान';

  @override
  String get farmPlannerCalendarTitle => 'फसल कैलेंडर';

  @override
  String get farmPlannerSeasonNote =>
      'मौसम का समय ज़िले, किस्म और वर्षा के अनुसार बदल सकता है। महत्वपूर्ण तारीखें स्थानीय रूप से जाँचें।';

  @override
  String get farmPlannerCurrentMonth => 'इस महीने';

  @override
  String get farmPlannerPestTitle => 'कीट और रोग निगरानी';

  @override
  String get farmPlannerWeeklyCheck => 'साप्ताहिक खेत जाँच';

  @override
  String get farmPlannerSigns => 'देखने योग्य संकेत';

  @override
  String get farmPlannerWhatToDo => 'अगले उपयोगी कदम';

  @override
  String get farmPlannerSources => 'मार्गदर्शन स्रोत';

  @override
  String get farmPlannerSelectCrop => 'सहेजी गई फसल चुनें';

  @override
  String get farmPlannerLatestDiagnosis => 'इस फसल का हाल का निदान';

  @override
  String get farmPlannerNoCrop =>
      'इस प्लानर को आपके लिए उपयोगी बनाने हेतु प्रोफ़ाइल में समर्थित फसल जोड़ें।';

  @override
  String get locationAccessTitle => 'अपने खेत का स्थान इस्तेमाल करें';

  @override
  String get locationAccessMessage =>
      'स्थानीय मौसम, फसल कैलेंडर और कीट मार्गदर्शन दिखाने के लिए AgriAI को ऐप इस्तेमाल करते समय स्थान की अनुमति चाहिए। अनुमानित स्थान (लगभग 1 किमी) पूर्वानुमान के लिए AgriAI और Open-Meteo को भेजा जाएगा। इसे किसान प्रोफ़ाइल में सहेजा नहीं जाएगा। रद्द करने या अनुमति न देने पर प्लानर की जानकारी लोड नहीं होगी।';

  @override
  String get locationPermissionTitle => 'स्थान की अनुमति चाहिए';

  @override
  String get locationPermissionMessage =>
      'स्थानीय फार्म प्लानर लोड करने के लिए AgriAI इस्तेमाल करते समय स्थान की अनुमति दें। यह सुविधा फिर खोलने पर दोबारा कोशिश कर सकते हैं।';

  @override
  String get locationPermissionSettingsTitle =>
      'सेटिंग्स में स्थान की अनुमति दें';

  @override
  String get locationPermissionSettingsMessage =>
      'स्थान की अनुमति पहले ब्लॉक की गई थी। AgriAI ऐप सेटिंग्स खोलें, ऐप इस्तेमाल करते समय स्थान की अनुमति दें, फिर लौटकर दोबारा कोशिश करें।';

  @override
  String get locationServicesTitle => 'डिवाइस लोकेशन चालू करें';

  @override
  String get locationServicesMessage =>
      'डिवाइस लोकेशन बंद है। स्थानीय प्लानर जानकारी लोड करने के लिए इसे चालू करें। रद्द करने पर AgriAI जानकारी नहीं मँगाएगा।';

  @override
  String get locationCancel => 'रद्द करें';

  @override
  String get locationContinue => 'जारी रखें';

  @override
  String get locationTryAgain => 'फिर कोशिश करें';

  @override
  String get locationEnableGps => 'लोकेशन चालू करें';

  @override
  String get locationOpenSettings => 'ऐप सेटिंग्स खोलें';

  @override
  String get farmReminderPermissionTitle => 'खेत के रिमाइंडर चालू करें';

  @override
  String get farmReminderPermissionBody =>
      'AgriAI आपके चुने हुए समय पर खेत की जाँच, कीट की दोबारा जाँच और सिंचाई याद दिला सकता है। आवाज़ और कंपन आपके फ़ोन की सूचना सेटिंग के अनुसार होंगे।';

  @override
  String get farmReminderLater => 'बाद में';

  @override
  String get farmReminderEnable => 'सूचनाएँ चालू करें';

  @override
  String get farmReminderPestCheck => 'कीट जाँच';

  @override
  String get farmReminderIrrigation => 'सिंचाई';

  @override
  String get farmReminderCustom => 'अन्य काम';

  @override
  String get farmReminderFieldCheck => 'खेत की जाँच';

  @override
  String get farmReminderAdd => 'रिमाइंडर जोड़ें';

  @override
  String get farmReminderEdit => 'रिमाइंडर बदलें';

  @override
  String get farmReminderTaskTitle => 'याद रखने का काम';

  @override
  String get farmReminderTaskHint => 'जैसे: पत्ते जाँचें';

  @override
  String get farmReminderTitleRequired => 'रिमाइंडर का शीर्षक लिखें';

  @override
  String get farmReminderCategory => 'काम का प्रकार';

  @override
  String get farmReminderCrop => 'फसल (वैकल्पिक)';

  @override
  String get farmReminderLocalOnly =>
      'इस फ़ोन पर सहेजा जाता है। AgriAI बंद होने पर भी सूचना आ सकती है।';

  @override
  String get farmReminderChooseFuture => 'रिमाइंडर के लिए आगे का समय चुनें।';

  @override
  String farmReminderNotificationTitle(String crop) {
    return '$crop खेत का रिमाइंडर';
  }

  @override
  String farmReminderNotificationBody(String task) {
    return 'यह काम करने का समय है: $task';
  }

  @override
  String get farmReminderYourFarm => 'आपका खेत';

  @override
  String get farmReminderSaved => 'रिमाइंडर सहेजा और सूचना तय की गई।';

  @override
  String get farmReminderSavedWithoutNotification =>
      'रिमाइंडर सहेजा गया। सूचना पाने के लिए नोटिफ़िकेशन चालू करें।';

  @override
  String get farmReminderOneDayBefore => 'एक दिन पहले याद दिलाएँ';

  @override
  String get farmReminderOneDayBeforeHint =>
      'एक दिन पहले एक अतिरिक्त सूचना मिलेगी।';

  @override
  String farmReminderDayBeforeBody(String task) {
    return 'कल: $task';
  }

  @override
  String get farmReminderPermissionDenied =>
      'सूचनाएँ अभी बंद हैं। ऐप सेटिंग में AgriAI के लिए सूचनाएँ चालू करें।';

  @override
  String get farmReminderPermissionFailed =>
      'सूचनाएँ चालू नहीं हो सकीं। ऐप सेटिंग से फिर प्रयास करें।';

  @override
  String get farmReminderScheduleFailed =>
      'रिमाइंडर सहेजा गया, लेकिन सूचना तय नहीं हो सकी। नोटिफ़िकेशन सेटिंग जाँचकर फिर प्रयास करें।';

  @override
  String get farmReminderCalendarTitle => 'खेत के रिमाइंडर';

  @override
  String get farmReminderNotificationsOn => 'फ़ोन की सूचनाएँ चालू हैं';

  @override
  String get farmReminderNotificationsOff =>
      'रिमाइंडर पाने के लिए सूचनाएँ चालू करें';

  @override
  String get farmReminderEmptyTitle => 'अगला खेत का काम तय करें';

  @override
  String get farmReminderEmptyBody =>
      'खेत की जाँच, कीट की दोबारा जाँच या सिंचाई के लिए रिमाइंडर जोड़ें।';

  @override
  String get farmReminderCompleted => 'पूरा हुआ';

  @override
  String get farmReminderOverdue => 'बाकी';

  @override
  String get farmReminderSnooze => 'कल सुबह के लिए रखें';

  @override
  String get farmReminderDeleteTitle => 'रिमाइंडर हटाएँ?';

  @override
  String farmReminderDeleteMessage(String task) {
    return '“$task” और उसकी तय सूचना हटाएँ?';
  }

  @override
  String get farmPlannerLocationUnavailable =>
      'AgriAI को स्थान नहीं मिल पाया। जाँचें कि लोकेशन और Wi-Fi चालू हैं, फिर दोबारा कोशिश करें।';
}
