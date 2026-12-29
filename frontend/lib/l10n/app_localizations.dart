import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('gu'),
    Locale('hi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'AgriAI Diagnostic'**
  String get appTitle;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get commonMenu;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonMore.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get commonMore;

  /// No description provided for @commonViewReport.
  ///
  /// In en, this message translates to:
  /// **'View Diagnostic PDF Report'**
  String get commonViewReport;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navHome;

  /// No description provided for @navDisease.
  ///
  /// In en, this message translates to:
  /// **'Leaf Vision'**
  String get navDisease;

  /// No description provided for @navIntegrated.
  ///
  /// In en, this message translates to:
  /// **'Integrated Advisory'**
  String get navIntegrated;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat with AgriAI'**
  String get chatTitle;

  /// No description provided for @chatThinking.
  ///
  /// In en, this message translates to:
  /// **'AgriAI is thinking...'**
  String get chatThinking;

  /// No description provided for @chatSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get practical answers about crop health and farm care.'**
  String get chatSubtitle;

  /// No description provided for @chatWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your farming assistant'**
  String get chatWelcomeTitle;

  /// No description provided for @chatWelcomeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello! Welcome to AgriAI Chat. How can I help you today?'**
  String get chatWelcomeGreeting;

  /// No description provided for @chatWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Ask a question in English, Gujarati, or Hindi. Answers are grounded in AgriAI\'s crop and soil knowledge.'**
  String get chatWelcomeBody;

  /// No description provided for @chatTryAsking.
  ///
  /// In en, this message translates to:
  /// **'Try asking'**
  String get chatTryAsking;

  /// No description provided for @chatSuggestionDisease.
  ///
  /// In en, this message translates to:
  /// **'How can I identify a leaf disease?'**
  String get chatSuggestionDisease;

  /// No description provided for @chatSuggestionSoil.
  ///
  /// In en, this message translates to:
  /// **'What should I do about poor soil health?'**
  String get chatSuggestionSoil;

  /// No description provided for @chatSuggestionCropCare.
  ///
  /// In en, this message translates to:
  /// **'How can I improve my crop yield?'**
  String get chatSuggestionCropCare;

  /// No description provided for @chatInputHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about your crop...'**
  String get chatInputHint;

  /// No description provided for @chatNewConversation.
  ///
  /// In en, this message translates to:
  /// **'Start a new chat'**
  String get chatNewConversation;

  /// No description provided for @chatConnectionRequired.
  ///
  /// In en, this message translates to:
  /// **'Connect to the AgriAI server before chatting. Sign in or create an account to continue.'**
  String get chatConnectionRequired;

  /// No description provided for @chatSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get chatSignIn;

  /// No description provided for @chatCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get chatCreateAccount;

  /// No description provided for @chatResponseFailed.
  ///
  /// In en, this message translates to:
  /// **'Message couldn\'t be sent: {details}'**
  String chatResponseFailed(Object details);

  /// No description provided for @chatSources.
  ///
  /// In en, this message translates to:
  /// **'Knowledge sources'**
  String get chatSources;

  /// No description provided for @navNotes.
  ///
  /// In en, this message translates to:
  /// **'Field Notes'**
  String get navNotes;

  /// No description provided for @navMarketPrices.
  ///
  /// In en, this message translates to:
  /// **'Mandi Prices'**
  String get navMarketPrices;

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Field Notes'**
  String get notesTitle;

  /// No description provided for @notesSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync notes'**
  String get notesSyncNow;

  /// No description provided for @notesNew.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get notesNew;

  /// No description provided for @notesSaveAs.
  ///
  /// In en, this message translates to:
  /// **'Save as a note'**
  String get notesSaveAs;

  /// No description provided for @notesSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Note saved on this device.'**
  String get notesSavedToast;

  /// No description provided for @notesSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the note. Please try again.'**
  String get notesSaveFailed;

  /// No description provided for @notesDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get notesDelete;

  /// No description provided for @notesDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'This note and its photos will be removed.'**
  String get notesDeleteConfirm;

  /// No description provided for @notesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep a note from the field'**
  String get notesEmptyTitle;

  /// No description provided for @notesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Speak or write what you noticed, and add a photo when it helps.'**
  String get notesEmptyBody;

  /// No description provided for @notesSynced.
  ///
  /// In en, this message translates to:
  /// **'Notes are synced to your account.'**
  String get notesSynced;

  /// No description provided for @notesSyncPending.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device. Waiting to sync.'**
  String get notesSyncPending;

  /// No description provided for @notesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get notesEdit;

  /// No description provided for @notesTitleField.
  ///
  /// In en, this message translates to:
  /// **'Note title'**
  String get notesTitleField;

  /// No description provided for @notesTitleHint.
  ///
  /// In en, this message translates to:
  /// **'For example, spots on wheat leaves'**
  String get notesTitleHint;

  /// No description provided for @notesTranscriptField.
  ///
  /// In en, this message translates to:
  /// **'What did you notice?'**
  String get notesTranscriptField;

  /// No description provided for @notesTranscriptHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the crop, symptoms, or field conditions.'**
  String get notesTranscriptHint;

  /// No description provided for @notesSpeechUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice typing is unavailable on this device.'**
  String get notesSpeechUnavailable;

  /// No description provided for @notesSpeak.
  ///
  /// In en, this message translates to:
  /// **'Add by speaking'**
  String get notesSpeak;

  /// No description provided for @notesStopSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get notesStopSpeaking;

  /// No description provided for @notesTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get notesTakePhoto;

  /// No description provided for @notesChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get notesChoosePhoto;

  /// No description provided for @notesPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load that photo. Please try again.'**
  String get notesPhotoFailed;

  /// No description provided for @notesPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get notesPhotoTitle;

  /// No description provided for @notesPhotoDownload.
  ///
  /// In en, this message translates to:
  /// **'Save to device'**
  String get notesPhotoDownload;

  /// No description provided for @notesPhotoSaved.
  ///
  /// In en, this message translates to:
  /// **'Image saved to your gallery.'**
  String get notesPhotoSaved;

  /// No description provided for @notesPhotoSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the image. Please try again.'**
  String get notesPhotoSaveFailed;

  /// No description provided for @notesPrivateHint.
  ///
  /// In en, this message translates to:
  /// **'Your notes and photos are visible only to your signed-in account.'**
  String get notesPrivateHint;

  /// No description provided for @marketPricesTitle.
  ///
  /// In en, this message translates to:
  /// **'Mandi Prices'**
  String get marketPricesTitle;

  /// No description provided for @marketPricesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check recent crop prices at markets'**
  String get marketPricesSubtitle;

  /// No description provided for @marketPricesSearch.
  ///
  /// In en, this message translates to:
  /// **'Search crop, market, or district'**
  String get marketPricesSearch;

  /// No description provided for @marketPricesLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading market prices…'**
  String get marketPricesLoading;

  /// No description provided for @marketPricesError.
  ///
  /// In en, this message translates to:
  /// **'Market prices could not be loaded. Check your connection and try again.'**
  String get marketPricesError;

  /// No description provided for @marketPricesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No market prices are available right now.'**
  String get marketPricesEmpty;

  /// No description provided for @marketPricesNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No prices match your search.'**
  String get marketPricesNoMatches;

  /// No description provided for @marketPricesRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh prices'**
  String get marketPricesRefresh;

  /// No description provided for @marketPricesUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get marketPricesUpdated;

  /// No description provided for @marketPricesModal.
  ///
  /// In en, this message translates to:
  /// **'Modal price'**
  String get marketPricesModal;

  /// No description provided for @marketPricesRange.
  ///
  /// In en, this message translates to:
  /// **'Min–max'**
  String get marketPricesRange;

  /// No description provided for @marketPricesDate.
  ///
  /// In en, this message translates to:
  /// **'Price date'**
  String get marketPricesDate;

  /// No description provided for @marketPricesRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get marketPricesRetry;

  /// No description provided for @marketPricesSource.
  ///
  /// In en, this message translates to:
  /// **'Public market prices from Farmer.in'**
  String get marketPricesSource;

  /// No description provided for @soilLabFindButton.
  ///
  /// In en, this message translates to:
  /// **'Find soil lab'**
  String get soilLabFindButton;

  /// No description provided for @soilLabTitle.
  ///
  /// In en, this message translates to:
  /// **'Soil testing laboratories'**
  String get soilLabTitle;

  /// No description provided for @soilLabSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by lab, city, or district'**
  String get soilLabSearchHint;

  /// No description provided for @soilLabAllGujarat.
  ///
  /// In en, this message translates to:
  /// **'All Gujarat'**
  String get soilLabAllGujarat;

  /// No description provided for @soilLabLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the laboratory directory.'**
  String get soilLabLoadFailed;

  /// No description provided for @soilLabNoDistrictMatch.
  ///
  /// In en, this message translates to:
  /// **'No laboratory was found in your saved district. Choose All Gujarat to view more.'**
  String get soilLabNoDistrictMatch;

  /// No description provided for @soilLabNoResults.
  ///
  /// In en, this message translates to:
  /// **'No laboratories match this search.'**
  String get soilLabNoResults;

  /// No description provided for @soilLabVerifyNotice.
  ///
  /// In en, this message translates to:
  /// **'Directory details may change. Please confirm before travelling.'**
  String get soilLabVerifyNotice;

  /// No description provided for @soilLabPincode.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get soilLabPincode;

  /// No description provided for @soilLabPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get soilLabPhone;

  /// No description provided for @soilLabCopyLocation.
  ///
  /// In en, this message translates to:
  /// **'Copy location'**
  String get soilLabCopyLocation;

  /// No description provided for @soilLabLocationCopied.
  ///
  /// In en, this message translates to:
  /// **'Location copied'**
  String get soilLabLocationCopied;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Farmer Profile'**
  String get navProfile;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navHelp.
  ///
  /// In en, this message translates to:
  /// **'Help & Agronomy'**
  String get navHelp;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Precision Leaf Disease Vision'**
  String get onboardingTitle1;

  /// No description provided for @onboardingDesc1.
  ///
  /// In en, this message translates to:
  /// **'State-of-the-art CNN vision diagnosing 40 crop disease classes across Guava, Papaya, Brinjal, Castor, and Cumin with Grad-CAM heatmap explainability.'**
  String get onboardingDesc1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Soil Health & SHAP Analytics'**
  String get onboardingTitle2;

  /// No description provided for @onboardingDesc2.
  ///
  /// In en, this message translates to:
  /// **'XGBoost soil health intelligence evaluating 23 physicochemical and spectral sensor parameters with local SHAP feature attributions.'**
  String get onboardingDesc2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Multimodal Cross-Synthesis'**
  String get onboardingTitle3;

  /// No description provided for @onboardingDesc3.
  ///
  /// In en, this message translates to:
  /// **'Synthesizes vision pathologies and soil deficits using 122 expert agronomic rules to prescribe targeted fertilizers and plant protections.'**
  String get onboardingDesc3;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @langHindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी (Hindi)'**
  String get langHindi;

  /// No description provided for @langGujarati.
  ///
  /// In en, this message translates to:
  /// **'ગુજરાતી (Gujarati)'**
  String get langGujarati;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'AgriAI Farm Portal'**
  String get dashboardTitle;

  /// No description provided for @dashboardViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get dashboardViewAll;

  /// No description provided for @cropGuava.
  ///
  /// In en, this message translates to:
  /// **'Guava (Psidium guajava)'**
  String get cropGuava;

  /// No description provided for @cropPapaya.
  ///
  /// In en, this message translates to:
  /// **'Papaya (Carica papaya)'**
  String get cropPapaya;

  /// No description provided for @cropBrinjal.
  ///
  /// In en, this message translates to:
  /// **'Brinjal (Solanum melongena)'**
  String get cropBrinjal;

  /// No description provided for @cropCastor.
  ///
  /// In en, this message translates to:
  /// **'Castor (Ricinus communis)'**
  String get cropCastor;

  /// No description provided for @cropCumin.
  ///
  /// In en, this message translates to:
  /// **'Cumin (Cuminum cyminum)'**
  String get cropCumin;

  /// No description provided for @diseaseRunInference.
  ///
  /// In en, this message translates to:
  /// **'Check leaf health'**
  String get diseaseRunInference;

  /// No description provided for @soilScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Soil Health & Nutrient Analysis'**
  String get soilScreenTitle;

  /// No description provided for @soilSelectCrop.
  ///
  /// In en, this message translates to:
  /// **'Select Cultivated Crop'**
  String get soilSelectCrop;

  /// No description provided for @soilPh.
  ///
  /// In en, this message translates to:
  /// **'Soil pH'**
  String get soilPh;

  /// No description provided for @soilConductivity.
  ///
  /// In en, this message translates to:
  /// **'Conductivity (µS/cm)'**
  String get soilConductivity;

  /// No description provided for @soilNitrogen.
  ///
  /// In en, this message translates to:
  /// **'Nitrogen (N) kg/ha'**
  String get soilNitrogen;

  /// No description provided for @soilPhosphorus.
  ///
  /// In en, this message translates to:
  /// **'Phosphorus (P) kg/ha'**
  String get soilPhosphorus;

  /// No description provided for @soilPotassium.
  ///
  /// In en, this message translates to:
  /// **'Potassium (K) kg/ha'**
  String get soilPotassium;

  /// No description provided for @soilCopper.
  ///
  /// In en, this message translates to:
  /// **'Copper (Cu) ppm'**
  String get soilCopper;

  /// No description provided for @soilFerrous.
  ///
  /// In en, this message translates to:
  /// **'Ferrous/Iron (Fe) ppm'**
  String get soilFerrous;

  /// No description provided for @soilManganese.
  ///
  /// In en, this message translates to:
  /// **'Manganese (Mn) ppm'**
  String get soilManganese;

  /// No description provided for @soilSulphur.
  ///
  /// In en, this message translates to:
  /// **'Sulphur (S) ppm'**
  String get soilSulphur;

  /// No description provided for @soilZinc.
  ///
  /// In en, this message translates to:
  /// **'Zinc (Zn) ppm'**
  String get soilZinc;

  /// No description provided for @soilLai.
  ///
  /// In en, this message translates to:
  /// **'Leaf Area Index (LAI)'**
  String get soilLai;

  /// No description provided for @soilTii.
  ///
  /// In en, this message translates to:
  /// **'Thermal Infrared Index (TII)'**
  String get soilTii;

  /// No description provided for @soilAri.
  ///
  /// In en, this message translates to:
  /// **'Anthocyanin Reflectance (ARI)'**
  String get soilAri;

  /// No description provided for @soilRbi.
  ///
  /// In en, this message translates to:
  /// **'Red-Blue Index (RBI)'**
  String get soilRbi;

  /// No description provided for @soilCri.
  ///
  /// In en, this message translates to:
  /// **'Carotenoid Reflectance (CRI)'**
  String get soilCri;

  /// No description provided for @soilFai.
  ///
  /// In en, this message translates to:
  /// **'Foliar Absorption Index (FAI)'**
  String get soilFai;

  /// No description provided for @soilMri.
  ///
  /// In en, this message translates to:
  /// **'Moisture Reflectance (MRI)'**
  String get soilMri;

  /// No description provided for @soilHci.
  ///
  /// In en, this message translates to:
  /// **'Humic Composition Index (HCI)'**
  String get soilHci;

  /// No description provided for @soilCnRatio.
  ///
  /// In en, this message translates to:
  /// **'C/N Ratio'**
  String get soilCnRatio;

  /// No description provided for @soilResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Soil Health Prediction'**
  String get soilResultTitle;

  /// No description provided for @soilStatusHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy Soil Condition'**
  String get soilStatusHealthy;

  /// No description provided for @soilStatusUnhealthy.
  ///
  /// In en, this message translates to:
  /// **'Unhealthy Soil Condition'**
  String get soilStatusUnhealthy;

  /// No description provided for @soilStatusInconclusive.
  ///
  /// In en, this message translates to:
  /// **'Inconclusive — lab review needed'**
  String get soilStatusInconclusive;

  /// No description provided for @soilInconclusiveHelp.
  ///
  /// In en, this message translates to:
  /// **'These readings fall outside the model\'s training data: {features}. The model cannot provide a reliable Healthy/Unhealthy result. Please confirm them with a soil laboratory.'**
  String soilInconclusiveHelp(Object features);

  /// No description provided for @soilInconclusiveSpeech.
  ///
  /// In en, this message translates to:
  /// **'Soil report for {crop}. The model cannot give a reliable result for these readings. Please confirm them with a soil laboratory.'**
  String soilInconclusiveSpeech(Object crop);

  /// No description provided for @soilResultSpeechSummary.
  ///
  /// In en, this message translates to:
  /// **'Soil report for {crop}. Overall status is {status}, with {probability} percent health score.'**
  String soilResultSpeechSummary(
    Object crop,
    Object status,
    Object probability,
  );

  /// No description provided for @soilInsightFeatureValue.
  ///
  /// In en, this message translates to:
  /// **'{feature}: {value} {unit}'**
  String soilInsightFeatureValue(Object feature, Object value, Object unit);

  /// No description provided for @soilBadgeHigh.
  ///
  /// In en, this message translates to:
  /// **'High ⚠'**
  String get soilBadgeHigh;

  /// No description provided for @soilBadgeLow.
  ///
  /// In en, this message translates to:
  /// **'Low ⬇'**
  String get soilBadgeLow;

  /// No description provided for @soilBadgeOptimal.
  ///
  /// In en, this message translates to:
  /// **'Optimal ✓'**
  String get soilBadgeOptimal;

  /// No description provided for @soilBadgeAcidicLow.
  ///
  /// In en, this message translates to:
  /// **'Acidic (Low) ⬇'**
  String get soilBadgeAcidicLow;

  /// No description provided for @soilBadgeAlkalineHigh.
  ///
  /// In en, this message translates to:
  /// **'Alkaline (High) ⚠'**
  String get soilBadgeAlkalineHigh;

  /// No description provided for @soilBadgeCheck.
  ///
  /// In en, this message translates to:
  /// **'Check ⚠'**
  String get soilBadgeCheck;

  /// No description provided for @soilAdviceEcHigh.
  ///
  /// In en, this message translates to:
  /// **'High salt blocks nutrient uptake — flush with clean water or apply gypsum.'**
  String get soilAdviceEcHigh;

  /// No description provided for @soilAdviceEcLow.
  ///
  /// In en, this message translates to:
  /// **'Very low dissolved salts — apply balanced organic compost or NPK.'**
  String get soilAdviceEcLow;

  /// No description provided for @soilAdviceEcOptimal.
  ///
  /// In en, this message translates to:
  /// **'Salt level is safe for healthy root growth.'**
  String get soilAdviceEcOptimal;

  /// No description provided for @soilAdvicePhLow.
  ///
  /// In en, this message translates to:
  /// **'Soil is acidic — apply agricultural lime to balance pH.'**
  String get soilAdvicePhLow;

  /// No description provided for @soilAdvicePhHigh.
  ///
  /// In en, this message translates to:
  /// **'Soil is alkaline — apply gypsum or organic manure.'**
  String get soilAdvicePhHigh;

  /// No description provided for @soilAdvicePhOptimal.
  ///
  /// In en, this message translates to:
  /// **'pH is in the ideal range for nutrient absorption.'**
  String get soilAdvicePhOptimal;

  /// No description provided for @soilAdviceNitrogenLow.
  ///
  /// In en, this message translates to:
  /// **'Low nitrogen — apply urea or nitrogen-rich organic compost.'**
  String get soilAdviceNitrogenLow;

  /// No description provided for @soilAdviceNitrogenHigh.
  ///
  /// In en, this message translates to:
  /// **'Excess nitrogen — reduce urea to avoid leafy overgrowth.'**
  String get soilAdviceNitrogenHigh;

  /// No description provided for @soilAdviceNitrogenOptimal.
  ///
  /// In en, this message translates to:
  /// **'Nitrogen level supports healthy vegetative growth.'**
  String get soilAdviceNitrogenOptimal;

  /// No description provided for @soilAdvicePhosphorusLow.
  ///
  /// In en, this message translates to:
  /// **'Low phosphorus — apply DAP or SSP near the root zone.'**
  String get soilAdvicePhosphorusLow;

  /// No description provided for @soilAdvicePhosphorusOptimal.
  ///
  /// In en, this message translates to:
  /// **'Phosphorus is sufficient for strong root development.'**
  String get soilAdvicePhosphorusOptimal;

  /// No description provided for @soilAdvicePotassiumLow.
  ///
  /// In en, this message translates to:
  /// **'Low potassium — apply MOP/SOP to improve fruit quality and disease resistance.'**
  String get soilAdvicePotassiumLow;

  /// No description provided for @soilAdvicePotassiumOptimal.
  ///
  /// In en, this message translates to:
  /// **'Potassium supports water balance and crop resilience.'**
  String get soilAdvicePotassiumOptimal;

  /// No description provided for @soilAdviceSulphurLow.
  ///
  /// In en, this message translates to:
  /// **'Low sulphur — apply elemental sulphur or gypsum.'**
  String get soilAdviceSulphurLow;

  /// No description provided for @soilAdviceSulphurOptimal.
  ///
  /// In en, this message translates to:
  /// **'Sulphur level is adequate for protein and oil synthesis.'**
  String get soilAdviceSulphurOptimal;

  /// No description provided for @soilAdviceZincLow.
  ///
  /// In en, this message translates to:
  /// **'Zinc deficiency — apply zinc sulphate (ZnSO4) soil or foliar spray.'**
  String get soilAdviceZincLow;

  /// No description provided for @soilAdviceZincOptimal.
  ///
  /// In en, this message translates to:
  /// **'Zinc is in the healthy range.'**
  String get soilAdviceZincOptimal;

  /// No description provided for @soilAdviceIronLow.
  ///
  /// In en, this message translates to:
  /// **'Iron deficiency — apply ferrous sulphate (FeSO4) with organic matter.'**
  String get soilAdviceIronLow;

  /// No description provided for @soilAdviceIronOptimal.
  ///
  /// In en, this message translates to:
  /// **'Iron level is sufficient for chlorophyll production.'**
  String get soilAdviceIronOptimal;

  /// No description provided for @soilAdviceGenericOptimal.
  ///
  /// In en, this message translates to:
  /// **'Within acceptable range.'**
  String get soilAdviceGenericOptimal;

  /// No description provided for @soilAdviceGenericCheck.
  ///
  /// In en, this message translates to:
  /// **'Consider soil amendment for this parameter.'**
  String get soilAdviceGenericCheck;

  /// No description provided for @integratedScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Multimodal Decision Advisory'**
  String get integratedScreenTitle;

  /// No description provided for @integratedSummary.
  ///
  /// In en, this message translates to:
  /// **'Agronomic Synthesis Narrative'**
  String get integratedSummary;

  /// No description provided for @integratedAdvisory.
  ///
  /// In en, this message translates to:
  /// **'Farmer Field Advisory'**
  String get integratedAdvisory;

  /// No description provided for @historyScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnostic Archives'**
  String get historyScreenTitle;

  /// No description provided for @historyAllCrops.
  ///
  /// In en, this message translates to:
  /// **'All Crops'**
  String get historyAllCrops;

  /// No description provided for @profileScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Farmer Profile & Plot Info'**
  String get profileScreenTitle;

  /// No description provided for @profileFarmerName.
  ///
  /// In en, this message translates to:
  /// **'Farmer Name'**
  String get profileFarmerName;

  /// No description provided for @profileFarmLocation.
  ///
  /// In en, this message translates to:
  /// **'Farm Location / Village'**
  String get profileFarmLocation;

  /// No description provided for @profileTotalArea.
  ///
  /// In en, this message translates to:
  /// **'Total Acreage (Acres)'**
  String get profileTotalArea;

  /// No description provided for @profileSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileSaveSuccess;

  /// No description provided for @profileMyReports.
  ///
  /// In en, this message translates to:
  /// **'My Reports'**
  String get profileMyReports;

  /// No description provided for @profileMyReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View and download your diagnostic PDFs'**
  String get profileMyReportsSubtitle;

  /// No description provided for @profileReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Diagnostic Reports'**
  String get profileReportsTitle;

  /// No description provided for @profileReportsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No downloadable reports yet. Run an integrated soil and image diagnosis to create one.'**
  String get profileReportsEmpty;

  /// No description provided for @profileReportsLoginRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in with an online farmer account to view your personal reports.'**
  String get profileReportsLoginRequired;

  /// No description provided for @profileReportsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your reports. Check your connection and try again.'**
  String get profileReportsError;

  /// No description provided for @settingsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'System Settings & Connection'**
  String get settingsScreenTitle;

  /// No description provided for @settingsApiUrl.
  ///
  /// In en, this message translates to:
  /// **'Backend Server Base URL'**
  String get settingsApiUrl;

  /// No description provided for @settingsApiHint.
  ///
  /// In en, this message translates to:
  /// **'Android emulator: http://10.0.2.2:8000/api; phone on same Wi-Fi: use your laptop\'s LAN IP; public servers require HTTPS'**
  String get settingsApiHint;

  /// No description provided for @settingsSecurityNotice.
  ///
  /// In en, this message translates to:
  /// **'Use HTTP only on a trusted local/private network; public servers require HTTPS. HTTP credentials are unencrypted.'**
  String get settingsSecurityNotice;

  /// No description provided for @settingsInvalidUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid server URL. HTTP is allowed only for local/private hosts; use HTTPS for public servers.'**
  String get settingsInvalidUrl;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Application Language'**
  String get settingsLanguage;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode Theme'**
  String get settingsTheme;

  /// No description provided for @settingsConnOnline.
  ///
  /// In en, this message translates to:
  /// **'Connected to AgriAI Backend Server'**
  String get settingsConnOnline;

  /// No description provided for @settingsConnOffline.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach AgriAI Backend Server'**
  String get settingsConnOffline;

  /// No description provided for @authWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to AgriAI'**
  String get authWelcomeTitle;

  /// No description provided for @authWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get authWelcomeSubtitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authRememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get authRememberMe;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get authLogin;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get authNoAccount;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authRegisterTitle;

  /// No description provided for @authFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get authFullName;

  /// No description provided for @authMobile.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp number'**
  String get authMobile;

  /// No description provided for @authWhatsappOptIn.
  ///
  /// In en, this message translates to:
  /// **'I agree to receive my registration confirmation and diagnostic reports on WhatsApp.'**
  String get authWhatsappOptIn;

  /// No description provided for @profileWhatsappNotifications.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp notifications'**
  String get profileWhatsappNotifications;

  /// No description provided for @profileWhatsappNotificationsDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow AgriAI to send registration confirmations and diagnostic PDFs to this number.'**
  String get profileWhatsappNotificationsDescription;

  /// No description provided for @pdfWhatsAppConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'Enable WhatsApp notifications in your profile before sending reports.'**
  String get pdfWhatsAppConsentRequired;

  /// No description provided for @pdfWhatsAppSetupRequired.
  ///
  /// In en, this message translates to:
  /// **'Add a WhatsApp number and enable report delivery in your profile first.'**
  String get pdfWhatsAppSetupRequired;

  /// No description provided for @pdfWhatsAppConfirm.
  ///
  /// In en, this message translates to:
  /// **'Send the diagnostic PDF for {crop} (Sample {sampleId}) to WhatsApp number {number}?'**
  String pdfWhatsAppConfirm(Object crop, Object sampleId, Object number);

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPassword;

  /// No description provided for @authState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get authState;

  /// No description provided for @authDistrict.
  ///
  /// In en, this message translates to:
  /// **'District (optional)'**
  String get authDistrict;

  /// No description provided for @authVillageCity.
  ///
  /// In en, this message translates to:
  /// **'Village / City (optional)'**
  String get authVillageCity;

  /// No description provided for @authCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get authCountry;

  /// No description provided for @authCountryRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your country.'**
  String get authCountryRequired;

  /// No description provided for @authAlreadyAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authAlreadyAccount;

  /// No description provided for @authPasswordRequirements.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters with uppercase, lowercase, and a number.'**
  String get authPasswordRequirements;

  /// No description provided for @authEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address.'**
  String get authEmailRequired;

  /// No description provided for @authEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get authEmailInvalid;

  /// No description provided for @authPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get authPasswordRequired;

  /// No description provided for @authNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name.'**
  String get authNameRequired;

  /// No description provided for @authMobileInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid mobile number.'**
  String get authMobileInvalid;

  /// No description provided for @authStateRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your state.'**
  String get authStateRequired;

  /// No description provided for @authPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get authPasswordsMismatch;

  /// No description provided for @authPasswordWeak.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters, including uppercase, lowercase, and a number.'**
  String get authPasswordWeak;

  /// No description provided for @authAccountExists.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get authAccountExists;

  /// No description provided for @authMobileExists.
  ///
  /// In en, this message translates to:
  /// **'An account with this mobile number already exists.'**
  String get authMobileExists;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password.'**
  String get authInvalidCredentials;

  /// No description provided for @authNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network connection failed. Check your connection and server address.'**
  String get authNetworkError;

  /// No description provided for @authSomethingWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authSomethingWrong;

  /// No description provided for @authRegistrationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account created. Sign in to continue.'**
  String get authRegistrationSuccess;

  /// No description provided for @authRegistrationSuccessWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Account created and WhatsApp confirmation sent. Sign in to continue.'**
  String get authRegistrationSuccessWhatsapp;

  /// No description provided for @authRegistrationSuccessWhatsAppPending.
  ///
  /// In en, this message translates to:
  /// **'Account created, but the WhatsApp confirmation could not be sent. Sign in to continue.'**
  String get authRegistrationSuccessWhatsAppPending;

  /// No description provided for @authLoading.
  ///
  /// In en, this message translates to:
  /// **'Signing in...'**
  String get authLoading;

  /// No description provided for @authSecureConnectionRequired.
  ///
  /// In en, this message translates to:
  /// **'HTTP sign-in is allowed only for local/private hosts. Use HTTPS for public servers.'**
  String get authSecureConnectionRequired;

  /// No description provided for @authRegistering.
  ///
  /// In en, this message translates to:
  /// **'Creating your account...'**
  String get authRegistering;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authForgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authForgotTitle;

  /// No description provided for @authForgotDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the email address linked to your AgriAI account. If it exists, we will send a reset code.'**
  String get authForgotDescription;

  /// No description provided for @authResetCodeDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the 8-digit code sent to your email and choose a new password.'**
  String get authResetCodeDescription;

  /// No description provided for @authResetCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'8-digit reset code'**
  String get authResetCodeLabel;

  /// No description provided for @authResetSubmit.
  ///
  /// In en, this message translates to:
  /// **'Request password reset'**
  String get authResetSubmit;

  /// No description provided for @authResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authResetConfirm;

  /// No description provided for @authResetResend.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get authResetResend;

  /// No description provided for @authResetCodeSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for this address, a reset code will be sent.'**
  String get authResetCodeSent;

  /// No description provided for @authResetInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'The reset code is invalid or expired. Request a new code and try again.'**
  String get authResetInvalidCode;

  /// No description provided for @authResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password changed. You can now sign in with your new password.'**
  String get authResetSuccess;

  /// No description provided for @authResetNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Password reset is not configured on this server yet. No email was sent.'**
  String get authResetNotConfigured;

  /// No description provided for @authEmailUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Email could not be delivered. Please try again later.'**
  String get authEmailUnavailable;

  /// No description provided for @authLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get authLogout;

  /// No description provided for @authLogoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out of AgriAI?'**
  String get authLogoutConfirmMessage;

  /// No description provided for @authLanguageSelectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get authLanguageSelectionLabel;

  /// No description provided for @profileState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get profileState;

  /// No description provided for @profileDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get profileDistrict;

  /// No description provided for @profileFarmName.
  ///
  /// In en, this message translates to:
  /// **'Farm name'**
  String get profileFarmName;

  /// No description provided for @profileCrops.
  ///
  /// In en, this message translates to:
  /// **'Crops cultivated'**
  String get profileCrops;

  /// No description provided for @profileOtherCrops.
  ///
  /// In en, this message translates to:
  /// **'Other crops (comma-separated)'**
  String get profileOtherCrops;

  /// No description provided for @profileIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Irrigation method'**
  String get profileIrrigation;

  /// No description provided for @profileExperience.
  ///
  /// In en, this message translates to:
  /// **'Farming experience (years)'**
  String get profileExperience;

  /// No description provided for @profileRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get profileRequired;

  /// No description provided for @profileAreaInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid farm size.'**
  String get profileAreaInvalid;

  /// No description provided for @profileSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save your profile. Please try again.'**
  String get profileSaveError;

  /// No description provided for @commonRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get commonRequired;

  /// No description provided for @commonEnterNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get commonEnterNumber;

  /// No description provided for @commonUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get commonUnknown;

  /// No description provided for @commonYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @dashboardWelcomeFarmer.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {farmerName}!'**
  String dashboardWelcomeFarmer(Object farmerName);

  /// No description provided for @dashboardDiagnosticTools.
  ///
  /// In en, this message translates to:
  /// **'Diagnostic AI Tools'**
  String get dashboardDiagnosticTools;

  /// No description provided for @dashboardWeatherSetup.
  ///
  /// In en, this message translates to:
  /// **'Set up local weather'**
  String get dashboardWeatherSetup;

  /// No description provided for @dashboardWeatherSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See today’s conditions and useful alerts.'**
  String get dashboardWeatherSetupSubtitle;

  /// No description provided for @dashboardWeatherToday.
  ///
  /// In en, this message translates to:
  /// **'Weather today'**
  String get dashboardWeatherToday;

  /// No description provided for @resultViewCareSteps.
  ///
  /// In en, this message translates to:
  /// **'View care steps'**
  String get resultViewCareSteps;

  /// No description provided for @resultViewFertilizerPlan.
  ///
  /// In en, this message translates to:
  /// **'View fertilizer plan'**
  String get resultViewFertilizerPlan;

  /// No description provided for @resultAskAgriai.
  ///
  /// In en, this message translates to:
  /// **'Ask AgriAI'**
  String get resultAskAgriai;

  /// No description provided for @resultOpenPdf.
  ///
  /// In en, this message translates to:
  /// **'Open / download PDF'**
  String get resultOpenPdf;

  /// No description provided for @resultSavedToHistory.
  ///
  /// In en, this message translates to:
  /// **'Saved to your history'**
  String get resultSavedToHistory;

  /// No description provided for @leafStagePreparingImage.
  ///
  /// In en, this message translates to:
  /// **'Preparing image'**
  String get leafStagePreparingImage;

  /// No description provided for @leafStageCheckingLeaf.
  ///
  /// In en, this message translates to:
  /// **'Checking leaf'**
  String get leafStageCheckingLeaf;

  /// No description provided for @leafStagePreparingResult.
  ///
  /// In en, this message translates to:
  /// **'Preparing result'**
  String get leafStagePreparingResult;

  /// No description provided for @dashboardLeafTool.
  ///
  /// In en, this message translates to:
  /// **'Leaf Disease Vision Detection'**
  String get dashboardLeafTool;

  /// No description provided for @dashboardLeafToolDesc.
  ///
  /// In en, this message translates to:
  /// **'Deep CNN vision classification across 40 pathological classes with Grad-CAM heatmaps.'**
  String get dashboardLeafToolDesc;

  /// No description provided for @dashboardSoilTool.
  ///
  /// In en, this message translates to:
  /// **'Soil Health & SHAP Analytics'**
  String get dashboardSoilTool;

  /// No description provided for @dashboardSoilToolDesc.
  ///
  /// In en, this message translates to:
  /// **'Evaluate physicochemical and spectral sensor features using XGBoost decision trees.'**
  String get dashboardSoilToolDesc;

  /// No description provided for @dashboardAdvisoryTool.
  ///
  /// In en, this message translates to:
  /// **'Full Multimodal Decision Advisory'**
  String get dashboardAdvisoryTool;

  /// No description provided for @dashboardAdvisoryToolDesc.
  ///
  /// In en, this message translates to:
  /// **'Combine leaf disease predictions and soil intelligence to generate unified agricultural recommendations.'**
  String get dashboardAdvisoryToolDesc;

  /// No description provided for @dashboardSupportedModels.
  ///
  /// In en, this message translates to:
  /// **'Supported Crop Models'**
  String get dashboardSupportedModels;

  /// No description provided for @dashboardRecentFieldDiagnoses.
  ///
  /// In en, this message translates to:
  /// **'Recent Field Diagnoses'**
  String get dashboardRecentFieldDiagnoses;

  /// No description provided for @dashboardArchives.
  ///
  /// In en, this message translates to:
  /// **'Archives'**
  String get dashboardArchives;

  /// No description provided for @dashboardEmptyHistory.
  ///
  /// In en, this message translates to:
  /// **'No diagnosis records yet. Try running Leaf Disease Vision or Multimodal Advisory!'**
  String get dashboardEmptyHistory;

  /// No description provided for @diseaseTargetCrop.
  ///
  /// In en, this message translates to:
  /// **'Target Cultivated Crop:'**
  String get diseaseTargetCrop;

  /// No description provided for @diseaseStepCrop.
  ///
  /// In en, this message translates to:
  /// **'Choose crop'**
  String get diseaseStepCrop;

  /// No description provided for @diseaseStepPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add leaf photo'**
  String get diseaseStepPhoto;

  /// No description provided for @diseaseStepAnalyze.
  ///
  /// In en, this message translates to:
  /// **'Get result'**
  String get diseaseStepAnalyze;

  /// No description provided for @diseaseInferenceError.
  ///
  /// In en, this message translates to:
  /// **'Inference error: {details}'**
  String diseaseInferenceError(Object details);

  /// No description provided for @diseaseRunningInference.
  ///
  /// In en, this message translates to:
  /// **'Checking your leaf for signs of disease…'**
  String get diseaseRunningInference;

  /// No description provided for @diseaseTopThree.
  ///
  /// In en, this message translates to:
  /// **'Top-3 Candidate Predictions'**
  String get diseaseTopThree;

  /// No description provided for @diseaseProtectionRemedy.
  ///
  /// In en, this message translates to:
  /// **'View Prescribed Protection Remedy'**
  String get diseaseProtectionRemedy;

  /// No description provided for @diseaseCropConfidence.
  ///
  /// In en, this message translates to:
  /// **'Crop: {crop}  •  Confidence: {confidence}%'**
  String diseaseCropConfidence(Object crop, Object confidence);

  /// No description provided for @soilAnalysisError.
  ///
  /// In en, this message translates to:
  /// **'Soil analysis error: {details}'**
  String soilAnalysisError(Object details);

  /// No description provided for @soilResetDefaults.
  ///
  /// In en, this message translates to:
  /// **'Reset Defaults'**
  String get soilResetDefaults;

  /// No description provided for @soilHealthyPreset.
  ///
  /// In en, this message translates to:
  /// **'Healthy sample'**
  String get soilHealthyPreset;

  /// No description provided for @soilSalinityPreset.
  ///
  /// In en, this message translates to:
  /// **'Salinity case'**
  String get soilSalinityPreset;

  /// No description provided for @soilStartWithSample.
  ///
  /// In en, this message translates to:
  /// **'Start with a sample or enter your own soil readings.'**
  String get soilStartWithSample;

  /// No description provided for @soilChemistrySection.
  ///
  /// In en, this message translates to:
  /// **'Nutrients & soil chemistry'**
  String get soilChemistrySection;

  /// No description provided for @soilChemistryDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter pH, conductivity, and the main nutrients from your soil test.'**
  String get soilChemistryDescription;

  /// No description provided for @soilMicronutrientsDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter measured concentrations in ppm.'**
  String get soilMicronutrientsDescription;

  /// No description provided for @soilAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Evaluating soil health…'**
  String get soilAnalyzing;

  /// No description provided for @soilAnalyze.
  ///
  /// In en, this message translates to:
  /// **'Analyze soil health'**
  String get soilAnalyze;

  /// No description provided for @soilAssessment.
  ///
  /// In en, this message translates to:
  /// **'Soil health assessment'**
  String get soilAssessment;

  /// No description provided for @soilAssessmentDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the 10 measurements from your soil test. Use the units shown beside each field.'**
  String get soilAssessmentDescription;

  /// No description provided for @soilStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Soil status: {status}'**
  String soilStatusLabel(Object status);

  /// No description provided for @soilCropHealthyProbability.
  ///
  /// In en, this message translates to:
  /// **'Crop: {crop}  •  Healthy probability: {probability}%'**
  String soilCropHealthyProbability(Object crop, Object probability);

  /// No description provided for @soilShapExplanation.
  ///
  /// In en, this message translates to:
  /// **'Impact of individual sensor readings on XGBoost soil health classification:'**
  String get soilShapExplanation;

  /// No description provided for @soilNoShapFeatures.
  ///
  /// In en, this message translates to:
  /// **'No SHAP features generated.'**
  String get soilNoShapFeatures;

  /// No description provided for @soilAmendments.
  ///
  /// In en, this message translates to:
  /// **'View Prescribed Soil Amendments'**
  String get soilAmendments;

  /// No description provided for @integratedError.
  ///
  /// In en, this message translates to:
  /// **'Multimodal synthesis error: {details}'**
  String integratedError(Object details);

  /// No description provided for @integratedStepCrop.
  ///
  /// In en, this message translates to:
  /// **'Choose your crop'**
  String get integratedStepCrop;

  /// No description provided for @integratedSameField.
  ///
  /// In en, this message translates to:
  /// **'Same-field sample'**
  String get integratedSameField;

  /// No description provided for @integratedSameFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Enable when the leaf and soil readings come from the same plot.'**
  String get integratedSameFieldHint;

  /// No description provided for @integratedStepLeaf.
  ///
  /// In en, this message translates to:
  /// **'Add a leaf photo'**
  String get integratedStepLeaf;

  /// No description provided for @integratedStepSoil.
  ///
  /// In en, this message translates to:
  /// **'Soil sensor readings'**
  String get integratedStepSoil;

  /// No description provided for @integratedReadingsHint.
  ///
  /// In en, this message translates to:
  /// **'A representative set of 19 soil and spectral readings is included with this advisory.'**
  String get integratedReadingsHint;

  /// No description provided for @integratedMoreReadings.
  ///
  /// In en, this message translates to:
  /// **'3 more soil readings'**
  String get integratedMoreReadings;

  /// No description provided for @integratedCombining.
  ///
  /// In en, this message translates to:
  /// **'Combining crop and soil data…'**
  String get integratedCombining;

  /// No description provided for @integratedGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate integrated advisory'**
  String get integratedGenerate;

  /// No description provided for @integratedIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Integrated farm advisory'**
  String get integratedIntroTitle;

  /// No description provided for @integratedIntroDescription.
  ///
  /// In en, this message translates to:
  /// **'Combine leaf disease vision with soil intelligence for a single field-specific assessment.'**
  String get integratedIntroDescription;

  /// No description provided for @integratedSampleLabel.
  ///
  /// In en, this message translates to:
  /// **'Sample: {sampleId}'**
  String integratedSampleLabel(Object sampleId);

  /// No description provided for @integratedCropPaired.
  ///
  /// In en, this message translates to:
  /// **'Crop: {crop}  •  Paired: {paired}'**
  String integratedCropPaired(Object crop, Object paired);

  /// No description provided for @integratedRiskLabel.
  ///
  /// In en, this message translates to:
  /// **'{risk} Risk'**
  String integratedRiskLabel(Object risk);

  /// No description provided for @integratedGuardrailAlerts.
  ///
  /// In en, this message translates to:
  /// **'Agronomic Guardrail Alerts'**
  String get integratedGuardrailAlerts;

  /// No description provided for @integratedFertilizerList.
  ///
  /// In en, this message translates to:
  /// **'Prescribed Fertilizers & Soil Amendments'**
  String get integratedFertilizerList;

  /// No description provided for @integratedRateAdvisory.
  ///
  /// In en, this message translates to:
  /// **'Rate: {dosage}\nAdvisory: {advisory}'**
  String integratedRateAdvisory(Object dosage, Object advisory);

  /// No description provided for @imagePickerError.
  ///
  /// In en, this message translates to:
  /// **'Could not open image picker. {details}'**
  String imagePickerError(Object details);

  /// No description provided for @imageRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get imageRemove;

  /// No description provided for @imageChooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another'**
  String get imageChooseAnother;

  /// No description provided for @imageTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get imageTakePhoto;

  /// No description provided for @imageChooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get imageChooseGallery;

  /// No description provided for @imageOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening photos…'**
  String get imageOpening;

  /// No description provided for @imageSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected leaf image'**
  String get imageSelected;

  /// No description provided for @gradcamUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Grad-CAM heatmap not available for this prediction.'**
  String get gradcamUnavailable;

  /// No description provided for @gradcamRenderFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to render heatmap image.'**
  String get gradcamRenderFailed;

  /// No description provided for @gradcamLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load heatmap image.'**
  String get gradcamLoadFailed;

  /// No description provided for @gradcamCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get gradcamCompare;

  /// No description provided for @gradcamOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get gradcamOriginal;

  /// No description provided for @gradcamOnly.
  ///
  /// In en, this message translates to:
  /// **'Heatmap'**
  String get gradcamOnly;

  /// No description provided for @gradcamIntensity.
  ///
  /// In en, this message translates to:
  /// **'Heatmap intensity:'**
  String get gradcamIntensity;

  /// No description provided for @gradcamHighInfluence.
  ///
  /// In en, this message translates to:
  /// **'High pathological influence (lesion)'**
  String get gradcamHighInfluence;

  /// No description provided for @gradcamHealthyBackground.
  ///
  /// In en, this message translates to:
  /// **'Healthy / leaf background'**
  String get gradcamHealthyBackground;

  /// No description provided for @historyRefreshRecords.
  ///
  /// In en, this message translates to:
  /// **'Refresh records'**
  String get historyRefreshRecords;

  /// No description provided for @historyFilterCropLabel.
  ///
  /// In en, this message translates to:
  /// **'Filter crop:'**
  String get historyFilterCropLabel;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No diagnosis records found.'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Perform a leaf or soil diagnosis to archive results.'**
  String get historyEmptyDescription;

  /// No description provided for @historyDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete record'**
  String get historyDeleteTitle;

  /// No description provided for @historyDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete diagnosis record {sampleId}?'**
  String historyDeleteMessage(Object sampleId);

  /// No description provided for @historyDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date: {date}'**
  String historyDateLabel(Object date);

  /// No description provided for @historyRiskLabel.
  ///
  /// In en, this message translates to:
  /// **'Risk: {risk}'**
  String historyRiskLabel(Object risk);

  /// No description provided for @historyConfidenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Confidence: {confidence}%'**
  String historyConfidenceLabel(Object confidence);

  /// No description provided for @historySampleLabel.
  ///
  /// In en, this message translates to:
  /// **'Sample ID: {sampleId}'**
  String historySampleLabel(Object sampleId);

  /// No description provided for @historyLeafDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Leaf diagnosis: {diagnosis}'**
  String historyLeafDiagnosis(Object diagnosis);

  /// No description provided for @historySoilHealth.
  ///
  /// In en, this message translates to:
  /// **'Soil health: {status}'**
  String historySoilHealth(Object status);

  /// No description provided for @historyAgronomicSynthesis.
  ///
  /// In en, this message translates to:
  /// **'Agronomic synthesis'**
  String get historyAgronomicSynthesis;

  /// No description provided for @historyViewPdf.
  ///
  /// In en, this message translates to:
  /// **'View PDF report'**
  String get historyViewPdf;

  /// No description provided for @historyViewOfficialPdf.
  ///
  /// In en, this message translates to:
  /// **'View Official Diagnostic PDF'**
  String get historyViewOfficialPdf;

  /// No description provided for @pdfShareReport.
  ///
  /// In en, this message translates to:
  /// **'Share report'**
  String get pdfShareReport;

  /// No description provided for @pdfCropRisk.
  ///
  /// In en, this message translates to:
  /// **'Target crop: {crop}  •  Risk: {risk}'**
  String pdfCropRisk(Object crop, Object risk);

  /// No description provided for @pdfSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Agronomic Diagnostic Summary'**
  String get pdfSummaryTitle;

  /// No description provided for @pdfFallbackSummary.
  ///
  /// In en, this message translates to:
  /// **'Comprehensive multimodal report generated by EfficientNetB0 CNN and XGBoost Soil models.'**
  String get pdfFallbackSummary;

  /// No description provided for @pdfEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Official Report Endpoint:'**
  String get pdfEndpoint;

  /// No description provided for @pdfBackendAvailable.
  ///
  /// In en, this message translates to:
  /// **'Report available on backend database'**
  String get pdfBackendAvailable;

  /// No description provided for @pdfOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening PDF document: {url}'**
  String pdfOpening(Object url);

  /// No description provided for @pdfDownloadOpen.
  ///
  /// In en, this message translates to:
  /// **'Download / Open Official PDF'**
  String get pdfDownloadOpen;

  /// No description provided for @pdfEmailReport.
  ///
  /// In en, this message translates to:
  /// **'Send report on WhatsApp'**
  String get pdfEmailReport;

  /// No description provided for @pdfEmailSent.
  ///
  /// In en, this message translates to:
  /// **'The report was sent to your WhatsApp number.'**
  String get pdfEmailSent;

  /// No description provided for @pdfEmailNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp delivery is not configured on this server.'**
  String get pdfEmailNotConfigured;

  /// No description provided for @pdfEmailFailed.
  ///
  /// In en, this message translates to:
  /// **'The report could not be sent on WhatsApp. Please try again later.'**
  String get pdfEmailFailed;

  /// No description provided for @prescriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Prescription Details'**
  String get prescriptionTitle;

  /// No description provided for @prescriptionDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Intervention Remedy'**
  String get prescriptionDefaultTitle;

  /// No description provided for @prescriptionDefaultDosage.
  ///
  /// In en, this message translates to:
  /// **'Standard dose'**
  String get prescriptionDefaultDosage;

  /// No description provided for @prescriptionDefaultAction.
  ///
  /// In en, this message translates to:
  /// **'Prescribed Action'**
  String get prescriptionDefaultAction;

  /// No description provided for @prescriptionDefaultAdvisory.
  ///
  /// In en, this message translates to:
  /// **'Follow label recommendations.'**
  String get prescriptionDefaultAdvisory;

  /// No description provided for @prescriptionCropCategory.
  ///
  /// In en, this message translates to:
  /// **'Crop: {crop}  •  Category: {category}'**
  String prescriptionCropCategory(Object crop, Object category);

  /// No description provided for @prescriptionDosageTitle.
  ///
  /// In en, this message translates to:
  /// **'Prescribed Dosage & Application Rate'**
  String get prescriptionDosageTitle;

  /// No description provided for @prescriptionAdvisoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Agronomic Field Advisory'**
  String get prescriptionAdvisoryTitle;

  /// No description provided for @prescriptionRationaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Etiological Rationale'**
  String get prescriptionRationaleTitle;

  /// No description provided for @prescriptionPrecaution.
  ///
  /// In en, this message translates to:
  /// **'Agronomist precaution: Always wear protective masks during application. Spray during early morning (6:00 - 9:00 AM) or late afternoon to avoid leaf scorching.'**
  String get prescriptionPrecaution;

  /// No description provided for @prescriptionGypsumCompost.
  ///
  /// In en, this message translates to:
  /// **'Agricultural Gypsum / Organic Bio-Compost'**
  String get prescriptionGypsumCompost;

  /// No description provided for @prescriptionGypsumAcidifyingCompost.
  ///
  /// In en, this message translates to:
  /// **'Agricultural Gypsum / Acidifying Organic Compost'**
  String get prescriptionGypsumAcidifyingCompost;

  /// No description provided for @prescriptionBroadcastIncorporation.
  ///
  /// In en, this message translates to:
  /// **'{amount} kg/ha broadcast and incorporated into soil'**
  String prescriptionBroadcastIncorporation(Object amount);

  /// No description provided for @prescriptionBroadcastFlush.
  ///
  /// In en, this message translates to:
  /// **'{amount} kg/ha broadcast with heavy irrigation flushing'**
  String prescriptionBroadcastFlush(Object amount);

  /// No description provided for @prescriptionCounterbalanceIons.
  ///
  /// In en, this message translates to:
  /// **'Counterbalance soil ionic imbalances before planting.'**
  String get prescriptionCounterbalanceIons;

  /// No description provided for @prescriptionLeachSalts.
  ///
  /// In en, this message translates to:
  /// **'Leach excessive soluble salts before applying mineral fertilizers.'**
  String get prescriptionLeachSalts;

  /// No description provided for @prescriptionSuboptimalSoil.
  ///
  /// In en, this message translates to:
  /// **'Sensor indices indicate sub-optimal soil condition.'**
  String get prescriptionSuboptimalSoil;

  /// No description provided for @prescriptionSalinityBarrier.
  ///
  /// In en, this message translates to:
  /// **'Salinity osmotic barrier prevents root absorption.'**
  String get prescriptionSalinityBarrier;

  /// No description provided for @prescriptionNoFertilizer.
  ///
  /// In en, this message translates to:
  /// **'No fertilizer'**
  String get prescriptionNoFertilizer;

  /// No description provided for @prescriptionStopFertilizerIrrigate.
  ///
  /// In en, this message translates to:
  /// **'Cease fertilizer application and irrigate'**
  String get prescriptionStopFertilizerIrrigate;

  /// No description provided for @cropLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop Pathology Library'**
  String get cropLibraryTitle;

  /// No description provided for @cropOptimalPh.
  ///
  /// In en, this message translates to:
  /// **'Optimal pH'**
  String get cropOptimalPh;

  /// No description provided for @cropOptimalEc.
  ///
  /// In en, this message translates to:
  /// **'Optimal EC'**
  String get cropOptimalEc;

  /// No description provided for @cropRecognizedConditions.
  ///
  /// In en, this message translates to:
  /// **'Recognized Pathologies & Conditions:'**
  String get cropRecognizedConditions;

  /// No description provided for @cropDescriptionGuava.
  ///
  /// In en, this message translates to:
  /// **'A valuable fruit crop that can be affected by rust, fungal infection, anthracnose, algal leaf spot, and nutrient deficiencies.'**
  String get cropDescriptionGuava;

  /// No description provided for @cropDescriptionPapaya.
  ///
  /// In en, this message translates to:
  /// **'A fast-growing tropical fruit crop that can be affected by Cercospora and anthracnose, bacterial leaf spot, black spot, leaf curl, mosaic, and nutrient deficiencies.'**
  String get cropDescriptionPapaya;

  /// No description provided for @cropDescriptionBrinjal.
  ///
  /// In en, this message translates to:
  /// **'A widely grown vegetable crop that can be affected by leaf spot, leaf curl, little leaf, mosaic, wilt, pest damage, and nutrient deficiencies.'**
  String get cropDescriptionBrinjal;

  /// No description provided for @cropDescriptionCastor.
  ///
  /// In en, this message translates to:
  /// **'An important oilseed crop that can be affected by wilt, Alternaria and bacterial leaf blight, Cercospora leaf spot, pests, and potassium deficiency.'**
  String get cropDescriptionCastor;

  /// No description provided for @cropDescriptionCumin.
  ///
  /// In en, this message translates to:
  /// **'A valuable spice crop that can be affected by wilt, powdery mildew, Alternaria blight, and insect damage.'**
  String get cropDescriptionCumin;

  /// No description provided for @languageChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Language'**
  String get languageChooseTitle;

  /// No description provided for @languagePreferred.
  ///
  /// In en, this message translates to:
  /// **'Select Preferred Language'**
  String get languagePreferred;

  /// No description provided for @languageDescription.
  ///
  /// In en, this message translates to:
  /// **'AgriAI provides native multilingual crop diagnostic reports, prescriptions, and voice-ready text.'**
  String get languageDescription;

  /// No description provided for @languageEnglishSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Default international format'**
  String get languageEnglishSubtitle;

  /// No description provided for @languageHindiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Comprehensive agricultural guidance in Hindi'**
  String get languageHindiSubtitle;

  /// No description provided for @languageGujaratiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Farmer-friendly regional guidance in Gujarati'**
  String get languageGujaratiSubtitle;

  /// No description provided for @languageConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Continue'**
  String get languageConfirm;

  /// No description provided for @settingsTestSuccess.
  ///
  /// In en, this message translates to:
  /// **'Successfully connected to AgriAI backend server!'**
  String get settingsTestSuccess;

  /// No description provided for @settingsTestFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed. Verify server is running at {url}'**
  String settingsTestFailed(Object url);

  /// No description provided for @settingsTestInsecure.
  ///
  /// In en, this message translates to:
  /// **'HTTP sign-in is allowed only for local/private hosts. Use HTTPS for public servers.'**
  String get settingsTestInsecure;

  /// No description provided for @settingsBackendConfig.
  ///
  /// In en, this message translates to:
  /// **'Backend Server Configuration'**
  String get settingsBackendConfig;

  /// No description provided for @settingsQuickPresets.
  ///
  /// In en, this message translates to:
  /// **'Quick Presets:'**
  String get settingsQuickPresets;

  /// No description provided for @settingsTestingLink.
  ///
  /// In en, this message translates to:
  /// **'Testing link…'**
  String get settingsTestingLink;

  /// No description provided for @settingsSaveTest.
  ///
  /// In en, this message translates to:
  /// **'Save & Test Connection'**
  String get settingsSaveTest;

  /// No description provided for @settingsDarkModeHint.
  ///
  /// In en, this message translates to:
  /// **'Optimize contrast for direct field sunlight'**
  String get settingsDarkModeHint;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'AgriAI App Version'**
  String get settingsVersion;

  /// No description provided for @settingsVersionDescription.
  ///
  /// In en, this message translates to:
  /// **'v1.0.0 (EfficientNetB0 + XGBoost Multimodal)'**
  String get settingsVersionDescription;

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Agronomy & AI Guidelines'**
  String get helpTitle;

  /// No description provided for @helpMultimodalEngine.
  ///
  /// In en, this message translates to:
  /// **'Multimodal AI Decision Engine'**
  String get helpMultimodalEngine;

  /// No description provided for @helpEngineDescription.
  ///
  /// In en, this message translates to:
  /// **'AgriAI combines leaf image classification with soil fertility analytics. Cross-modal rules check agronomic plausibility before providing recommendations.'**
  String get helpEngineDescription;

  /// No description provided for @helpLeafPhoto.
  ///
  /// In en, this message translates to:
  /// **'Leaf Photography Protocols'**
  String get helpLeafPhoto;

  /// No description provided for @helpLeafTip1.
  ///
  /// In en, this message translates to:
  /// **'Capture in bright, indirect sunlight to prevent glare and deep shadows.'**
  String get helpLeafTip1;

  /// No description provided for @helpLeafTip2.
  ///
  /// In en, this message translates to:
  /// **'Frame the primary leaf lesion in the center of the image.'**
  String get helpLeafTip2;

  /// No description provided for @helpLeafTip3.
  ///
  /// In en, this message translates to:
  /// **'Review Grad-CAM heatmaps to see which leaf areas influenced the prediction.'**
  String get helpLeafTip3;

  /// No description provided for @helpSoilSampling.
  ///
  /// In en, this message translates to:
  /// **'Soil Sampling & Sensor Rules'**
  String get helpSoilSampling;

  /// No description provided for @helpSoilTip1.
  ///
  /// In en, this message translates to:
  /// **'Collect 5–10 core samples in a zigzag pattern across the root zone (15–20 cm deep).'**
  String get helpSoilTip1;

  /// No description provided for @helpSoilTip2.
  ///
  /// In en, this message translates to:
  /// **'Air-dry and sieve samples before laboratory or probe testing.'**
  String get helpSoilTip2;

  /// No description provided for @helpSoilTip3.
  ///
  /// In en, this message translates to:
  /// **'Review SHAP feature contributions to identify limiting nutrients.'**
  String get helpSoilTip3;

  /// No description provided for @helpSalinityHazard.
  ///
  /// In en, this message translates to:
  /// **'Salinity & Alkalinity Hazard Alert'**
  String get helpSalinityHazard;

  /// No description provided for @helpSalinityDescription.
  ///
  /// In en, this message translates to:
  /// **'High electrical conductivity or pH can limit water and nutrient uptake. Follow local agronomic advice before applying amendments.'**
  String get helpSalinityDescription;

  /// No description provided for @helpSupportedCrops.
  ///
  /// In en, this message translates to:
  /// **'Supported Crops & Pathogens'**
  String get helpSupportedCrops;

  /// No description provided for @diseaseResultTitleScreen.
  ///
  /// In en, this message translates to:
  /// **'Leaf Vision Diagnosis'**
  String get diseaseResultTitleScreen;

  /// No description provided for @diseaseVisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Leaf Disease Vision'**
  String get diseaseVisionTitle;

  /// No description provided for @diseaseSelectPhotoFirst.
  ///
  /// In en, this message translates to:
  /// **'Please select or capture a leaf photo first.'**
  String get diseaseSelectPhotoFirst;

  /// No description provided for @integratedResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Integrated Multimodal Advisory'**
  String get integratedResultTitle;

  /// No description provided for @resultRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Record: {sampleId}'**
  String resultRecordTitle(Object sampleId);

  /// No description provided for @resultRiskLabel.
  ///
  /// In en, this message translates to:
  /// **'{risk} Risk'**
  String resultRiskLabel(Object risk);

  /// No description provided for @resultFeatureValue.
  ///
  /// In en, this message translates to:
  /// **'{feature} (Value: {value})'**
  String resultFeatureValue(Object feature, Object value);

  /// No description provided for @imageAddPrompt.
  ///
  /// In en, this message translates to:
  /// **'Add a crop leaf photo'**
  String get imageAddPrompt;

  /// No description provided for @imagePhotoInstructions.
  ///
  /// In en, this message translates to:
  /// **'Use a clear, well-lit photo of one affected leaf. Avoid blur and shadows.'**
  String get imagePhotoInstructions;

  /// No description provided for @imageCropTitleOptional.
  ///
  /// In en, this message translates to:
  /// **'Crop photo (optional)'**
  String get imageCropTitleOptional;

  /// No description provided for @imageCropOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'A suggested crop is ready. Adjust it around the leaf, or use the full photo.'**
  String get imageCropOptionalHint;

  /// No description provided for @imageUseFullImage.
  ///
  /// In en, this message translates to:
  /// **'Use full photo'**
  String get imageUseFullImage;

  /// No description provided for @imageSkipCrop.
  ///
  /// In en, this message translates to:
  /// **'Skip crop'**
  String get imageSkipCrop;

  /// No description provided for @imageCropAndSave.
  ///
  /// In en, this message translates to:
  /// **'Crop and save'**
  String get imageCropAndSave;

  /// No description provided for @prescriptionTargetDosage.
  ///
  /// In en, this message translates to:
  /// **'Target: {target}\nDosage: {dosage}'**
  String prescriptionTargetDosage(Object target, Object dosage);

  /// No description provided for @displaySoilAmendment.
  ///
  /// In en, this message translates to:
  /// **'Soil amendment'**
  String get displaySoilAmendment;

  /// No description provided for @displayNoChemical.
  ///
  /// In en, this message translates to:
  /// **'No chemical fertilizer'**
  String get displayNoChemical;

  /// No description provided for @displaySupplement.
  ///
  /// In en, this message translates to:
  /// **'Nutrient supplement'**
  String get displaySupplement;

  /// No description provided for @displayImmediateApplication.
  ///
  /// In en, this message translates to:
  /// **'Immediate application'**
  String get displayImmediateApplication;

  /// No description provided for @displayStandardUrgency.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get displayStandardUrgency;

  /// No description provided for @integratedPlantProtectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Plant Protection & Bio-Control Prescriptions'**
  String get integratedPlantProtectionTitle;

  /// No description provided for @integratedWarningCropMismatch.
  ///
  /// In en, this message translates to:
  /// **'Crop mismatch: selected {crop}, while the image shows {disease}. Recommendations may be inaccurate.'**
  String integratedWarningCropMismatch(Object crop, Object disease);

  /// No description provided for @integratedWarningLowConfidence.
  ///
  /// In en, this message translates to:
  /// **'Low vision confidence ({confidence}%). Capture a clear leaf photo in natural light.'**
  String integratedWarningLowConfidence(Object confidence);

  /// No description provided for @integratedWarningUnpaired.
  ///
  /// In en, this message translates to:
  /// **'The leaf image and soil test may come from different plots; combined recommendations are not verified.'**
  String get integratedWarningUnpaired;

  /// No description provided for @integratedWarningSalinity.
  ///
  /// In en, this message translates to:
  /// **'High salinity or alkalinity (EC {ec} µS/cm, pH {ph}). Stop chemical fertilizers and seek local agronomic advice.'**
  String integratedWarningSalinity(Object ec, Object ph);

  /// No description provided for @integratedWarningSoilModelLimit.
  ///
  /// In en, this message translates to:
  /// **'Soil readings outside the model range: {features}. The result is uncertain; confirm with a soil lab.'**
  String integratedWarningSoilModelLimit(Object features);

  /// No description provided for @integratedSummaryOptimal.
  ///
  /// In en, this message translates to:
  /// **'{crop} shows healthy foliage and balanced soil. Continue routine crop care and irrigation.'**
  String integratedSummaryOptimal(Object crop);

  /// No description provided for @integratedSummaryBiotic.
  ///
  /// In en, this message translates to:
  /// **'A leaf pathogen was identified ({disease}). Soil nutrients are stable. Apply targeted plant protection; do not add extra fertilizer.'**
  String integratedSummaryBiotic(Object disease);

  /// No description provided for @integratedSummarySoilDeficit.
  ///
  /// In en, this message translates to:
  /// **'{crop} shows nutrient deficiencies. Apply the prescribed soil-informed amendments.'**
  String integratedSummarySoilDeficit(Object crop);

  /// No description provided for @integratedSummaryCompleted.
  ///
  /// In en, this message translates to:
  /// **'The multimodal assessment for {crop} is complete. Review the plant-protection and soil-health guidance.'**
  String integratedSummaryCompleted(Object crop);

  /// No description provided for @displayPositiveImpact.
  ///
  /// In en, this message translates to:
  /// **'Supports healthy classification'**
  String get displayPositiveImpact;

  /// No description provided for @displayNegativeImpact.
  ///
  /// In en, this message translates to:
  /// **'Reduces healthy classification'**
  String get displayNegativeImpact;

  /// No description provided for @commonFarmer.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get commonFarmer;

  /// No description provided for @displayRiskLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get displayRiskLow;

  /// No description provided for @displayRiskModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get displayRiskModerate;

  /// No description provided for @displayRiskHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get displayRiskHigh;

  /// No description provided for @displayRiskSevere.
  ///
  /// In en, this message translates to:
  /// **'Severe'**
  String get displayRiskSevere;

  /// No description provided for @displayDiseaseHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get displayDiseaseHealthy;

  /// No description provided for @displayDiseaseEarlyLeafSpot.
  ///
  /// In en, this message translates to:
  /// **'Early leaf spot'**
  String get displayDiseaseEarlyLeafSpot;

  /// No description provided for @displayDiseaseWilt.
  ///
  /// In en, this message translates to:
  /// **'Wilt'**
  String get displayDiseaseWilt;

  /// No description provided for @displayDiseaseLeafCurl.
  ///
  /// In en, this message translates to:
  /// **'Leaf curl'**
  String get displayDiseaseLeafCurl;

  /// No description provided for @displayDiseaseLittleLeaf.
  ///
  /// In en, this message translates to:
  /// **'Little leaf'**
  String get displayDiseaseLittleLeaf;

  /// No description provided for @displayDiseaseMagnesiumDeficiency.
  ///
  /// In en, this message translates to:
  /// **'Magnesium deficiency'**
  String get displayDiseaseMagnesiumDeficiency;

  /// No description provided for @displayDiseaseMosaic.
  ///
  /// In en, this message translates to:
  /// **'Mosaic'**
  String get displayDiseaseMosaic;

  /// No description provided for @displayDiseaseNitrogenDeficiency.
  ///
  /// In en, this message translates to:
  /// **'Nitrogen deficiency'**
  String get displayDiseaseNitrogenDeficiency;

  /// No description provided for @displayDiseasePestDamage.
  ///
  /// In en, this message translates to:
  /// **'Pest damage'**
  String get displayDiseasePestDamage;

  /// No description provided for @displayDiseasePotassiumDeficiency.
  ///
  /// In en, this message translates to:
  /// **'Potassium deficiency'**
  String get displayDiseasePotassiumDeficiency;

  /// No description provided for @displayDiseaseAlternariaBlight.
  ///
  /// In en, this message translates to:
  /// **'Alternaria leaf blight'**
  String get displayDiseaseAlternariaBlight;

  /// No description provided for @displayDiseaseBacterialBlight.
  ///
  /// In en, this message translates to:
  /// **'Bacterial leaf blight'**
  String get displayDiseaseBacterialBlight;

  /// No description provided for @displayDiseaseCercosporaSpot.
  ///
  /// In en, this message translates to:
  /// **'Cercospora leaf spot'**
  String get displayDiseaseCercosporaSpot;

  /// No description provided for @displayDiseaseInsectInfection.
  ///
  /// In en, this message translates to:
  /// **'Insect infection'**
  String get displayDiseaseInsectInfection;

  /// No description provided for @displayDiseasePowderyMildew.
  ///
  /// In en, this message translates to:
  /// **'Powdery mildew'**
  String get displayDiseasePowderyMildew;

  /// No description provided for @displayDiseaseAlgalSpot.
  ///
  /// In en, this message translates to:
  /// **'Algal leaf spot'**
  String get displayDiseaseAlgalSpot;

  /// No description provided for @displayDiseaseAnthracnose.
  ///
  /// In en, this message translates to:
  /// **'Anthracnose'**
  String get displayDiseaseAnthracnose;

  /// No description provided for @displayDiseaseFungalInfection.
  ///
  /// In en, this message translates to:
  /// **'Fungal infection'**
  String get displayDiseaseFungalInfection;

  /// No description provided for @displayDiseasePhosphorusDeficiency.
  ///
  /// In en, this message translates to:
  /// **'Phosphorus deficiency'**
  String get displayDiseasePhosphorusDeficiency;

  /// No description provided for @displayDiseaseBacterialSpot.
  ///
  /// In en, this message translates to:
  /// **'Bacterial leaf spot'**
  String get displayDiseaseBacterialSpot;

  /// No description provided for @displayDiseaseBlackSpot.
  ///
  /// In en, this message translates to:
  /// **'Black spot'**
  String get displayDiseaseBlackSpot;

  /// No description provided for @displayDiseaseRust.
  ///
  /// In en, this message translates to:
  /// **'Rust'**
  String get displayDiseaseRust;

  /// No description provided for @displayDiseaseAnthracnoseCercospora.
  ///
  /// In en, this message translates to:
  /// **'Anthracnose / Cercospora'**
  String get displayDiseaseAnthracnoseCercospora;

  /// No description provided for @displayCopperOxychloride.
  ///
  /// In en, this message translates to:
  /// **'Copper oxychloride'**
  String get displayCopperOxychloride;

  /// No description provided for @displayProtectionBroadSpectrumCopper.
  ///
  /// In en, this message translates to:
  /// **'Validated Broad-Spectrum Bio-fungicide / Copper oxychloride'**
  String get displayProtectionBroadSpectrumCopper;

  /// No description provided for @displayProtectionBiofungicideCopper.
  ///
  /// In en, this message translates to:
  /// **'Validated Bio-Fungicide / Copper oxychloride'**
  String get displayProtectionBiofungicideCopper;

  /// No description provided for @displayProtectionDosagePerLiter.
  ///
  /// In en, this message translates to:
  /// **'{amount} gm/L water'**
  String displayProtectionDosagePerLiter(Object amount);

  /// No description provided for @displayProtectionDosageFoliar.
  ///
  /// In en, this message translates to:
  /// **'{amount} gm/L water foliar spray'**
  String displayProtectionDosageFoliar(Object amount);

  /// No description provided for @displayProtectionIsolateAndSpray.
  ///
  /// In en, this message translates to:
  /// **'Isolate infected foliage and spray in early morning or late evening.'**
  String get displayProtectionIsolateAndSpray;

  /// No description provided for @reportSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Report Summary: {sampleId}'**
  String reportSummaryTitle(Object sampleId);

  /// No description provided for @reportShareSuccess.
  ///
  /// In en, this message translates to:
  /// **'Report summary and link copied to clipboard.'**
  String get reportShareSuccess;

  /// No description provided for @reportSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'PDF saved: {path}'**
  String reportSavedSuccess(Object path);

  /// No description provided for @reportDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to download PDF: {error}'**
  String reportDownloadFailed(Object error);

  /// No description provided for @reportSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved to: {path}'**
  String reportSavedTo(Object path);

  /// No description provided for @profilePersonalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal Details'**
  String get profilePersonalDetails;

  /// No description provided for @profileFarmDetails.
  ///
  /// In en, this message translates to:
  /// **'Farm Details'**
  String get profileFarmDetails;

  /// No description provided for @soilDeficientPreset.
  ///
  /// In en, this message translates to:
  /// **'Nutrient Deficient'**
  String get soilDeficientPreset;

  /// No description provided for @soilQuickFillLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick Fill (if no exact decimals):'**
  String get soilQuickFillLabel;

  /// No description provided for @soilLevelLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get soilLevelLow;

  /// No description provided for @soilLevelMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium (Ideal)'**
  String get soilLevelMedium;

  /// No description provided for @soilLevelHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get soilLevelHigh;

  /// No description provided for @soilAdvancedReadings.
  ///
  /// In en, this message translates to:
  /// **'Micronutrients'**
  String get soilAdvancedReadings;

  /// No description provided for @soilReadingsProgress.
  ///
  /// In en, this message translates to:
  /// **'{count} of 10 readings entered'**
  String soilReadingsProgress(int count);

  /// No description provided for @soilPhRangeError.
  ///
  /// In en, this message translates to:
  /// **'Enter a pH value from 0 to 14.'**
  String get soilPhRangeError;

  /// No description provided for @soilNonNegativeError.
  ///
  /// In en, this message translates to:
  /// **'Enter zero or a positive value.'**
  String get soilNonNegativeError;

  /// No description provided for @soilClearInputs.
  ///
  /// In en, this message translates to:
  /// **'Clear all soil readings'**
  String get soilClearInputs;

  /// No description provided for @integratedProgressStep.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String integratedProgressStep(Object current, Object total);

  /// No description provided for @integratedSalinePreset.
  ///
  /// In en, this message translates to:
  /// **'Saline / High EC'**
  String get integratedSalinePreset;

  /// No description provided for @integratedIdealRange.
  ///
  /// In en, this message translates to:
  /// **'Ideal: {range}'**
  String integratedIdealRange(Object range);

  /// No description provided for @historyRenameTooltip.
  ///
  /// In en, this message translates to:
  /// **'Rename test'**
  String get historyRenameTooltip;

  /// No description provided for @historyRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename Test Record'**
  String get historyRenameTitle;

  /// No description provided for @historyRenameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. North Plot Guava Leaf / Plot 2 Soil'**
  String get historyRenameHint;

  /// No description provided for @resultListenReport.
  ///
  /// In en, this message translates to:
  /// **'Listen to Report'**
  String get resultListenReport;

  /// No description provided for @resultStopAudio.
  ///
  /// In en, this message translates to:
  /// **'Stop Audio'**
  String get resultStopAudio;

  /// No description provided for @resultListenDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Listen to Diagnosis'**
  String get resultListenDiagnosis;

  /// No description provided for @soilWhatReportMeans.
  ///
  /// In en, this message translates to:
  /// **'What Your Soil Report Means'**
  String get soilWhatReportMeans;

  /// No description provided for @soilTechnicalDetails.
  ///
  /// In en, this message translates to:
  /// **'Technical / Scientist Details (SHAP)'**
  String get soilTechnicalDetails;

  /// No description provided for @imageCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get imageCrop;

  /// No description provided for @farmPlannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Farm Planner'**
  String get farmPlannerTitle;

  /// No description provided for @farmPlannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Local weather, crop calendar, and pest guidance for your farm.'**
  String get farmPlannerSubtitle;

  /// No description provided for @farmPlannerOpen.
  ///
  /// In en, this message translates to:
  /// **'Open planner'**
  String get farmPlannerOpen;

  /// No description provided for @farmPlannerLoading.
  ///
  /// In en, this message translates to:
  /// **'Preparing your farm plan…'**
  String get farmPlannerLoading;

  /// No description provided for @farmPlannerLoadError.
  ///
  /// In en, this message translates to:
  /// **'We could not load your farm plan. Check your connection and try again.'**
  String get farmPlannerLoadError;

  /// No description provided for @farmPlannerRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get farmPlannerRetry;

  /// No description provided for @farmPlannerWeatherTitle.
  ///
  /// In en, this message translates to:
  /// **'Local weather alerts'**
  String get farmPlannerWeatherTitle;

  /// No description provided for @farmPlannerWeatherUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Forecast not available'**
  String get farmPlannerWeatherUnavailableTitle;

  /// No description provided for @farmPlannerWeatherUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment. Your crop calendar and pest guide are still available.'**
  String get farmPlannerWeatherUnavailableBody;

  /// No description provided for @farmPlannerWeatherNoLocation.
  ///
  /// In en, this message translates to:
  /// **'Add a village or city and district to your profile to get local weather.'**
  String get farmPlannerWeatherNoLocation;

  /// No description provided for @farmPlannerWeatherNotFound.
  ///
  /// In en, this message translates to:
  /// **'We could not match this saved location. Check the village, district, and state in your profile.'**
  String get farmPlannerWeatherNotFound;

  /// No description provided for @farmPlannerWeatherPrivacyNotice.
  ///
  /// In en, this message translates to:
  /// **'Approximate location (about 1 km) is sent to AgriAI and Open-Meteo for this forecast.'**
  String get farmPlannerWeatherPrivacyNotice;

  /// No description provided for @farmPlannerWeatherSource.
  ///
  /// In en, this message translates to:
  /// **'Weather data: Open-Meteo.com · CC BY 4.0'**
  String get farmPlannerWeatherSource;

  /// No description provided for @farmPlannerWeatherUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get farmPlannerWeatherUpdated;

  /// No description provided for @farmPlannerSavedDataNotice.
  ///
  /// In en, this message translates to:
  /// **'Showing saved planner details. Tap refresh to check for updates.'**
  String get farmPlannerSavedDataNotice;

  /// No description provided for @farmPlannerWeatherNow.
  ///
  /// In en, this message translates to:
  /// **'Current conditions'**
  String get farmPlannerWeatherNow;

  /// No description provided for @farmPlannerWeatherOutlook.
  ///
  /// In en, this message translates to:
  /// **'3-day outlook'**
  String get farmPlannerWeatherOutlook;

  /// No description provided for @farmPlannerWeatherHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get farmPlannerWeatherHigh;

  /// No description provided for @farmPlannerWeatherLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get farmPlannerWeatherLow;

  /// No description provided for @farmPlannerWeatherRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get farmPlannerWeatherRain;

  /// No description provided for @farmPlannerWeatherWind.
  ///
  /// In en, this message translates to:
  /// **'Wind'**
  String get farmPlannerWeatherWind;

  /// No description provided for @farmPlannerWeatherHumidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get farmPlannerWeatherHumidity;

  /// No description provided for @farmPlannerWeatherFeelsLike.
  ///
  /// In en, this message translates to:
  /// **'Feels like'**
  String get farmPlannerWeatherFeelsLike;

  /// No description provided for @farmPlannerCopySource.
  ///
  /// In en, this message translates to:
  /// **'Copy source link'**
  String get farmPlannerCopySource;

  /// No description provided for @farmPlannerSourceCopied.
  ///
  /// In en, this message translates to:
  /// **'Source link copied'**
  String get farmPlannerSourceCopied;

  /// No description provided for @farmPlannerLocation.
  ///
  /// In en, this message translates to:
  /// **'Saved farm location'**
  String get farmPlannerLocation;

  /// No description provided for @farmPlannerCalendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop calendar'**
  String get farmPlannerCalendarTitle;

  /// No description provided for @farmPlannerSeasonNote.
  ///
  /// In en, this message translates to:
  /// **'Season timing can vary by district, variety, and rainfall. Confirm important dates locally.'**
  String get farmPlannerSeasonNote;

  /// No description provided for @farmPlannerCurrentMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get farmPlannerCurrentMonth;

  /// No description provided for @farmPlannerPestTitle.
  ///
  /// In en, this message translates to:
  /// **'Pest and disease watch'**
  String get farmPlannerPestTitle;

  /// No description provided for @farmPlannerWeeklyCheck.
  ///
  /// In en, this message translates to:
  /// **'Weekly field check'**
  String get farmPlannerWeeklyCheck;

  /// No description provided for @farmPlannerSigns.
  ///
  /// In en, this message translates to:
  /// **'Signs to look for'**
  String get farmPlannerSigns;

  /// No description provided for @farmPlannerWhatToDo.
  ///
  /// In en, this message translates to:
  /// **'Practical next steps'**
  String get farmPlannerWhatToDo;

  /// No description provided for @farmPlannerSources.
  ///
  /// In en, this message translates to:
  /// **'Source guidance'**
  String get farmPlannerSources;

  /// No description provided for @farmPlannerSelectCrop.
  ///
  /// In en, this message translates to:
  /// **'Choose a saved crop'**
  String get farmPlannerSelectCrop;

  /// No description provided for @farmPlannerLatestDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Recent diagnosis for this crop'**
  String get farmPlannerLatestDiagnosis;

  /// No description provided for @farmPlannerNoCrop.
  ///
  /// In en, this message translates to:
  /// **'Add a supported crop in your profile to personalize this planner.'**
  String get farmPlannerNoCrop;

  /// No description provided for @locationAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Use your farm area'**
  String get locationAccessTitle;

  /// No description provided for @locationAccessMessage.
  ///
  /// In en, this message translates to:
  /// **'AgriAI needs foreground location access to show local weather, the crop calendar, and pest guidance. Your approximate location (about 1 km) is sent to AgriAI and Open-Meteo for the forecast. It is not saved to your farmer profile. If you cancel or deny access, planner details will not be loaded.'**
  String get locationAccessMessage;

  /// No description provided for @locationPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Location permission needed'**
  String get locationPermissionTitle;

  /// No description provided for @locationPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'Allow location while using AgriAI to load your local farm planner. You can try again whenever you open this feature.'**
  String get locationPermissionMessage;

  /// No description provided for @locationPermissionSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow location in Settings'**
  String get locationPermissionSettingsTitle;

  /// No description provided for @locationPermissionSettingsMessage.
  ///
  /// In en, this message translates to:
  /// **'Location access was previously blocked. Open AgriAI app settings, allow location while using the app, then return and tap Try again.'**
  String get locationPermissionSettingsMessage;

  /// No description provided for @locationServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on device location'**
  String get locationServicesTitle;

  /// No description provided for @locationServicesMessage.
  ///
  /// In en, this message translates to:
  /// **'Device location is turned off. Turn it on to load local planner details. AgriAI will not fetch them if you cancel.'**
  String get locationServicesMessage;

  /// No description provided for @locationCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get locationCancel;

  /// No description provided for @locationContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get locationContinue;

  /// No description provided for @locationTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get locationTryAgain;

  /// No description provided for @locationEnableGps.
  ///
  /// In en, this message translates to:
  /// **'Turn on location'**
  String get locationEnableGps;

  /// No description provided for @locationOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open app settings'**
  String get locationOpenSettings;

  /// No description provided for @farmReminderPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow farm reminders'**
  String get farmReminderPermissionTitle;

  /// No description provided for @farmReminderPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'AgriAI can remind you about field checks, pest follow-ups, and irrigation at the time you choose. Reminders use your device’s notification sound and vibration settings.'**
  String get farmReminderPermissionBody;

  /// No description provided for @farmReminderLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get farmReminderLater;

  /// No description provided for @farmReminderEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get farmReminderEnable;

  /// No description provided for @farmReminderPestCheck.
  ///
  /// In en, this message translates to:
  /// **'Pest check'**
  String get farmReminderPestCheck;

  /// No description provided for @farmReminderIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Irrigation'**
  String get farmReminderIrrigation;

  /// No description provided for @farmReminderCustom.
  ///
  /// In en, this message translates to:
  /// **'Other task'**
  String get farmReminderCustom;

  /// No description provided for @farmReminderFieldCheck.
  ///
  /// In en, this message translates to:
  /// **'Field check'**
  String get farmReminderFieldCheck;

  /// No description provided for @farmReminderAdd.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get farmReminderAdd;

  /// No description provided for @farmReminderEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit reminder'**
  String get farmReminderEdit;

  /// No description provided for @farmReminderTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get farmReminderTaskTitle;

  /// No description provided for @farmReminderTaskHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Check leaves'**
  String get farmReminderTaskHint;

  /// No description provided for @farmReminderTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a reminder title'**
  String get farmReminderTitleRequired;

  /// No description provided for @farmReminderCategory.
  ///
  /// In en, this message translates to:
  /// **'Task type'**
  String get farmReminderCategory;

  /// No description provided for @farmReminderCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop (optional)'**
  String get farmReminderCrop;

  /// No description provided for @farmReminderLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device. Notifications can appear while AgriAI is closed.'**
  String get farmReminderLocalOnly;

  /// No description provided for @farmReminderChooseFuture.
  ///
  /// In en, this message translates to:
  /// **'Choose a time in the future for this reminder.'**
  String get farmReminderChooseFuture;

  /// No description provided for @farmReminderNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'{crop} farm reminder'**
  String farmReminderNotificationTitle(String crop);

  /// No description provided for @farmReminderNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'It’s time to: {task}'**
  String farmReminderNotificationBody(String task);

  /// No description provided for @farmReminderYourFarm.
  ///
  /// In en, this message translates to:
  /// **'Your farm'**
  String get farmReminderYourFarm;

  /// No description provided for @farmReminderSaved.
  ///
  /// In en, this message translates to:
  /// **'Reminder saved and notification scheduled.'**
  String get farmReminderSaved;

  /// No description provided for @farmReminderSavedWithoutNotification.
  ///
  /// In en, this message translates to:
  /// **'Reminder saved. Turn on notifications to receive an alert.'**
  String get farmReminderSavedWithoutNotification;

  /// No description provided for @farmReminderOneDayBefore.
  ///
  /// In en, this message translates to:
  /// **'Remind me one day before'**
  String get farmReminderOneDayBefore;

  /// No description provided for @farmReminderOneDayBeforeHint.
  ///
  /// In en, this message translates to:
  /// **'Get one extra alert a day earlier.'**
  String get farmReminderOneDayBeforeHint;

  /// No description provided for @farmReminderDayBeforeBody.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow: {task}'**
  String farmReminderDayBeforeBody(String task);

  /// No description provided for @farmReminderPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are still off. Allow AgriAI notifications in app settings.'**
  String get farmReminderPermissionDenied;

  /// No description provided for @farmReminderPermissionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not enable notifications. Please try again from app settings.'**
  String get farmReminderPermissionFailed;

  /// No description provided for @farmReminderScheduleFailed.
  ///
  /// In en, this message translates to:
  /// **'Reminder saved, but its alert could not be scheduled. Check notification settings and try again.'**
  String get farmReminderScheduleFailed;

  /// No description provided for @farmReminderCalendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Farm reminders'**
  String get farmReminderCalendarTitle;

  /// No description provided for @farmReminderNotificationsOn.
  ///
  /// In en, this message translates to:
  /// **'Device notifications are on'**
  String get farmReminderNotificationsOn;

  /// No description provided for @farmReminderNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications to receive reminders'**
  String get farmReminderNotificationsOff;

  /// No description provided for @farmReminderEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan your next field task'**
  String get farmReminderEmptyTitle;

  /// No description provided for @farmReminderEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a reminder for a field check, pest follow-up, or irrigation.'**
  String get farmReminderEmptyBody;

  /// No description provided for @farmReminderCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get farmReminderCompleted;

  /// No description provided for @farmReminderOverdue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get farmReminderOverdue;

  /// No description provided for @farmReminderSnooze.
  ///
  /// In en, this message translates to:
  /// **'Move to tomorrow morning'**
  String get farmReminderSnooze;

  /// No description provided for @farmReminderDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete reminder?'**
  String get farmReminderDeleteTitle;

  /// No description provided for @farmReminderDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete “{task}” and its scheduled notification?'**
  String farmReminderDeleteMessage(String task);

  /// No description provided for @farmPlannerLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'AgriAI could not get a location fix. Check that Location and Wi-Fi are on, then try again.'**
  String get farmPlannerLocationUnavailable;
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
      <String>['en', 'gu', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
