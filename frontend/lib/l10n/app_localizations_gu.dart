// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class AppLocalizationsGu extends AppLocalizations {
  AppLocalizationsGu([String locale = 'gu']) : super(locale);

  @override
  String get appTitle => 'એગ્રીએઆઈ નિદાન';

  @override
  String get commonCancel => 'રદ કરો';

  @override
  String get commonMenu => 'મેનૂ';

  @override
  String get commonNext => 'આગળ વધો';

  @override
  String get commonSave => 'સાચવો';

  @override
  String get commonDelete => 'કાઢી નાખો';

  @override
  String get commonMore => 'વધુ વિકલ્પો';

  @override
  String get commonViewReport => 'પીડીએફ રિપોર્ટ જુઓ';

  @override
  String get navHome => 'ડેશબોર્ડ';

  @override
  String get navDisease => 'પાન વિઝન';

  @override
  String get navIntegrated => 'સંકલિત સલાહ';

  @override
  String get chatTitle => 'એગ્રીએઆઈ સાથે વાત કરો';

  @override
  String get chatThinking => 'એગ્રીએઆઈ જવાબ તૈયાર કરી રહ્યું છે...';

  @override
  String get chatSubtitle => 'પાકના આરોગ્ય અને ખેતી વિશે ઉપયોગી જવાબો મેળવો.';

  @override
  String get chatWelcomeTitle => 'તમારો ખેતી સહાયક';

  @override
  String get chatWelcomeGreeting =>
      'નમસ્તે! AgriAI ચેટમાં તમારું સ્વાગત છે. આજે હું તમારી કેવી રીતે મદદ કરી શકું?';

  @override
  String get chatWelcomeBody =>
      'અંગ્રેજી, ગુજરાતી અથવા હિન્દીમાં પ્રશ્ન પૂછો. જવાબો એગ્રીએઆઈના પાક અને જમીનના જ્ઞાન પર આધારિત છે.';

  @override
  String get chatTryAsking => 'આવા પ્રશ્નો પૂછો';

  @override
  String get chatSuggestionDisease => 'પાનનો રોગ કેવી રીતે ઓળખી શકું?';

  @override
  String get chatSuggestionSoil => 'નબળી જમીનના આરોગ્ય માટે શું કરવું?';

  @override
  String get chatSuggestionCropCare => 'મારા પાકની ઉપજ કેવી રીતે વધારી શકું?';

  @override
  String get chatInputHint => 'તમારા પાક વિશે પૂછો...';

  @override
  String get chatNewConversation => 'નવી વાતચીત શરૂ કરો';

  @override
  String get chatConnectionRequired =>
      'વાતચીત કરતા પહેલાં AgriAI સર્વર સાથે જોડાઓ. આગળ વધવા માટે સાઇન ઇન કરો અથવા ખાતું બનાવો.';

  @override
  String get chatSignIn => 'સાઇન ઇન કરો';

  @override
  String get chatCreateAccount => 'ખાતું બનાવો';

  @override
  String chatResponseFailed(Object details) {
    return 'સંદેશ મોકલી શકાયો નથી: $details';
  }

  @override
  String get chatSources => 'જ્ઞાનના સ્ત્રોત';

  @override
  String get navNotes => 'ખેતરની નોંધો';

  @override
  String get navMarketPrices => 'મંડીના ભાવ';

  @override
  String get notesTitle => 'ખેતરની નોંધો';

  @override
  String get notesSyncNow => 'નોંધો સિંક કરો';

  @override
  String get notesNew => 'નવી નોંધ';

  @override
  String get notesSaveAs => 'નોંધ તરીકે સાચવો';

  @override
  String get notesSavedToast => 'નોંધ આ ઉપકરણમાં સાચવાઈ.';

  @override
  String get notesSaveFailed => 'નોંધ સાચવી શકાઈ નથી. ફરી પ્રયાસ કરો.';

  @override
  String get notesDelete => 'નોંધ કાઢી નાખો';

  @override
  String get notesDeleteConfirm => 'આ નોંધ અને તેના ફોટા કાઢી નાખવામાં આવશે.';

  @override
  String get notesEmptyTitle => 'હજી કોઈ નોંધ નથી';

  @override
  String get notesEmptyBody =>
      'ખેતરમાં જોયેલી વાત બોલીને કે લખીને સાચવો અને જરૂર હોય તો ફોટો ઉમેરો.';

  @override
  String get notesSynced => 'નોંધો તમારા ખાતામાં સિંક થઈ ગઈ છે.';

  @override
  String get notesSyncPending => 'આ ઉપકરણમાં સાચવી છે. જોડાણ મળતાં સિંક થશે.';

  @override
  String get notesEdit => 'નોંધમાં ફેરફાર';

  @override
  String get notesTitleField => 'નોંધનું શીર્ષક';

  @override
  String get notesTitleHint => 'ઉદાહરણ: ઘઉંનાં પાન પર ડાઘ';

  @override
  String get notesTranscriptField => 'તમે શું જોયું?';

  @override
  String get notesTranscriptHint => 'પાક, લક્ષણો અથવા ખેતરની સ્થિતિ લખો.';

  @override
  String get notesSpeechUnavailable =>
      'આ ઉપકરણમાં બોલીને લખવાની સુવિધા ઉપલબ્ધ નથી.';

  @override
  String get notesSpeak => 'બોલીને નોંધ ઉમેરો';

  @override
  String get notesStopSpeaking => 'સાંભળવાનું બંધ કરો';

  @override
  String get notesTakePhoto => 'ફોટો લો';

  @override
  String get notesChoosePhoto => 'ફોટો પસંદ કરો';

  @override
  String get notesPhotoFailed => 'ફોટો લોડ થયો નથી. ફરી પ્રયાસ કરો.';

  @override
  String get notesPhotoTitle => 'ફોટો';

  @override
  String get notesPhotoDownload => 'ફોનમાં સાચવો';

  @override
  String get notesPhotoSaved => 'ફોટો તમારી ગેલેરીમાં સાચવાયો.';

  @override
  String get notesPhotoSaveFailed => 'ફોટો સાચવી શકાયો નથી. ફરી પ્રયાસ કરો.';

  @override
  String get notesPrivateHint =>
      'તમારી નોંધો અને ફોટા માત્ર તમારા ખાતામાં દેખાશે.';

  @override
  String get marketPricesTitle => 'મંડીના ભાવ';

  @override
  String get marketPricesSubtitle => 'મંડીમાં પાકના તાજા ભાવ જુઓ';

  @override
  String get marketPricesSearch => 'પાક, મંડી અથવા જિલ્લાથી શોધો';

  @override
  String get marketPricesLoading => 'મંડીના ભાવ લોડ થઈ રહ્યા છે…';

  @override
  String get marketPricesError =>
      'મંડીના ભાવ મળી શક્યા નથી. જોડાણ તપાસીને ફરી પ્રયાસ કરો.';

  @override
  String get marketPricesEmpty => 'હાલમાં મંડીના ભાવ ઉપલબ્ધ નથી.';

  @override
  String get marketPricesNoMatches => 'તમારી શોધ માટે કોઈ ભાવ મળ્યા નથી.';

  @override
  String get marketPricesRefresh => 'ભાવ તાજા કરો';

  @override
  String get marketPricesUpdated => 'અપડેટ';

  @override
  String get marketPricesModal => 'સરેરાશ ભાવ';

  @override
  String get marketPricesRange => 'ઓછામાં ઓછો–વધુમાં વધુ';

  @override
  String get marketPricesDate => 'ભાવની તારીખ';

  @override
  String get marketPricesRetry => 'ફરી પ્રયાસ કરો';

  @override
  String get marketPricesSource => 'Farmer.in પરથી જાહેર મંડી ભાવ';

  @override
  String get soilLabFindButton => 'માટી તપાસ લેબ શોધો';

  @override
  String get soilLabTitle => 'માટી તપાસ પ્રયોગશાળાઓ';

  @override
  String get soilLabSearchHint => 'લેબ, શહેર અથવા જિલ્લાથી શોધો';

  @override
  String get soilLabAllGujarat => 'આખું ગુજરાત';

  @override
  String get soilLabLoadFailed => 'પ્રયોગશાળાની યાદી લોડ થઈ શકી નથી.';

  @override
  String get soilLabNoDistrictMatch =>
      'તમારા સાચવેલા જિલ્લામાં લેબ મળી નથી. વધુ જોવા આખું ગુજરાત પસંદ કરો.';

  @override
  String get soilLabNoResults => 'આ શોધમાં કોઈ લેબ મળી નથી.';

  @override
  String get soilLabVerifyNotice =>
      'યાદીની માહિતી બદલાઈ શકે છે. જતાં પહેલાં ખાતરી કરો.';

  @override
  String get soilLabPincode => 'પિન';

  @override
  String get soilLabPhone => 'ફોન';

  @override
  String get soilLabCopyLocation => 'સ્થાન કૉપી કરો';

  @override
  String get soilLabLocationCopied => 'સ્થાન કૉપી થયું';

  @override
  String get navHistory => 'ઇતિહાસ';

  @override
  String get navProfile => 'ખેડૂત પ્રોફાઇલ';

  @override
  String get navSettings => 'સેટિંગ્સ';

  @override
  String get navHelp => 'મદદ અને કૃષિ જ્ઞાન';

  @override
  String get onboardingTitle1 => 'ચોક્કસ પાન રોગ નિદાન';

  @override
  String get onboardingDesc1 =>
      'જામફળ, પપૈયા, રીંગણ, દિવેલા અને જીરુંમાં 40 રોગોની સચોટ ઓળખ ગ્રેડ-કેમ હીટમેપ સાથે.';

  @override
  String get onboardingTitle2 => 'જમીન આરોગ્ય અને શાપ વિશ્લેષણ';

  @override
  String get onboardingDesc2 =>
      '23 ભૌતિક-રાસાયણિક અને સ્પેક્ટ્રલ સેન્સર રીડિંગ્સનું એક્સજીબુસ્ટ અને શાપ મોડેલ દ્વારા મૂલ્યાંકન.';

  @override
  String get onboardingTitle3 => 'મલ્ટિમોડલ સંકલિત નિર્ણય';

  @override
  String get onboardingDesc3 =>
      'પાનના લક્ષણો અને જમીનના પોષક તત્ત્વોને જોડીને 122 કૃષિ નિયમો અનુસાર ખાતર અને દવાઓની ભલામણ.';

  @override
  String get onboardingGetStarted => 'શરૂ કરો';

  @override
  String get onboardingSkip => 'છોડો';

  @override
  String get langEnglish => 'English (અંગ્રેજી)';

  @override
  String get langHindi => 'हिन्दी (હિન્દી)';

  @override
  String get langGujarati => 'ગુજરાતી (Gujarati)';

  @override
  String get dashboardTitle => 'એગ્રીએઆઈ ખેડૂત પોર્ટલ';

  @override
  String get dashboardViewAll => 'બધા જુઓ';

  @override
  String get cropGuava => 'જામફળ (Guava)';

  @override
  String get cropPapaya => 'પપૈયા (Papaya)';

  @override
  String get cropBrinjal => 'રીંગણ (Brinjal)';

  @override
  String get cropCastor => 'દિવેલા / એરંડા (Castor)';

  @override
  String get cropCumin => 'જીરું (Cumin)';

  @override
  String get diseaseRunInference => 'પાંદડાનું આરોગ્ય તપાસો';

  @override
  String get soilScreenTitle => 'જમીન આરોગ્ય અને પોષક તત્વો';

  @override
  String get soilSelectCrop => 'વાવેલો પાક પસંદ કરો';

  @override
  String get soilPh => 'પીએચ સ્તર (pH)';

  @override
  String get soilConductivity => 'વિદ્યુત વાહકતા (EC µS/cm)';

  @override
  String get soilNitrogen => 'નાઇટ્રોજન (N) kg/ha';

  @override
  String get soilPhosphorus => 'ફોસ્ફરસ (P) kg/ha';

  @override
  String get soilPotassium => 'પોટાશ (K) kg/ha';

  @override
  String get soilCopper => 'તાંબુ / કોપર (Cu) ppm';

  @override
  String get soilFerrous => 'લોહતત્વ / ફેરસ (Fe) ppm';

  @override
  String get soilManganese => 'મેંગેનીઝ (Mn) ppm';

  @override
  String get soilSulphur => 'સલ્ફર / ગંધક (S) ppm';

  @override
  String get soilZinc => 'જસત / ઝીંક (Zn) ppm';

  @override
  String get soilLai => 'પર્ણ ક્ષેત્રફળ સૂચકાંક (LAI)';

  @override
  String get soilTii => 'થર્મલ ઇન્ફ્રારેડ સૂચકાંક (TII)';

  @override
  String get soilAri => 'એન્થોસાયનિન સૂચકાંક (ARI)';

  @override
  String get soilRbi => 'રેડ-બ્લુ સૂચકાંક (RBI)';

  @override
  String get soilCri => 'કેરોટીનોઇડ સૂચકાંક (CRI)';

  @override
  String get soilFai => 'પર્ણ શોષણ સૂચકાંક (FAI)';

  @override
  String get soilMri => 'ભેજ પરાવર્તન સૂચકાંક (MRI)';

  @override
  String get soilHci => 'હ્યુમિક રચના સૂચકાંક (HCI)';

  @override
  String get soilCnRatio => 'કાર્બન-નાઇટ્રોજન ગુણોત્તર (C/N)';

  @override
  String get soilResultTitle => 'જમીન આરોગ્ય પરિણામ';

  @override
  String get soilStatusHealthy => 'તંદુરસ્ત જમીન સ્થિતિ';

  @override
  String get soilStatusUnhealthy => 'સુધારવા યોગ્ય અસ્વસ્થ જમીન';

  @override
  String get soilStatusInconclusive => 'નિષ્કર્ષ અસ્પષ્ટ — લેબમાં તપાસ કરાવો';

  @override
  String soilInconclusiveHelp(Object features) {
    return 'આ માપો મોડેલના તાલીમ ડેટાની બહાર છે: $features. મોડેલ વિશ્વસનીય સ્વસ્થ/અસ્વસ્થ પરિણામ આપી શકતું નથી. કૃપા કરીને માટીની લેબમાં તપાસ કરાવો.';
  }

  @override
  String soilInconclusiveSpeech(Object crop) {
    return '$crop માટે જમીન અહેવાલ. આ માપો માટે મોડેલ વિશ્વસનીય પરિણામ આપી શકતું નથી. કૃપા કરીને જમીનની પ્રયોગશાળામાં તપાસ કરાવો.';
  }

  @override
  String soilResultSpeechSummary(
    Object crop,
    Object status,
    Object probability,
  ) {
    return '$crop માટે જમીન અહેવાલ. એકંદર સ્થિતિ $status છે અને આરોગ્ય ગુણાંક $probability ટકા છે.';
  }

  @override
  String soilInsightFeatureValue(Object feature, Object value, Object unit) {
    return '$feature: $value $unit';
  }

  @override
  String get soilBadgeHigh => 'વધુ ⚠';

  @override
  String get soilBadgeLow => 'ઓછું ⬇';

  @override
  String get soilBadgeOptimal => 'યોગ્ય ✓';

  @override
  String get soilBadgeAcidicLow => 'એસિડિક (ઓછું) ⬇';

  @override
  String get soilBadgeAlkalineHigh => 'આલ્કલાઇન (વધુ) ⚠';

  @override
  String get soilBadgeCheck => 'તપાસો ⚠';

  @override
  String get soilAdviceEcHigh =>
      'વધુ ક્ષાર પોષકતત્ત્વોનું શોષણ અટકાવે છે — સ્વચ્છ પાણીથી ધુઓ અથવા જિપ્સમ આપો.';

  @override
  String get soilAdviceEcLow =>
      'ઓગળેલા ક્ષારો ખૂબ ઓછા છે — સંતુલિત સજીવ ખાતર અથવા NPK આપો.';

  @override
  String get soilAdviceEcOptimal =>
      'સ્વસ્થ મૂળના વિકાસ માટે ક્ષારનું પ્રમાણ સુરક્ષિત છે.';

  @override
  String get soilAdvicePhLow =>
      'જમીન એસિડિક છે — pH સંતુલિત કરવા કૃષિ ચૂનો આપો.';

  @override
  String get soilAdvicePhHigh =>
      'જમીન આલ્કલાઇન છે — જિપ્સમ અથવા સજીવ ખાતર આપો.';

  @override
  String get soilAdvicePhOptimal =>
      'પોષકતત્ત્વોના શોષણ માટે pH યોગ્ય શ્રેણીમાં છે.';

  @override
  String get soilAdviceNitrogenLow =>
      'નાઇટ્રોજન ઓછું છે — યુરિયા અથવા નાઇટ્રોજનયુક્ત સજીવ ખાતર આપો.';

  @override
  String get soilAdviceNitrogenHigh =>
      'નાઇટ્રોજન વધુ છે — વધારે પાંદડાંની વૃદ્ધિ અટકાવવા યુરિયા ઘટાડો.';

  @override
  String get soilAdviceNitrogenOptimal =>
      'નાઇટ્રોજનનું પ્રમાણ તંદુરસ્ત વનસ્પતિ વૃદ્ધિ માટે યોગ્ય છે.';

  @override
  String get soilAdvicePhosphorusLow =>
      'ફોસ્ફરસ ઓછું છે — મૂળ પાસે DAP અથવા SSP આપો.';

  @override
  String get soilAdvicePhosphorusOptimal =>
      'મજબૂત મૂળના વિકાસ માટે ફોસ્ફરસ પૂરતું છે.';

  @override
  String get soilAdvicePotassiumLow =>
      'પોટેશિયમ ઓછું છે — ફળની ગુણવત્તા અને રોગપ્રતિકારક શક્તિ માટે MOP/SOP આપો.';

  @override
  String get soilAdvicePotassiumOptimal =>
      'પોટેશિયમ પાણીનું સંતુલન અને પાકની સહનશક્તિ જાળવે છે.';

  @override
  String get soilAdviceSulphurLow =>
      'સલ્ફર ઓછું છે — એલિમેન્ટલ સલ્ફર અથવા જિપ્સમ આપો.';

  @override
  String get soilAdviceSulphurOptimal =>
      'પ્રોટીન અને તેલના નિર્માણ માટે સલ્ફર પૂરતું છે.';

  @override
  String get soilAdviceZincLow =>
      'ઝિંકની ઉણપ — ઝિંક સલ્ફેટ (ZnSO4) જમીનમાં અથવા પાન પર છાંટો.';

  @override
  String get soilAdviceZincOptimal => 'ઝિંકનું પ્રમાણ તંદુરસ્ત શ્રેણીમાં છે.';

  @override
  String get soilAdviceIronLow =>
      'આયર્નની ઉણપ — સજીવ દ્રવ્ય સાથે ફેરસ સલ્ફેટ (FeSO4) આપો.';

  @override
  String get soilAdviceIronOptimal =>
      'હરિતદ્રવ્યના ઉત્પાદન માટે આયર્ન પૂરતું છે.';

  @override
  String get soilAdviceGenericOptimal => 'સ્વીકાર્ય શ્રેણીમાં છે.';

  @override
  String get soilAdviceGenericCheck =>
      'આ માપદંડ માટે જમીનમાં સુધારો કરવાનું વિચારો.';

  @override
  String get integratedScreenTitle => 'સંકલિત બહુવિધ કૃષિ સલાહ';

  @override
  String get integratedSummary => 'કૃષિ સારાંશ';

  @override
  String get integratedAdvisory => 'ખેડૂત સલાહ';

  @override
  String get historyScreenTitle => 'નિદાન ઇતિહાસ અને આર્કાઇવ્સ';

  @override
  String get historyAllCrops => 'બધા પાકો';

  @override
  String get profileScreenTitle => 'ખેડૂત પ્રોફાઇલ અને ખેતરની વિગત';

  @override
  String get profileFarmerName => 'ખેડૂતનું નામ';

  @override
  String get profileFarmLocation => 'ગામ / વિસ્તાર';

  @override
  String get profileTotalArea => 'કુલ જમીન (વીંઘા/એકર)';

  @override
  String get profileSaveSuccess => 'પ્રોફાઇલ સાચવવામાં આવી છે';

  @override
  String get profileMyReports => 'મારા રિપોર્ટ';

  @override
  String get profileMyReportsSubtitle => 'નિદાનના PDF જુઓ અને ડાઉનલોડ કરો';

  @override
  String get profileReportsTitle => 'મારા નિદાન રિપોર્ટ';

  @override
  String get profileReportsEmpty =>
      'હજુ ડાઉનલોડ કરી શકાય તેવા રિપોર્ટ નથી. રિપોર્ટ બનાવવા જમીન અને છબીનું સંકલિત નિદાન કરો.';

  @override
  String get profileReportsLoginRequired =>
      'તમારા વ્યક્તિગત રિપોર્ટ જોવા માટે ઑનલાઇન ખેડૂત ખાતામાં સાઇન ઇન કરો.';

  @override
  String get profileReportsError =>
      'તમારા રિપોર્ટ લોડ થઈ શક્યા નથી. કનેક્શન તપાસીને ફરી પ્રયાસ કરો.';

  @override
  String get settingsScreenTitle => 'સેટિંગ્સ અને સર્વર કનેક્શન';

  @override
  String get settingsApiUrl => 'સર્વર URL';

  @override
  String get settingsApiHint =>
      'Android ઇમ્યુલેટર: http://10.0.2.2:8000/api; એ જ Wi-Fi પર ફોન: તમારા લેપટોપનું LAN IP વાપરો; જાહેર સર્વર માટે HTTPS જરૂરી છે';

  @override
  String get settingsSecurityNotice =>
      'HTTP ફક્ત વિશ્વસનીય સ્થાનિક/ખાનગી નેટવર્ક પર વાપરો; જાહેર સર્વર માટે HTTPS જરૂરી છે. HTTP પર ઓળખપત્રો એન્ક્રિપ્ટ થતા નથી.';

  @override
  String get settingsInvalidUrl =>
      'માન્ય સર્વર URL દાખલ કરો. HTTP ફક્ત સ્થાનિક/ખાનગી હોસ્ટ માટે મંજૂર છે; જાહેર સર્વર માટે HTTPS વાપરો.';

  @override
  String get settingsLanguage => 'એપ્લિકેશનની ભાષા';

  @override
  String get settingsTheme => 'ડાર્ક મોડ થીમ';

  @override
  String get settingsConnOnline => 'એગ્રીએઆઈ સર્વર સાથે જોડાયેલ છે';

  @override
  String get settingsConnOffline => 'સર્વર સાથે કનેક્ટ થઈ શકતું નથી';

  @override
  String get authWelcomeTitle => 'AgriAI માં આપનું સ્વાગત છે';

  @override
  String get authWelcomeSubtitle => 'આગળ વધવા માટે સાઇન ઇન કરો';

  @override
  String get authEmailLabel => 'ઇમેઇલ સરનામું';

  @override
  String get authPasswordLabel => 'પાસવર્ડ';

  @override
  String get authRememberMe => 'મને યાદ રાખો';

  @override
  String get authForgotPassword => 'પાસવર્ડ ભૂલી ગયા?';

  @override
  String get authLogin => 'લૉગ ઇન';

  @override
  String get authNoAccount => 'ખાતું નથી?';

  @override
  String get authCreateAccount => 'ખાતું બનાવો';

  @override
  String get authRegisterTitle => 'તમારું ખાતું બનાવો';

  @override
  String get authFullName => 'પૂરું નામ';

  @override
  String get authMobile => 'વોટ્સએપ નંબર';

  @override
  String get authWhatsappOptIn =>
      'હું WhatsApp પર નોંધણીની પુષ્ટિ અને નિદાન અહેવાલો મેળવવા સંમત છું.';

  @override
  String get profileWhatsappNotifications => 'WhatsApp સૂચનાઓ';

  @override
  String get profileWhatsappNotificationsDescription =>
      'AgriAI ને આ નંબર પર નોંધણી પુષ્ટિ અને નિદાન PDF મોકલવાની મંજૂરી આપો.';

  @override
  String get pdfWhatsAppConsentRequired =>
      'અહેવાલ મોકલતા પહેલાં પ્રોફાઇલમાં WhatsApp સૂચનાઓ ચાલુ કરો.';

  @override
  String get pdfWhatsAppSetupRequired =>
      'પહેલા પ્રોફાઇલમાં WhatsApp નંબર ઉમેરો અને અહેવાલ મોકલવાની મંજૂરી આપો.';

  @override
  String pdfWhatsAppConfirm(Object crop, Object sampleId, Object number) {
    return '$crop માટેનો નિદાન PDF (નમૂનો $sampleId) WhatsApp નંબર $number પર મોકલવો?';
  }

  @override
  String get authConfirmPassword => 'પાસવર્ડની પુષ્ટિ કરો';

  @override
  String get authState => 'રાજ્ય';

  @override
  String get authDistrict => 'જિલ્લો (વૈકલ્પિક)';

  @override
  String get authVillageCity => 'ગામ / શહેર (વૈકલ્પિક)';

  @override
  String get authCountry => 'દેશ';

  @override
  String get authCountryRequired => 'કૃપા કરીને તમારો દેશ દાખલ કરો.';

  @override
  String get authAlreadyAccount => 'પહેલેથી ખાતું છે?';

  @override
  String get authPasswordRequirements =>
      'ઓછામાં ઓછા 8 અક્ષરો, જેમાં મોટા-નાના અક્ષરો અને એક અંક હોય.';

  @override
  String get authEmailRequired => 'કૃપા કરીને ઇમેઇલ સરનામું દાખલ કરો.';

  @override
  String get authEmailInvalid => 'કૃપા કરીને માન્ય ઇમેઇલ સરનામું દાખલ કરો.';

  @override
  String get authPasswordRequired => 'પાસવર્ડ જરૂરી છે.';

  @override
  String get authNameRequired => 'કૃપા કરીને તમારું નામ દાખલ કરો.';

  @override
  String get authMobileInvalid => 'કૃપા કરીને માન્ય મોબાઇલ નંબર દાખલ કરો.';

  @override
  String get authStateRequired => 'કૃપા કરીને રાજ્ય દાખલ કરો.';

  @override
  String get authPasswordsMismatch => 'પાસવર્ડ મેળ ખાતા નથી.';

  @override
  String get authPasswordWeak =>
      'ઓછામાં ઓછા 8 અક્ષરો, મોટા-નાના અક્ષરો અને એક અંક વાપરો.';

  @override
  String get authAccountExists =>
      'આ ઇમેઇલ સાથેનું ખાતું પહેલેથી અસ્તિત્વમાં છે.';

  @override
  String get authMobileExists =>
      'આ મોબાઇલ નંબર સાથેનું ખાતું પહેલેથી અસ્તિત્વમાં છે.';

  @override
  String get authInvalidCredentials => 'ઇમેઇલ અથવા પાસવર્ડ ખોટો છે.';

  @override
  String get authNetworkError =>
      'નેટવર્ક કનેક્શન નિષ્ફળ થયું. કનેક્શન અને સર્વર સરનામું તપાસો.';

  @override
  String get authSomethingWrong =>
      'કંઈક ખોટું થયું. કૃપા કરીને ફરી પ્રયાસ કરો.';

  @override
  String get authRegistrationSuccess =>
      'ખાતું બનાવ્યું. આગળ વધવા માટે સાઇન ઇન કરો.';

  @override
  String get authRegistrationSuccessWhatsapp =>
      'ખાતું બનાવ્યું અને WhatsApp પુષ્ટિ મોકલાઈ. આગળ વધવા માટે સાઇન ઇન કરો.';

  @override
  String get authRegistrationSuccessWhatsAppPending =>
      'ખાતું બનાવ્યું, પરંતુ WhatsApp પુષ્ટિ મોકલી શકાઈ નથી. આગળ વધવા માટે સાઇન ઇન કરો.';

  @override
  String get authLoading => 'સાઇન ઇન થઈ રહ્યું છે...';

  @override
  String get authSecureConnectionRequired =>
      'HTTP પર લૉગ ઇન ફક્ત સ્થાનિક/ખાનગી હોસ્ટ માટે મંજૂર છે. જાહેર સર્વર માટે HTTPS વાપરો.';

  @override
  String get authRegistering => 'તમારું ખાતું બનાવાઈ રહ્યું છે...';

  @override
  String get authShowPassword => 'પાસવર્ડ બતાવો';

  @override
  String get authHidePassword => 'પાસવર્ડ છુપાવો';

  @override
  String get authForgotTitle => 'પાસવર્ડ રીસેટ કરો';

  @override
  String get authForgotDescription =>
      'તમારા AgriAI ખાતા સાથે જોડાયેલ ઇમેઇલ દાખલ કરો. ખાતું હશે તો રીસેટ કોડ મોકલવામાં આવશે.';

  @override
  String get authResetCodeDescription =>
      'તમારા ઇમેઇલ પર મોકલેલો 8 અંકનો કોડ દાખલ કરો અને નવો પાસવર્ડ પસંદ કરો.';

  @override
  String get authResetCodeLabel => '8 અંકનો રીસેટ કોડ';

  @override
  String get authResetSubmit => 'પાસવર્ડ રીસેટની વિનંતી કરો';

  @override
  String get authResetConfirm => 'પાસવર્ડ રીસેટ કરો';

  @override
  String get authResetResend => 'કોડ ફરી મોકલો';

  @override
  String get authResetCodeSent =>
      'આ સરનામે ખાતું હશે તો રીસેટ કોડ મોકલવામાં આવશે.';

  @override
  String get authResetInvalidCode =>
      'રીસેટ કોડ અમાન્ય છે અથવા તેની સમયમર્યાદા પૂરી થઈ છે. નવો કોડ માગો.';

  @override
  String get authResetSuccess =>
      'પાસવર્ડ બદલાયો. હવે નવા પાસવર્ડથી સાઇન ઇન કરો.';

  @override
  String get authResetNotConfigured =>
      'આ સર્વર પર પાસવર્ડ રીસેટ ગોઠવાયેલ નથી. કોઈ ઇમેઇલ મોકલાયો નથી.';

  @override
  String get authEmailUnavailable =>
      'ઇમેઇલ મોકલી શકાયો નથી. કૃપા કરીને પછીથી ફરી પ્રયાસ કરો.';

  @override
  String get authLogout => 'લૉગ આઉટ';

  @override
  String get authLogoutConfirmMessage =>
      'શું તમે AgriAI માંથી લૉગ આઉટ કરવા માંગો છો?';

  @override
  String get authLanguageSelectionLabel => 'ભાષા પસંદ કરો';

  @override
  String get profileState => 'રાજ્ય';

  @override
  String get profileDistrict => 'જિલ્લો';

  @override
  String get profileFarmName => 'ખેતરનું નામ';

  @override
  String get profileCrops => 'વાવેલા પાક';

  @override
  String get profileOtherCrops => 'અન્ય પાક (અલ્પવિરામથી અલગ કરો)';

  @override
  String get profileIrrigation => 'સિંચાઈની પદ્ધતિ';

  @override
  String get profileExperience => 'ખેતીનો અનુભવ (વર્ષ)';

  @override
  String get profileRequired => 'આ માહિતી જરૂરી છે.';

  @override
  String get profileAreaInvalid => 'ખેતરનું માન્ય ક્ષેત્રફળ દાખલ કરો.';

  @override
  String get profileSaveError =>
      'તમારી પ્રોફાઇલ સાચવી શકાઈ નથી. કૃપા કરીને ફરી પ્રયાસ કરો.';

  @override
  String get commonRequired => 'ફરજિયાત';

  @override
  String get commonEnterNumber => 'સંખ્યા દાખલ કરો';

  @override
  String get commonUnknown => 'અજ્ઞાત';

  @override
  String get commonYes => 'હા';

  @override
  String get commonNo => 'ના';

  @override
  String dashboardWelcomeFarmer(Object farmerName) {
    return 'સ્વાગત છે, $farmerName!';
  }

  @override
  String get dashboardDiagnosticTools => 'નિદાન માટેના AI સાધનો';

  @override
  String get dashboardWeatherSetup => 'સ્થાનિક હવામાન સેટ કરો';

  @override
  String get dashboardWeatherSetupSubtitle =>
      'આજનું હવામાન અને ઉપયોગી ચેતવણીઓ જુઓ.';

  @override
  String get dashboardWeatherToday => 'આજનું હવામાન';

  @override
  String get resultViewCareSteps => 'સંભાળનાં પગલાં જુઓ';

  @override
  String get resultViewFertilizerPlan => 'ખાતર યોજના જુઓ';

  @override
  String get resultAskAgriai => 'AgriAI ને પૂછો';

  @override
  String get resultOpenPdf => 'PDF ખોલો / ડાઉનલોડ કરો';

  @override
  String get resultSavedToHistory => 'તમારા ઇતિહાસમાં સાચવ્યું';

  @override
  String get leafStagePreparingImage => 'ચિત્ર તૈયાર થાય છે';

  @override
  String get leafStageCheckingLeaf => 'પાનની તપાસ થાય છે';

  @override
  String get leafStagePreparingResult => 'પરિણામ તૈયાર થાય છે';

  @override
  String get dashboardLeafTool => 'પાંદડાના રોગની વિઝન ઓળખ';

  @override
  String get dashboardLeafToolDesc =>
      'Grad-CAM હીટમેપ્સ સાથે 40 પેથોલોજિકલ વર્ગોમાં ડીપ CNN વિઝન વર્ગીકરણ.';

  @override
  String get dashboardSoilTool => 'જમીન સ્વાસ્થ્ય અને SHAP એનાલિટિક્સ';

  @override
  String get dashboardSoilToolDesc =>
      'XGBoost ડિસિસન ટ્રીઝનો ઉપયોગ કરીને ભૌતિક-રાસાયણિક અને સ્પેક્ટ્રલ સેન્સર પરિમાણોનું મૂલ્યાંકન.';

  @override
  String get dashboardAdvisoryTool => 'સંપૂર્ણ મલ્ટિમોડલ નિર્ણય સલાહ';

  @override
  String get dashboardAdvisoryToolDesc =>
      'એકીકૃત કૃષિ ભલામણો જનરેટ કરવા માટે પાંદડાના રોગની આગાહીઓ અને જમીનની બુદ્ધિનું સંયોજન.';

  @override
  String get dashboardSupportedModels => 'સમર્થિત પાક મોડેલ';

  @override
  String get dashboardRecentFieldDiagnoses => 'તાજેતરના ખેતર નિદાન';

  @override
  String get dashboardArchives => 'આર્કાઇવ';

  @override
  String get dashboardEmptyHistory =>
      'હજી કોઈ નિદાન નોંધ નથી. પાંદડાના રોગ અથવા સંકલિત સલાહ અજમાવો!';

  @override
  String get diseaseTargetCrop => 'લક્ષિત ઉગાડેલો પાક:';

  @override
  String get diseaseStepCrop => 'પાક પસંદ કરો';

  @override
  String get diseaseStepPhoto => 'પાંદડાનો ફોટો ઉમેરો';

  @override
  String get diseaseStepAnalyze => 'પરિણામ જુઓ';

  @override
  String diseaseInferenceError(Object details) {
    return 'ઓળખમાં ભૂલ: $details';
  }

  @override
  String get diseaseRunningInference =>
      'પાંદડામાં રોગનાં લક્ષણો તપાસી રહ્યા છીએ…';

  @override
  String get diseaseTopThree => 'ટોચના 3 સંભવિત પરિણામો';

  @override
  String get diseaseProtectionRemedy => 'નિયત રક્ષણ ઉપાય જુઓ';

  @override
  String diseaseCropConfidence(Object crop, Object confidence) {
    return 'પાક: $crop  •  વિશ્વાસ: $confidence%';
  }

  @override
  String soilAnalysisError(Object details) {
    return 'જમીન વિશ્લેષણમાં ભૂલ: $details';
  }

  @override
  String get soilResetDefaults => 'મૂળ મૂલ્યો ફરી સેટ કરો';

  @override
  String get soilHealthyPreset => 'તંદુરસ્ત નમૂનો';

  @override
  String get soilSalinityPreset => 'ખારાશનો કેસ';

  @override
  String get soilStartWithSample =>
      'નમૂનાથી શરૂ કરો અથવા જમીનના તમારા માપ દાખલ કરો.';

  @override
  String get soilChemistrySection => 'પોષકતત્ત્વો અને જમીનની રસાયણિક સ્થિતિ';

  @override
  String get soilChemistryDescription =>
      'તમારા માટી પરીક્ષણમાંથી pH, વાહકતા અને મુખ્ય પોષક તત્ત્વો દાખલ કરો.';

  @override
  String get soilMicronutrientsDescription =>
      'માપેલી સાંદ્રતા ppm માં દાખલ કરો.';

  @override
  String get soilAnalyzing => 'જમીનનું આરોગ્ય તપાસાઈ રહ્યું છે…';

  @override
  String get soilAnalyze => 'જમીનનું આરોગ્ય તપાસો';

  @override
  String get soilAssessment => 'જમીનના આરોગ્યનું મૂલ્યાંકન';

  @override
  String get soilAssessmentDescription =>
      'તમારા માટી પરીક્ષણનાં 10 માપ દાખલ કરો. દરેક ફીલ્ડની બાજુમાં આપેલા એકમો વાપરો.';

  @override
  String soilStatusLabel(Object status) {
    return 'જમીનની સ્થિતિ: $status';
  }

  @override
  String soilCropHealthyProbability(Object crop, Object probability) {
    return 'પાક: $crop  •  તંદુરસ્ત હોવાની સંભાવના: $probability%';
  }

  @override
  String get soilShapExplanation =>
      'દરેક સેન્સર માપનું XGBoost જમીન આરોગ્ય વર્ગીકરણ પરનું યોગદાન:';

  @override
  String get soilNoShapFeatures => 'કોઈ SHAP લક્ષણ મળ્યાં નથી.';

  @override
  String get soilAmendments => 'નિયત જમીન સુધારક જુઓ';

  @override
  String integratedError(Object details) {
    return 'સંકલિત વિશ્લેષણમાં ભૂલ: $details';
  }

  @override
  String get integratedStepCrop => 'તમારો પાક પસંદ કરો';

  @override
  String get integratedSameField => 'એક જ ખેતરનો નમૂનો';

  @override
  String get integratedSameFieldHint =>
      'પાંદડાં અને જમીનના માપ એક જ ખેતરના હોય ત્યારે પસંદ કરો.';

  @override
  String get integratedStepLeaf => 'પાંદડાનો ફોટો ઉમેરો';

  @override
  String get integratedStepSoil => 'જમીન સેન્સરના માપ';

  @override
  String get integratedReadingsHint =>
      'આ સલાહમાં જમીન અને સ્પેક્ટ્રલનાં 19 પ્રતિનિધિ માપ સામેલ છે.';

  @override
  String get integratedMoreReadings => 'માટીના 3 વધુ માપ';

  @override
  String get integratedCombining => 'પાક અને જમીનના આંકડા જોડાઈ રહ્યા છે…';

  @override
  String get integratedGenerate => 'સંકલિત સલાહ બનાવો';

  @override
  String get integratedIntroTitle => 'સંકલિત ખેતી સલાહ';

  @override
  String get integratedIntroDescription =>
      'ખેતર માટે એક જ મૂલ્યાંકન મેળવવા પાંદડાના રોગની ઓળખને જમીનના વિશ્લેષણ સાથે જોડો.';

  @override
  String integratedSampleLabel(Object sampleId) {
    return 'નમૂનો: $sampleId';
  }

  @override
  String integratedCropPaired(Object crop, Object paired) {
    return 'પાક: $crop  •  જોડાયેલ: $paired';
  }

  @override
  String integratedRiskLabel(Object risk) {
    return '$risk જોખમ';
  }

  @override
  String get integratedGuardrailAlerts => 'ખેતી સંબંધિત ચેતવણીઓ';

  @override
  String get integratedFertilizerList => 'નિયત ખાતર અને જમીન સુધારક';

  @override
  String integratedRateAdvisory(Object dosage, Object advisory) {
    return 'માત્રા: $dosage\nસલાહ: $advisory';
  }

  @override
  String imagePickerError(Object details) {
    return 'ફોટો પસંદગી ખોલી શકાઈ નથી. $details';
  }

  @override
  String get imageRemove => 'ફોટો દૂર કરો';

  @override
  String get imageChooseAnother => 'બીજો ફોટો પસંદ કરો';

  @override
  String get imageTakePhoto => 'ફોટો લો';

  @override
  String get imageChooseGallery => 'ગેલેરીમાંથી પસંદ કરો';

  @override
  String get imageOpening => 'ફોટા ખૂલી રહ્યા છે…';

  @override
  String get imageSelected => 'પસંદ કરેલો પાંદડાનો ફોટો';

  @override
  String get gradcamUnavailable => 'આ પરિણામ માટે Grad-CAM હીટમેપ ઉપલબ્ધ નથી.';

  @override
  String get gradcamRenderFailed => 'હીટમેપ ચિત્ર બતાવી શકાયું નથી.';

  @override
  String get gradcamLoadFailed => 'હીટમેપ ચિત્ર લોડ થઈ શક્યું નથી.';

  @override
  String get gradcamCompare => 'સરખામણી કરો';

  @override
  String get gradcamOriginal => 'મૂળ ફોટો';

  @override
  String get gradcamOnly => 'હીટમેપ';

  @override
  String get gradcamIntensity => 'હીટમેપની તીવ્રતા:';

  @override
  String get gradcamHighInfluence => 'રોગનો ઊંચો પ્રભાવ (ડાઘ)';

  @override
  String get gradcamHealthyBackground => 'તંદુરસ્ત / પાંદડાની પૃષ્ઠભૂમિ';

  @override
  String get historyRefreshRecords => 'નોંધો ફરી લોડ કરો';

  @override
  String get historyFilterCropLabel => 'પાક ફિલ્ટર:';

  @override
  String get historyEmptyTitle => 'કોઈ નિદાન નોંધ મળી નથી.';

  @override
  String get historyEmptyDescription =>
      'પરિણામો સાચવવા પાંદડા અથવા જમીનનું નિદાન કરો.';

  @override
  String get historyDeleteTitle => 'નોંધ કાઢી નાખો';

  @override
  String historyDeleteMessage(Object sampleId) {
    return 'નિદાન નોંધ $sampleId કાઢી નાખવી છે?';
  }

  @override
  String historyDateLabel(Object date) {
    return 'તારીખ: $date';
  }

  @override
  String historyRiskLabel(Object risk) {
    return 'જોખમ: $risk';
  }

  @override
  String historyConfidenceLabel(Object confidence) {
    return 'વિશ્વાસ: $confidence%';
  }

  @override
  String historySampleLabel(Object sampleId) {
    return 'નમૂના ID: $sampleId';
  }

  @override
  String historyLeafDiagnosis(Object diagnosis) {
    return 'પાંદડાનું નિદાન: $diagnosis';
  }

  @override
  String historySoilHealth(Object status) {
    return 'જમીનનું આરોગ્ય: $status';
  }

  @override
  String get historyAgronomicSynthesis => 'ખેતીનું સંકલિત વિશ્લેષણ';

  @override
  String get historyViewPdf => 'PDF અહેવાલ જુઓ';

  @override
  String get historyViewOfficialPdf => 'સત્તાવાર નિદાન PDF જુઓ';

  @override
  String get pdfShareReport => 'અહેવાલ શેર કરો';

  @override
  String pdfCropRisk(Object crop, Object risk) {
    return 'લક્ષિત પાક: $crop  •  જોખમ: $risk';
  }

  @override
  String get pdfSummaryTitle => 'ખેતી નિદાનનો સારાંશ';

  @override
  String get pdfFallbackSummary =>
      'EfficientNetB0 CNN અને XGBoost જમીન મોડેલથી બનાવેલો સંકલિત અહેવાલ.';

  @override
  String get pdfEndpoint => 'સત્તાવાર અહેવાલનું સરનામું:';

  @override
  String get pdfBackendAvailable => 'અહેવાલ બેકએન્ડ ડેટાબેઝમાં ઉપલબ્ધ છે';

  @override
  String pdfOpening(Object url) {
    return 'PDF દસ્તાવેજ ખૂલી રહ્યો છે: $url';
  }

  @override
  String get pdfDownloadOpen => 'સત્તાવાર PDF ડાઉનલોડ / ખોલો';

  @override
  String get pdfEmailReport => 'WhatsApp પર અહેવાલ મોકલો';

  @override
  String get pdfEmailSent => 'અહેવાલ તમારા WhatsApp નંબર પર મોકલાયો.';

  @override
  String get pdfEmailNotConfigured => 'આ સર્વર પર WhatsApp સેવા ગોઠવાયેલ નથી.';

  @override
  String get pdfEmailFailed =>
      'WhatsApp પર અહેવાલ મોકલી શકાયો નથી. પછીથી ફરી પ્રયાસ કરો.';

  @override
  String get prescriptionTitle => 'ઉપચારની વિગતો';

  @override
  String get prescriptionDefaultTitle => 'ઉપચારનો ઉપાય';

  @override
  String get prescriptionDefaultDosage => 'સામાન્ય માત્રા';

  @override
  String get prescriptionDefaultAction => 'નિયત પગલું';

  @override
  String get prescriptionDefaultAdvisory => 'લેબલ પરની સૂચનાઓ અનુસરો.';

  @override
  String prescriptionCropCategory(Object crop, Object category) {
    return 'પાક: $crop  •  વર્ગ: $category';
  }

  @override
  String get prescriptionDosageTitle => 'નિયત માત્રા અને ઉપયોગ';

  @override
  String get prescriptionAdvisoryTitle => 'ખેતર માટેની ખેતી સલાહ';

  @override
  String get prescriptionRationaleTitle => 'કારણ';

  @override
  String get prescriptionPrecaution =>
      'ખેતી નિષ્ણાતની સાવચેતી: ઉપયોગ કરતી વખતે રક્ષણાત્મક માસ્ક પહેરો. પાંદડાં દાઝે નહીં તે માટે વહેલી સવારે (6:00–9:00) અથવા મોડી બપોરે છંટકાવ કરો.';

  @override
  String get prescriptionGypsumCompost => 'કૃષિ જિપ્સમ / સજીવ બાયો-કમ્પોસ્ટ';

  @override
  String get prescriptionGypsumAcidifyingCompost =>
      'કૃષિ જિપ્સમ / એસિડિક સજીવ કમ્પોસ્ટ';

  @override
  String prescriptionBroadcastIncorporation(Object amount) {
    return '$amount કિગ્રા/હેક્ટર છાંટીને જમીનમાં ભેળવો';
  }

  @override
  String prescriptionBroadcastFlush(Object amount) {
    return '$amount કિગ્રા/હેક્ટર છાંટીને વધુ પિયતથી ક્ષારો ધુઓ';
  }

  @override
  String get prescriptionCounterbalanceIons =>
      'વાવણી પહેલાં જમીનમાં આયનિક અસંતુલન દૂર કરો.';

  @override
  String get prescriptionLeachSalts =>
      'ખનિજ ખાતર આપતાં પહેલાં દ્રાવ્ય ક્ષારોને પાણીથી ધુઓ.';

  @override
  String get prescriptionSuboptimalSoil =>
      'સેન્સરના માપ જમીનની સ્થિતિ આદર્શ ન હોવાનું દર્શાવે છે.';

  @override
  String get prescriptionSalinityBarrier =>
      'ક્ષારતાનો અવરોધ મૂળ દ્વારા શોષણ અટકાવે છે.';

  @override
  String get prescriptionNoFertilizer => 'ખાતર નહીં';

  @override
  String get prescriptionStopFertilizerIrrigate =>
      'ખાતર આપવાનું બંધ કરો અને પિયત આપો';

  @override
  String get cropLibraryTitle => 'પાકના રોગોની લાઇબ્રેરી';

  @override
  String get cropOptimalPh => 'યોગ્ય pH';

  @override
  String get cropOptimalEc => 'યોગ્ય EC';

  @override
  String get cropRecognizedConditions => 'ઓળખાયેલા રોગ અને સ્થિતિ:';

  @override
  String get cropDescriptionGuava =>
      'મૂલ્યવાન ફળપાક; તેમાં કાટ, ફૂગનો ચેપ, એન્થ્રેકનોઝ, શેવાળના પાનના ડાઘ અને પોષક તત્ત્વોની ઊણપ થઈ શકે છે.';

  @override
  String get cropDescriptionPapaya =>
      'ઝડપથી વધતો ઉષ્ણકટિબંધીય ફળપાક; તેમાં સર્કોસ્પોરા અને એન્થ્રેકનોઝ, બેક્ટેરિયલ પાનના ડાઘ, કાળા ડાઘ, પાન વળવું, મોઝેક અને પોષક તત્ત્વોની ઊણપ થઈ શકે છે.';

  @override
  String get cropDescriptionBrinjal =>
      'વ્યાપક રીતે ઉગાડાતો શાકભાજી પાક; તેમાં પાનના ડાઘ, પાન વળવું, નાના પાન, મોઝેક, સુકારો, જીવાતનું નુકસાન અને પોષક તત્ત્વોની ઊણપ થઈ શકે છે.';

  @override
  String get cropDescriptionCastor =>
      'મહત્ત્વનો તેલીબિયાંનો પાક; તેમાં સુકારો, અલ્ટરનેરિયા અને બેક્ટેરિયલ પાનનો સુકારો, સર્કોસ્પોરાના ડાઘ, જીવાત અને પોટૅશિયમની ઊણપ થઈ શકે છે.';

  @override
  String get cropDescriptionCumin =>
      'મૂલ્યવાન મસાલાનો પાક; તેમાં સુકારો, ભૂકી છારો, અલ્ટરનેરિયા અને જીવાતનું નુકસાન થઈ શકે છે.';

  @override
  String get languageChooseTitle => 'ભાષા પસંદ કરો';

  @override
  String get languagePreferred => 'પસંદગીની ભાષા પસંદ કરો';

  @override
  String get languageDescription =>
      'AgriAI અંગ્રેજી, હિન્દી અને ગુજરાતીમાં પાક નિદાન અહેવાલ અને સલાહ આપે છે.';

  @override
  String get languageEnglishSubtitle => 'આંતરરાષ્ટ્રીય મૂળભૂત ભાષા';

  @override
  String get languageHindiSubtitle => 'હિન્દીમાં સંપૂર્ણ ખેતી માર્ગદર્શન';

  @override
  String get languageGujaratiSubtitle => 'ખેડૂતમૈત્રી ગુજરાતી માર્ગદર્શન';

  @override
  String get languageConfirm => 'ખાતરી કરો અને આગળ વધો';

  @override
  String get settingsTestSuccess => 'AgriAI બેકએન્ડ સર્વર સાથે જોડાણ સફળ થયું!';

  @override
  String settingsTestFailed(Object url) {
    return 'જોડાણ નિષ્ફળ. સર્વર ચાલુ છે કે નહીં તપાસો: $url';
  }

  @override
  String get settingsTestInsecure =>
      'HTTP પર લૉગ ઇન ફક્ત સ્થાનિક/ખાનગી હોસ્ટ માટે મંજૂર છે. જાહેર સર્વર માટે HTTPS વાપરો.';

  @override
  String get settingsBackendConfig => 'બેકએન્ડ સર્વર ગોઠવણી';

  @override
  String get settingsQuickPresets => 'ઝડપી વિકલ્પો:';

  @override
  String get settingsTestingLink => 'જોડાણ તપાસી રહ્યું છે…';

  @override
  String get settingsSaveTest => 'સાચવો અને જોડાણ તપાસો';

  @override
  String get settingsDarkModeHint =>
      'ખેતરના સીધા સૂર્યપ્રકાશમાં વાંચનક્ષમતા સુધારો';

  @override
  String get settingsVersion => 'AgriAI એપ્લિકેશન આવૃત્તિ';

  @override
  String get settingsVersionDescription =>
      'v1.0.0 (EfficientNetB0 + XGBoost સંકલિત)';

  @override
  String get helpTitle => 'ખેતી અને AI માર્ગદર્શિકા';

  @override
  String get helpMultimodalEngine => 'સંકલિત AI નિર્ણય એન્જિન';

  @override
  String get helpEngineDescription =>
      'AgriAI પાંદડાની છબી ઓળખને જમીનની ફળદ્રુપતા વિશ્લેષણ સાથે જોડે છે. ભલામણો પહેલાં નિયમો ખેતીની યોગ્યતા તપાસે છે.';

  @override
  String get helpLeafPhoto => 'પાંદડાનો ફોટો લેવાની રીત';

  @override
  String get helpLeafTip1 =>
      'ઝગમગાટ અને ઘેરા પડછાયા ટાળવા તેજસ્વી પરંતુ પરોક્ષ પ્રકાશમાં ફોટો લો.';

  @override
  String get helpLeafTip2 => 'પાંદડાના મુખ્ય રોગગ્રસ્ત ભાગને છબીની વચ્ચે રાખો.';

  @override
  String get helpLeafTip3 =>
      'કયા પાંદડાના ભાગે પરિણામને અસર કરી તે Grad-CAM હીટમેપથી જુઓ.';

  @override
  String get helpSoilSampling => 'જમીનના નમૂના અને સેન્સર નિયમો';

  @override
  String get helpSoilTip1 =>
      'મૂળ વિસ્તારમાં ઝિગઝૅગ રીતે 15–20 સે.મી. ઊંડાઈએથી 5–10 નમૂના લો.';

  @override
  String get helpSoilTip2 =>
      'પ્રયોગશાળા અથવા પ્રોબ પરીક્ષણ પહેલાં નમૂનાને હવામાં સૂકવી ચાળી લો.';

  @override
  String get helpSoilTip3 => 'પોષકતત્ત્વોની અછત શોધવા SHAP યોગદાન તપાસો.';

  @override
  String get helpSalinityHazard => 'ખારાશ અને ક્ષારિયત અંગે ચેતવણી';

  @override
  String get helpSalinityDescription =>
      'વધુ વિદ્યુતવાહકતા અથવા pH પાણી અને પોષકતત્ત્વોનું શોષણ ઘટાડે છે. સુધારક વાપરતાં પહેલાં સ્થાનિક ખેતી નિષ્ણાતની સલાહ લો.';

  @override
  String get helpSupportedCrops => 'સમર્થિત પાક અને રોગ';

  @override
  String get diseaseResultTitleScreen => 'પાંદડાનું વિઝન નિદાન';

  @override
  String get diseaseVisionTitle => 'પાંદડાના રોગનું વિઝન';

  @override
  String get diseaseSelectPhotoFirst =>
      'પહેલાં પાંદડાનો ફોટો પસંદ કરો અથવા લો.';

  @override
  String get integratedResultTitle => 'સંકલિત મલ્ટીમોડલ સલાહ';

  @override
  String resultRecordTitle(Object sampleId) {
    return 'નોંધ: $sampleId';
  }

  @override
  String resultRiskLabel(Object risk) {
    return '$risk જોખમ';
  }

  @override
  String resultFeatureValue(Object feature, Object value) {
    return '$feature (મૂલ્ય: $value)';
  }

  @override
  String get imageAddPrompt => 'પાકના પાંદડાનો ફોટો ઉમેરો';

  @override
  String get imagePhotoInstructions =>
      'એક અસરગ્રસ્ત પાંદડાનો સ્પષ્ટ અને પૂરતા પ્રકાશવાળો ફોટો લો. ધૂંધળાપો અને પડછાયાથી બચો.';

  @override
  String get imageCropTitleOptional => 'ફોટો ક્રોપ કરો (વૈકલ્પિક)';

  @override
  String get imageCropOptionalHint =>
      'સૂચવેલો ક્રોપ તૈયાર છે. ફ્રેમ પાંદડાની આસપાસ ગોઠવો અથવા આખો ફોટો વાપરો.';

  @override
  String get imageUseFullImage => 'આખો ફોટો વાપરો';

  @override
  String get imageSkipCrop => 'ક્રોપ છોડો';

  @override
  String get imageCropAndSave => 'ક્રોપ કરો અને સાચવો';

  @override
  String prescriptionTargetDosage(Object target, Object dosage) {
    return 'લક્ષ્ય: $target\nમાત્રા: $dosage';
  }

  @override
  String get displaySoilAmendment => 'જમીન સુધારક';

  @override
  String get displayNoChemical => 'રાસાયણિક ખાતર નહીં';

  @override
  String get displaySupplement => 'પોષકતત્ત્વ પૂરક';

  @override
  String get displayImmediateApplication => 'તાત્કાલિક ઉપયોગ';

  @override
  String get displayStandardUrgency => 'સામાન્ય';

  @override
  String get integratedPlantProtectionTitle =>
      'પાક રક્ષણ અને જૈવિક નિયંત્રણ માટેના ઉપાય';

  @override
  String integratedWarningCropMismatch(Object crop, Object disease) {
    return 'પાક મેળ ખાતો નથી: પસંદ કરેલ $crop, જ્યારે છબીમાં $disease દેખાય છે. ભલામણ ખોટી હોઈ શકે.';
  }

  @override
  String integratedWarningLowConfidence(Object confidence) {
    return 'પાંદડાની ઓળખમાં વિશ્વાસ ઓછો છે ($confidence%). કુદરતી પ્રકાશમાં સ્પષ્ટ ફોટો લો.';
  }

  @override
  String get integratedWarningUnpaired =>
      'પાંદડાનો ફોટો અને જમીન પરીક્ષણ જુદા ખેતરના હોઈ શકે છે; સંયુક્ત ભલામણની પુષ્ટિ નથી.';

  @override
  String integratedWarningSalinity(Object ec, Object ph) {
    return 'ખારાશ અથવા ક્ષારિયતા વધુ છે (EC $ec µS/cm, pH $ph). રાસાયણિક ખાતર રોકો અને સ્થાનિક ખેતી સલાહ લો.';
  }

  @override
  String integratedWarningSoilModelLimit(Object features) {
    return 'જમીનનાં માપ મોડેલની મર્યાદાની બહાર છે: $features. પરિણામ અનિશ્ચિત છે; જમીન પ્રયોગશાળામાં ચકાસાવો.';
  }

  @override
  String integratedSummaryOptimal(Object crop) {
    return '$cropનાં પાંદડાં તંદુરસ્ત અને જમીન સંતુલિત છે. સામાન્ય પાક સંભાળ અને સિંચાઈ ચાલુ રાખો.';
  }

  @override
  String integratedSummaryBiotic(Object disease) {
    return 'પાંદડામાં રોગકારક ઓળખાયો ($disease). જમીનનાં પોષકતત્ત્વો સ્થિર છે. નિશાનિત પાક રક્ષણ કરો; વધારાનું ખાતર ન આપો.';
  }

  @override
  String integratedSummarySoilDeficit(Object crop) {
    return '$cropમાં પોષકતત્ત્વોની ઊણપ છે. નિયત જમીન સુધારક વાપરો.';
  }

  @override
  String integratedSummaryCompleted(Object crop) {
    return '$cropનું સંકલિત મૂલ્યાંકન પૂર્ણ થયું. પાક રક્ષણ અને જમીન આરોગ્યની સલાહ જુઓ.';
  }

  @override
  String get displayPositiveImpact => 'તંદુરસ્ત વર્ગીકરણને ટેકો આપે છે';

  @override
  String get displayNegativeImpact => 'તંદુરસ્ત વર્ગીકરણ ઘટાડે છે';

  @override
  String get commonFarmer => 'ખેડૂત';

  @override
  String get displayRiskLow => 'ઓછું';

  @override
  String get displayRiskModerate => 'મધ્યમ';

  @override
  String get displayRiskHigh => 'ઊંચું';

  @override
  String get displayRiskSevere => 'ગંભીર';

  @override
  String get displayDiseaseHealthy => 'તંદુરસ્ત';

  @override
  String get displayDiseaseEarlyLeafSpot => 'પ્રારંભિક પાંદડાંના ડાઘ';

  @override
  String get displayDiseaseWilt => 'ચીમળાનો રોગ';

  @override
  String get displayDiseaseLeafCurl => 'પાંદડાં વળવાનો રોગ';

  @override
  String get displayDiseaseLittleLeaf => 'નાનાં પાંદડાંનો રોગ';

  @override
  String get displayDiseaseMagnesiumDeficiency => 'મૅગ્નેશિયમની ઊણપ';

  @override
  String get displayDiseaseMosaic => 'મોઝેક રોગ';

  @override
  String get displayDiseaseNitrogenDeficiency => 'નાઇટ્રોજનની ઊણપ';

  @override
  String get displayDiseasePestDamage => 'જીવાતથી નુકસાન';

  @override
  String get displayDiseasePotassiumDeficiency => 'પોટૅશિયમની ઊણપ';

  @override
  String get displayDiseaseAlternariaBlight => 'અલ્ટરનેરિયા પાનનો સુકારો';

  @override
  String get displayDiseaseBacterialBlight => 'બેક્ટેરિયલ પાનનો સુકારો';

  @override
  String get displayDiseaseCercosporaSpot => 'સર્કોસ્પોરા પાનના ડાઘ';

  @override
  String get displayDiseaseInsectInfection => 'જીવાતનો ઉપદ્રવ';

  @override
  String get displayDiseasePowderyMildew => 'ભૂકી છારો';

  @override
  String get displayDiseaseAlgalSpot => 'શેવાળના પાનના ડાઘ';

  @override
  String get displayDiseaseAnthracnose => 'એન્થ્રેકનોઝ';

  @override
  String get displayDiseaseFungalInfection => 'ફૂગનો ચેપ';

  @override
  String get displayDiseasePhosphorusDeficiency => 'ફૉસ્ફરસની ઊણપ';

  @override
  String get displayDiseaseBacterialSpot => 'બેક્ટેરિયલ પાનના ડાઘ';

  @override
  String get displayDiseaseBlackSpot => 'કાળા ડાઘનો રોગ';

  @override
  String get displayDiseaseRust => 'કાટનો રોગ';

  @override
  String get displayDiseaseAnthracnoseCercospora => 'એન્થ્રેકનોઝ / સર્કોસ્પોરા';

  @override
  String get displayCopperOxychloride => 'કોપર ઑક્સીક્લોરાઇડ';

  @override
  String get displayProtectionBroadSpectrumCopper =>
      'માન્ય વ્યાપક-અસરકારક જૈવ-ફૂગનાશક / કોપર ઑક્સીક્લોરાઇડ';

  @override
  String get displayProtectionBiofungicideCopper =>
      'માન્ય જૈવ-ફૂગનાશક / કોપર ઑક્સીક્લોરાઇડ';

  @override
  String displayProtectionDosagePerLiter(Object amount) {
    return '$amount gm/L પાણી';
  }

  @override
  String displayProtectionDosageFoliar(Object amount) {
    return '$amount gm/L પાણીમાં પાન પર છંટકાવ';
  }

  @override
  String get displayProtectionIsolateAndSpray =>
      'ચેપગ્રસ્ત પાંદડાંને અલગ કરો અને વહેલી સવારે અથવા મોડી સાંજે છંટકાવ કરો.';

  @override
  String reportSummaryTitle(Object sampleId) {
    return 'રિપોર્ટ સારાંશ: $sampleId';
  }

  @override
  String get reportShareSuccess =>
      'રિપોર્ટ સારાંશ અને લિંક ક્લિપબોર્ડ પર કૉપિ થઈ ગઈ.';

  @override
  String reportSavedSuccess(Object path) {
    return 'PDF સાચવ્યો: $path';
  }

  @override
  String reportDownloadFailed(Object error) {
    return 'PDF ડાઉનલોડ નિષ્ફળ: $error';
  }

  @override
  String reportSavedTo(Object path) {
    return 'અહીં સાચવેલ: $path';
  }

  @override
  String get profilePersonalDetails => 'વ્યક્તિગત વિગતો';

  @override
  String get profileFarmDetails => 'ખેતરની વિગતો';

  @override
  String get soilDeficientPreset => 'પોષક તત્વોની ઊણપ';

  @override
  String get soilQuickFillLabel => 'ઝડપી ભરો (જો ચોક્કસ દશાંશ ન હોય):';

  @override
  String get soilLevelLow => 'ઓછું';

  @override
  String get soilLevelMedium => 'મધ્યમ (આદર્શ)';

  @override
  String get soilLevelHigh => 'વધુ';

  @override
  String get soilAdvancedReadings => 'સૂક્ષ્મ પોષક તત્ત્વો';

  @override
  String soilReadingsProgress(int count) {
    return '10માંથી $count માપ દાખલ કર્યા';
  }

  @override
  String get soilPhRangeError => 'pH 0 થી 14 વચ્ચે દાખલ કરો.';

  @override
  String get soilNonNegativeError => 'શૂન્ય અથવા સકારાત્મક મૂલ્ય દાખલ કરો.';

  @override
  String get soilClearInputs => 'માટીનાં બધા માપ સાફ કરો';

  @override
  String integratedProgressStep(Object current, Object total) {
    return 'પગલું $current / $total';
  }

  @override
  String get integratedSalinePreset => 'ખારું / ઊંચું EC';

  @override
  String integratedIdealRange(Object range) {
    return 'આદર્શ: $range';
  }

  @override
  String get historyRenameTooltip => 'પરીક્ષણનું નામ બદલો';

  @override
  String get historyRenameTitle => 'પરીક્ષણ રેકોર્ડનું નામ બદલો';

  @override
  String get historyRenameHint => 'દા.ત. ઉત્તર પ્લોટ જામફળ પાન / પ્લોટ 2 માટી';

  @override
  String get resultListenReport => 'રિપોર્ટ સાંભળો';

  @override
  String get resultStopAudio => 'ઑડિઓ બંધ કરો';

  @override
  String get resultListenDiagnosis => 'નિદાન સાંભળો';

  @override
  String get soilWhatReportMeans => 'તમારા માટી રિપોર્ટનો અર્થ';

  @override
  String get soilTechnicalDetails => 'ટેકનિકલ / વૈજ્ઞાનિક વિગતો (SHAP)';

  @override
  String get imageCrop => 'ક્રોપ કરો';

  @override
  String get farmPlannerTitle => 'ખેડૂત આયોજન';

  @override
  String get farmPlannerSubtitle =>
      'તમારા ખેતર માટે સ્થાનિક હવામાન, પાક કેલેન્ડર અને જીવાત માર્ગદર્શન.';

  @override
  String get farmPlannerOpen => 'આયોજન ખોલો';

  @override
  String get farmPlannerLoading => 'તમારું આયોજન તૈયાર થઈ રહ્યું છે…';

  @override
  String get farmPlannerLoadError =>
      'ખેતરનો પ્લાન લોડ થઈ શક્યો નથી. ઇન્ટરનેટ તપાસીને ફરી પ્રયાસ કરો.';

  @override
  String get farmPlannerRetry => 'ફરી પ્રયાસ કરો';

  @override
  String get farmPlannerWeatherTitle => 'સ્થાનિક હવામાન ચેતવણી';

  @override
  String get farmPlannerWeatherUnavailableTitle => 'હવામાન આગાહી ઉપલબ્ધ નથી';

  @override
  String get farmPlannerWeatherUnavailableBody =>
      'થોડી વાર પછી ફરી પ્રયાસ કરો. પાક કેલેન્ડર અને જીવાત માર્ગદર્શન ઉપલબ્ધ છે.';

  @override
  String get farmPlannerWeatherNoLocation =>
      'સ્થાનિક હવામાન માટે પ્રોફાઇલમાં ગામ અથવા શહેર અને જિલ્લો ઉમેરો.';

  @override
  String get farmPlannerWeatherNotFound =>
      'સાચવેલું સ્થાન મળ્યું નથી. પ્રોફાઇલમાં ગામ, જિલ્લો અને રાજ્ય તપાસો.';

  @override
  String get farmPlannerWeatherPrivacyNotice =>
      'આગાહી માટે અંદાજિત સ્થાન (લગભગ 1 કિમી) AgriAI અને Open-Meteo ને મોકલવામાં આવે છે.';

  @override
  String get farmPlannerWeatherSource =>
      'હવામાન માહિતી: Open-Meteo.com · CC BY 4.0';

  @override
  String get farmPlannerWeatherUpdated => 'અપડેટ';

  @override
  String get farmPlannerSavedDataNotice =>
      'સાચવેલી ખેતીની વિગતો દેખાઈ રહી છે. નવી માહિતી માટે રિફ્રેશ દબાવો.';

  @override
  String get farmPlannerWeatherNow => 'હાલની સ્થિતિ';

  @override
  String get farmPlannerWeatherOutlook => 'આગામી 3 દિવસ';

  @override
  String get farmPlannerWeatherHigh => 'મહત્તમ';

  @override
  String get farmPlannerWeatherLow => 'લઘુત્તમ';

  @override
  String get farmPlannerWeatherRain => 'વરસાદ';

  @override
  String get farmPlannerWeatherWind => 'પવન';

  @override
  String get farmPlannerWeatherHumidity => 'ભેજ';

  @override
  String get farmPlannerWeatherFeelsLike => 'અનુભવાતું તાપમાન';

  @override
  String get farmPlannerCopySource => 'સ્ત્રોતની લિંક કૉપી કરો';

  @override
  String get farmPlannerSourceCopied => 'સ્ત્રોતની લિંક કૉપી થઈ';

  @override
  String get farmPlannerLocation => 'સાચવેલું ખેતરનું સ્થાન';

  @override
  String get farmPlannerCalendarTitle => 'પાક કેલેન્ડર';

  @override
  String get farmPlannerSeasonNote =>
      'ઋતુનો સમય જિલ્લો, જાત અને વરસાદ પ્રમાણે બદલાય છે. મહત્વની તારીખો સ્થાનિક રીતે તપાસો.';

  @override
  String get farmPlannerCurrentMonth => 'આ મહિને';

  @override
  String get farmPlannerPestTitle => 'જીવાત અને રોગની તપાસ';

  @override
  String get farmPlannerWeeklyCheck => 'સાપ્તાહિક ખેતર તપાસ';

  @override
  String get farmPlannerSigns => 'ધ્યાનમાં રાખવાના લક્ષણો';

  @override
  String get farmPlannerWhatToDo => 'આગળનાં ઉપયોગી પગલાં';

  @override
  String get farmPlannerSources => 'માર્ગદર્શનના સ્ત્રોત';

  @override
  String get farmPlannerSelectCrop => 'સાચવેલો પાક પસંદ કરો';

  @override
  String get farmPlannerLatestDiagnosis => 'આ પાકનું તાજેતરનું નિદાન';

  @override
  String get farmPlannerNoCrop =>
      'આ આયોજનને તમારા માટે યોગ્ય બનાવવા પ્રોફાઇલમાં સમર્થિત પાક ઉમેરો.';

  @override
  String get locationAccessTitle => 'તમારા ખેતરનું સ્થાન વાપરો';

  @override
  String get locationAccessMessage =>
      'સ્થાનિક હવામાન, પાક કેલેન્ડર અને જીવાત માર્ગદર્શન બતાવવા AgriAI ને એપ વાપરતી વખતે સ્થાનની પરવાનગી જોઈએ છે. અંદાજિત સ્થાન (લગભગ 1 કિમી) આગાહી માટે AgriAI અને Open-Meteo ને મોકલાશે. તે ખેડૂત પ્રોફાઇલમાં સાચવાશે નહીં. તમે રદ કરો અથવા પરવાનગી ન આપો તો આયોજનની વિગતો લોડ નહીં થાય.';

  @override
  String get locationPermissionTitle => 'સ્થાનની પરવાનગી જરૂરી છે';

  @override
  String get locationPermissionMessage =>
      'સ્થાનિક આયોજન લોડ કરવા AgriAI વાપરતી વખતે સ્થાનની પરવાનગી આપો. આ સુવિધા ફરી ખોલો ત્યારે ફરી પ્રયાસ કરી શકો છો.';

  @override
  String get locationPermissionSettingsTitle =>
      'સેટિંગ્સમાં સ્થાનની પરવાનગી આપો';

  @override
  String get locationPermissionSettingsMessage =>
      'સ્થાનની પરવાનગી અગાઉ અવરોધી હતી. AgriAI એપ સેટિંગ્સ ખોલો, એપ વાપરતી વખતે સ્થાનની પરવાનગી આપો અને પાછા આવી ફરી પ્રયાસ કરો.';

  @override
  String get locationServicesTitle => 'ડિવાઇસનું સ્થાન ચાલુ કરો';

  @override
  String get locationServicesMessage =>
      'ડિવાઇસનું સ્થાન બંધ છે. સ્થાનિક આયોજનની વિગતો લોડ કરવા તેને ચાલુ કરો. તમે રદ કરો તો AgriAI વિગતો મેળવશે નહીં.';

  @override
  String get locationCancel => 'રદ કરો';

  @override
  String get locationContinue => 'ચાલુ રાખો';

  @override
  String get locationTryAgain => 'ફરી પ્રયાસ કરો';

  @override
  String get locationEnableGps => 'સ્થાન ચાલુ કરો';

  @override
  String get locationOpenSettings => 'એપ સેટિંગ્સ ખોલો';

  @override
  String get farmReminderPermissionTitle =>
      'ખેતરની યાદ અપાવવાની સૂચનાઓ ચાલુ કરો';

  @override
  String get farmReminderPermissionBody =>
      'AgriAI તમને ખેતરની તપાસ, જીવાતની ફરી તપાસ અને સિંચાઈ માટે પસંદ કરેલા સમયે યાદ અપાવી શકે છે. અવાજ અને વાઇબ્રેશન તમારા ફોનની સૂચના સેટિંગ પ્રમાણે રહેશે.';

  @override
  String get farmReminderLater => 'પછીથી';

  @override
  String get farmReminderEnable => 'સૂચનાઓ ચાલુ કરો';

  @override
  String get farmReminderPestCheck => 'જીવાત તપાસ';

  @override
  String get farmReminderIrrigation => 'સિંચાઈ';

  @override
  String get farmReminderCustom => 'બીજું કામ';

  @override
  String get farmReminderFieldCheck => 'ખેતર તપાસ';

  @override
  String get farmReminderAdd => 'યાદ અપાવવાનું ઉમેરો';

  @override
  String get farmReminderEdit => 'યાદ અપાવવાનું બદલો';

  @override
  String get farmReminderTaskTitle => 'યાદ રાખવાનું કામ';

  @override
  String get farmReminderTaskHint => 'ઉદા. પાંદડાં તપાસો';

  @override
  String get farmReminderTitleRequired => 'યાદ અપાવવાનું શીર્ષક લખો';

  @override
  String get farmReminderCategory => 'કામનો પ્રકાર';

  @override
  String get farmReminderCrop => 'પાક (વૈકલ્પિક)';

  @override
  String get farmReminderLocalOnly =>
      'આ ફોનમાં સાચવાય છે. AgriAI બંધ હોય ત્યારે પણ સૂચના આવી શકે છે.';

  @override
  String get farmReminderChooseFuture => 'યાદ અપાવવા માટે આવનારો સમય પસંદ કરો.';

  @override
  String farmReminderNotificationTitle(String crop) {
    return '$crop ખેતરની યાદ અપાવણી';
  }

  @override
  String farmReminderNotificationBody(String task) {
    return 'હવે આ કામ કરવાનો સમય છે: $task';
  }

  @override
  String get farmReminderYourFarm => 'તમારું ખેતર';

  @override
  String get farmReminderSaved => 'યાદ અપાવવાનું સાચવ્યું અને સૂચના ગોઠવી.';

  @override
  String get farmReminderSavedWithoutNotification =>
      'યાદ અપાવવાનું સાચવ્યું. સૂચના મેળવવા સૂચનાઓ ચાલુ કરો.';

  @override
  String get farmReminderOneDayBefore => 'એક દિવસ પહેલાં યાદ કરાવો';

  @override
  String get farmReminderOneDayBeforeHint =>
      'એક દિવસ પહેલાં વધારાની સૂચના મળશે.';

  @override
  String farmReminderDayBeforeBody(String task) {
    return 'આવતીકાલે: $task';
  }

  @override
  String get farmReminderPermissionDenied =>
      'સૂચનાઓ હજી બંધ છે. એપ્લિકેશન સેટિંગ્સમાં AgriAI માટે સૂચનાઓ મંજૂર કરો.';

  @override
  String get farmReminderPermissionFailed =>
      'સૂચનાઓ ચાલુ થઈ શકી નથી. એપ્લિકેશન સેટિંગ્સમાંથી ફરી પ્રયાસ કરો.';

  @override
  String get farmReminderScheduleFailed =>
      'યાદ અપાવવાનું સાચવ્યું, પરંતુ સૂચના ગોઠવી શકાઈ નથી. સૂચના સેટિંગ્સ તપાસીને ફરી પ્રયાસ કરો.';

  @override
  String get farmReminderCalendarTitle => 'ખેતરની યાદ અપાવણીઓ';

  @override
  String get farmReminderNotificationsOn => 'ફોનની સૂચનાઓ ચાલુ છે';

  @override
  String get farmReminderNotificationsOff => 'યાદ અપાવવા સૂચનાઓ ચાલુ કરો';

  @override
  String get farmReminderEmptyTitle => 'આગળનું ખેતર કામ નક્કી કરો';

  @override
  String get farmReminderEmptyBody =>
      'ખેતર તપાસ, જીવાત તપાસ અથવા સિંચાઈ માટે યાદ અપાવવાનું ઉમેરો.';

  @override
  String get farmReminderCompleted => 'પૂર્ણ થયેલાં';

  @override
  String get farmReminderOverdue => 'બાકી';

  @override
  String get farmReminderSnooze => 'કાલે સવારે મૂકો';

  @override
  String get farmReminderDeleteTitle => 'યાદ અપાવવાનું કાઢી નાખવું?';

  @override
  String farmReminderDeleteMessage(String task) {
    return '“$task” અને તેની ગોઠવેલી સૂચના કાઢી નાખવી?';
  }

  @override
  String get farmPlannerLocationUnavailable =>
      'AgriAI સ્થાન મેળવી શક્યું નથી. સ્થાન અને Wi-Fi ચાલુ છે તે તપાસો, પછી ફરી પ્રયાસ કરો.';
}
