// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AgriAI Diagnostic';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonMenu => 'Menu';

  @override
  String get commonNext => 'Next';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonMore => 'More options';

  @override
  String get commonViewReport => 'View Diagnostic PDF Report';

  @override
  String get navHome => 'Dashboard';

  @override
  String get navDisease => 'Leaf Vision';

  @override
  String get navIntegrated => 'Integrated Advisory';

  @override
  String get chatTitle => 'Chat with AgriAI';

  @override
  String get chatThinking => 'AgriAI is thinking...';

  @override
  String get chatSubtitle =>
      'Get practical answers about crop health and farm care.';

  @override
  String get chatWelcomeTitle => 'Your farming assistant';

  @override
  String get chatWelcomeGreeting =>
      'Hello! Welcome to AgriAI Chat. How can I help you today?';

  @override
  String get chatWelcomeBody =>
      'Ask a question in English, Gujarati, or Hindi. Answers are grounded in AgriAI\'s crop and soil knowledge.';

  @override
  String get chatTryAsking => 'Try asking';

  @override
  String get chatSuggestionDisease => 'How can I identify a leaf disease?';

  @override
  String get chatSuggestionSoil => 'What should I do about poor soil health?';

  @override
  String get chatSuggestionCropCare => 'How can I improve my crop yield?';

  @override
  String get chatInputHint => 'Ask about your crop...';

  @override
  String get chatNewConversation => 'Start a new chat';

  @override
  String get chatConnectionRequired =>
      'Connect to the AgriAI server before chatting. Sign in or create an account to continue.';

  @override
  String get chatSignIn => 'Sign in';

  @override
  String get chatCreateAccount => 'Create account';

  @override
  String chatResponseFailed(Object details) {
    return 'Message couldn\'t be sent: $details';
  }

  @override
  String get chatSources => 'Knowledge sources';

  @override
  String get navNotes => 'Field Notes';

  @override
  String get navMarketPrices => 'Mandi Prices';

  @override
  String get notesTitle => 'Field Notes';

  @override
  String get notesSyncNow => 'Sync notes';

  @override
  String get notesNew => 'New note';

  @override
  String get notesSaveAs => 'Save as a note';

  @override
  String get notesSavedToast => 'Note saved on this device.';

  @override
  String get notesSaveFailed => 'Could not save the note. Please try again.';

  @override
  String get notesDelete => 'Delete note';

  @override
  String get notesDeleteConfirm => 'This note and its photos will be removed.';

  @override
  String get notesEmptyTitle => 'Keep a note from the field';

  @override
  String get notesEmptyBody =>
      'Speak or write what you noticed, and add a photo when it helps.';

  @override
  String get notesSynced => 'Notes are synced to your account.';

  @override
  String get notesSyncPending => 'Saved on this device. Waiting to sync.';

  @override
  String get notesEdit => 'Edit note';

  @override
  String get notesTitleField => 'Note title';

  @override
  String get notesTitleHint => 'For example, spots on wheat leaves';

  @override
  String get notesTranscriptField => 'What did you notice?';

  @override
  String get notesTranscriptHint =>
      'Describe the crop, symptoms, or field conditions.';

  @override
  String get notesSpeechUnavailable =>
      'Voice typing is unavailable on this device.';

  @override
  String get notesSpeak => 'Add by speaking';

  @override
  String get notesStopSpeaking => 'Stop listening';

  @override
  String get notesTakePhoto => 'Take photo';

  @override
  String get notesChoosePhoto => 'Choose photo';

  @override
  String get notesPhotoFailed => 'Could not load that photo. Please try again.';

  @override
  String get notesPhotoTitle => 'Photo';

  @override
  String get notesPhotoDownload => 'Save to device';

  @override
  String get notesPhotoSaved => 'Image saved to your gallery.';

  @override
  String get notesPhotoSaveFailed =>
      'Could not save the image. Please try again.';

  @override
  String get notesPrivateHint =>
      'Your notes and photos are visible only to your signed-in account.';

  @override
  String get marketPricesTitle => 'Mandi Prices';

  @override
  String get marketPricesSubtitle => 'Check recent crop prices at markets';

  @override
  String get marketPricesSearch => 'Search crop, market, or district';

  @override
  String get marketPricesLoading => 'Loading market prices…';

  @override
  String get marketPricesError =>
      'Market prices could not be loaded. Check your connection and try again.';

  @override
  String get marketPricesEmpty => 'No market prices are available right now.';

  @override
  String get marketPricesNoMatches => 'No prices match your search.';

  @override
  String get marketPricesRefresh => 'Refresh prices';

  @override
  String get marketPricesUpdated => 'Updated';

  @override
  String get marketPricesModal => 'Modal price';

  @override
  String get marketPricesRange => 'Min–max';

  @override
  String get marketPricesDate => 'Price date';

  @override
  String get marketPricesRetry => 'Try again';

  @override
  String get marketPricesSource => 'Public market prices from Farmer.in';

  @override
  String get soilLabFindButton => 'Find soil lab';

  @override
  String get soilLabTitle => 'Soil testing laboratories';

  @override
  String get soilLabSearchHint => 'Search by lab, city, or district';

  @override
  String get soilLabAllGujarat => 'All Gujarat';

  @override
  String get soilLabLoadFailed => 'Could not load the laboratory directory.';

  @override
  String get soilLabNoDistrictMatch =>
      'No laboratory was found in your saved district. Choose All Gujarat to view more.';

  @override
  String get soilLabNoResults => 'No laboratories match this search.';

  @override
  String get soilLabVerifyNotice =>
      'Directory details may change. Please confirm before travelling.';

  @override
  String get soilLabPincode => 'PIN';

  @override
  String get soilLabPhone => 'Phone';

  @override
  String get soilLabCopyLocation => 'Copy location';

  @override
  String get soilLabLocationCopied => 'Location copied';

  @override
  String get navHistory => 'History';

  @override
  String get navProfile => 'Farmer Profile';

  @override
  String get navSettings => 'Settings';

  @override
  String get navHelp => 'Help & Agronomy';

  @override
  String get onboardingTitle1 => 'Precision Leaf Disease Vision';

  @override
  String get onboardingDesc1 =>
      'State-of-the-art CNN vision diagnosing 40 crop disease classes across Guava, Papaya, Brinjal, Castor, and Cumin with Grad-CAM heatmap explainability.';

  @override
  String get onboardingTitle2 => 'Soil Health & SHAP Analytics';

  @override
  String get onboardingDesc2 =>
      'XGBoost soil health intelligence evaluating 23 physicochemical and spectral sensor parameters with local SHAP feature attributions.';

  @override
  String get onboardingTitle3 => 'Multimodal Cross-Synthesis';

  @override
  String get onboardingDesc3 =>
      'Synthesizes vision pathologies and soil deficits using 122 expert agronomic rules to prescribe targeted fertilizers and plant protections.';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get langEnglish => 'English';

  @override
  String get langHindi => 'हिन्दी (Hindi)';

  @override
  String get langGujarati => 'ગુજરાતી (Gujarati)';

  @override
  String get dashboardTitle => 'AgriAI Farm Portal';

  @override
  String get dashboardViewAll => 'View All';

  @override
  String get cropGuava => 'Guava (Psidium guajava)';

  @override
  String get cropPapaya => 'Papaya (Carica papaya)';

  @override
  String get cropBrinjal => 'Brinjal (Solanum melongena)';

  @override
  String get cropCastor => 'Castor (Ricinus communis)';

  @override
  String get cropCumin => 'Cumin (Cuminum cyminum)';

  @override
  String get diseaseRunInference => 'Check leaf health';

  @override
  String get soilScreenTitle => 'Soil Health & Nutrient Analysis';

  @override
  String get soilSelectCrop => 'Select Cultivated Crop';

  @override
  String get soilPh => 'Soil pH';

  @override
  String get soilConductivity => 'Conductivity (µS/cm)';

  @override
  String get soilNitrogen => 'Nitrogen (N) kg/ha';

  @override
  String get soilPhosphorus => 'Phosphorus (P) kg/ha';

  @override
  String get soilPotassium => 'Potassium (K) kg/ha';

  @override
  String get soilCopper => 'Copper (Cu) ppm';

  @override
  String get soilFerrous => 'Ferrous/Iron (Fe) ppm';

  @override
  String get soilManganese => 'Manganese (Mn) ppm';

  @override
  String get soilSulphur => 'Sulphur (S) ppm';

  @override
  String get soilZinc => 'Zinc (Zn) ppm';

  @override
  String get soilLai => 'Leaf Area Index (LAI)';

  @override
  String get soilTii => 'Thermal Infrared Index (TII)';

  @override
  String get soilAri => 'Anthocyanin Reflectance (ARI)';

  @override
  String get soilRbi => 'Red-Blue Index (RBI)';

  @override
  String get soilCri => 'Carotenoid Reflectance (CRI)';

  @override
  String get soilFai => 'Foliar Absorption Index (FAI)';

  @override
  String get soilMri => 'Moisture Reflectance (MRI)';

  @override
  String get soilHci => 'Humic Composition Index (HCI)';

  @override
  String get soilCnRatio => 'C/N Ratio';

  @override
  String get soilResultTitle => 'Soil Health Prediction';

  @override
  String get soilStatusHealthy => 'Healthy Soil Condition';

  @override
  String get soilStatusUnhealthy => 'Unhealthy Soil Condition';

  @override
  String get soilStatusInconclusive => 'Inconclusive — lab review needed';

  @override
  String soilInconclusiveHelp(Object features) {
    return 'These readings fall outside the model\'s training data: $features. The model cannot provide a reliable Healthy/Unhealthy result. Please confirm them with a soil laboratory.';
  }

  @override
  String soilInconclusiveSpeech(Object crop) {
    return 'Soil report for $crop. The model cannot give a reliable result for these readings. Please confirm them with a soil laboratory.';
  }

  @override
  String soilResultSpeechSummary(
    Object crop,
    Object status,
    Object probability,
  ) {
    return 'Soil report for $crop. Overall status is $status, with $probability percent health score.';
  }

  @override
  String soilInsightFeatureValue(Object feature, Object value, Object unit) {
    return '$feature: $value $unit';
  }

  @override
  String get soilBadgeHigh => 'High ⚠';

  @override
  String get soilBadgeLow => 'Low ⬇';

  @override
  String get soilBadgeOptimal => 'Optimal ✓';

  @override
  String get soilBadgeAcidicLow => 'Acidic (Low) ⬇';

  @override
  String get soilBadgeAlkalineHigh => 'Alkaline (High) ⚠';

  @override
  String get soilBadgeCheck => 'Check ⚠';

  @override
  String get soilAdviceEcHigh =>
      'High salt blocks nutrient uptake — flush with clean water or apply gypsum.';

  @override
  String get soilAdviceEcLow =>
      'Very low dissolved salts — apply balanced organic compost or NPK.';

  @override
  String get soilAdviceEcOptimal =>
      'Salt level is safe for healthy root growth.';

  @override
  String get soilAdvicePhLow =>
      'Soil is acidic — apply agricultural lime to balance pH.';

  @override
  String get soilAdvicePhHigh =>
      'Soil is alkaline — apply gypsum or organic manure.';

  @override
  String get soilAdvicePhOptimal =>
      'pH is in the ideal range for nutrient absorption.';

  @override
  String get soilAdviceNitrogenLow =>
      'Low nitrogen — apply urea or nitrogen-rich organic compost.';

  @override
  String get soilAdviceNitrogenHigh =>
      'Excess nitrogen — reduce urea to avoid leafy overgrowth.';

  @override
  String get soilAdviceNitrogenOptimal =>
      'Nitrogen level supports healthy vegetative growth.';

  @override
  String get soilAdvicePhosphorusLow =>
      'Low phosphorus — apply DAP or SSP near the root zone.';

  @override
  String get soilAdvicePhosphorusOptimal =>
      'Phosphorus is sufficient for strong root development.';

  @override
  String get soilAdvicePotassiumLow =>
      'Low potassium — apply MOP/SOP to improve fruit quality and disease resistance.';

  @override
  String get soilAdvicePotassiumOptimal =>
      'Potassium supports water balance and crop resilience.';

  @override
  String get soilAdviceSulphurLow =>
      'Low sulphur — apply elemental sulphur or gypsum.';

  @override
  String get soilAdviceSulphurOptimal =>
      'Sulphur level is adequate for protein and oil synthesis.';

  @override
  String get soilAdviceZincLow =>
      'Zinc deficiency — apply zinc sulphate (ZnSO4) soil or foliar spray.';

  @override
  String get soilAdviceZincOptimal => 'Zinc is in the healthy range.';

  @override
  String get soilAdviceIronLow =>
      'Iron deficiency — apply ferrous sulphate (FeSO4) with organic matter.';

  @override
  String get soilAdviceIronOptimal =>
      'Iron level is sufficient for chlorophyll production.';

  @override
  String get soilAdviceGenericOptimal => 'Within acceptable range.';

  @override
  String get soilAdviceGenericCheck =>
      'Consider soil amendment for this parameter.';

  @override
  String get integratedScreenTitle => 'Multimodal Decision Advisory';

  @override
  String get integratedSummary => 'Agronomic Synthesis Narrative';

  @override
  String get integratedAdvisory => 'Farmer Field Advisory';

  @override
  String get historyScreenTitle => 'Diagnostic Archives';

  @override
  String get historyAllCrops => 'All Crops';

  @override
  String get profileScreenTitle => 'Farmer Profile & Plot Info';

  @override
  String get profileFarmerName => 'Farmer Name';

  @override
  String get profileFarmLocation => 'Farm Location / Village';

  @override
  String get profileTotalArea => 'Total Acreage (Acres)';

  @override
  String get profileSaveSuccess => 'Profile updated successfully';

  @override
  String get profileMyReports => 'My Reports';

  @override
  String get profileMyReportsSubtitle =>
      'View and download your diagnostic PDFs';

  @override
  String get profileReportsTitle => 'My Diagnostic Reports';

  @override
  String get profileReportsEmpty =>
      'No downloadable reports yet. Run an integrated soil and image diagnosis to create one.';

  @override
  String get profileReportsLoginRequired =>
      'Sign in with an online farmer account to view your personal reports.';

  @override
  String get profileReportsError =>
      'Could not load your reports. Check your connection and try again.';

  @override
  String get settingsScreenTitle => 'System Settings & Connection';

  @override
  String get settingsApiUrl => 'Backend Server Base URL';

  @override
  String get settingsApiHint =>
      'Android emulator: http://10.0.2.2:8000/api; phone on same Wi-Fi: use your laptop\'s LAN IP; public servers require HTTPS';

  @override
  String get settingsSecurityNotice =>
      'Use HTTP only on a trusted local/private network; public servers require HTTPS. HTTP credentials are unencrypted.';

  @override
  String get settingsInvalidUrl =>
      'Enter a valid server URL. HTTP is allowed only for local/private hosts; use HTTPS for public servers.';

  @override
  String get settingsLanguage => 'Application Language';

  @override
  String get settingsTheme => 'Dark Mode Theme';

  @override
  String get settingsConnOnline => 'Connected to AgriAI Backend Server';

  @override
  String get settingsConnOffline => 'Cannot reach AgriAI Backend Server';

  @override
  String get authWelcomeTitle => 'Welcome to AgriAI';

  @override
  String get authWelcomeSubtitle => 'Sign in to continue';

  @override
  String get authEmailLabel => 'Email address';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authRememberMe => 'Remember me';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authLogin => 'Login';

  @override
  String get authNoAccount => 'Don\'t have an account?';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authRegisterTitle => 'Create your account';

  @override
  String get authFullName => 'Full name';

  @override
  String get authMobile => 'WhatsApp number';

  @override
  String get authWhatsappOptIn =>
      'I agree to receive my registration confirmation and diagnostic reports on WhatsApp.';

  @override
  String get profileWhatsappNotifications => 'WhatsApp notifications';

  @override
  String get profileWhatsappNotificationsDescription =>
      'Allow AgriAI to send registration confirmations and diagnostic PDFs to this number.';

  @override
  String get pdfWhatsAppConsentRequired =>
      'Enable WhatsApp notifications in your profile before sending reports.';

  @override
  String get pdfWhatsAppSetupRequired =>
      'Add a WhatsApp number and enable report delivery in your profile first.';

  @override
  String pdfWhatsAppConfirm(Object crop, Object sampleId, Object number) {
    return 'Send the diagnostic PDF for $crop (Sample $sampleId) to WhatsApp number $number?';
  }

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String get authState => 'State';

  @override
  String get authDistrict => 'District (optional)';

  @override
  String get authVillageCity => 'Village / City (optional)';

  @override
  String get authCountry => 'Country';

  @override
  String get authCountryRequired => 'Please enter your country.';

  @override
  String get authAlreadyAccount => 'Already have an account?';

  @override
  String get authPasswordRequirements =>
      'At least 8 characters with uppercase, lowercase, and a number.';

  @override
  String get authEmailRequired => 'Please enter your email address.';

  @override
  String get authEmailInvalid => 'Please enter a valid email address.';

  @override
  String get authPasswordRequired => 'Password is required.';

  @override
  String get authNameRequired => 'Please enter your name.';

  @override
  String get authMobileInvalid => 'Please enter a valid mobile number.';

  @override
  String get authStateRequired => 'Please enter your state.';

  @override
  String get authPasswordsMismatch => 'Passwords do not match.';

  @override
  String get authPasswordWeak =>
      'Use at least 8 characters, including uppercase, lowercase, and a number.';

  @override
  String get authAccountExists => 'An account with this email already exists.';

  @override
  String get authMobileExists =>
      'An account with this mobile number already exists.';

  @override
  String get authInvalidCredentials => 'Invalid email or password.';

  @override
  String get authNetworkError =>
      'Network connection failed. Check your connection and server address.';

  @override
  String get authSomethingWrong => 'Something went wrong. Please try again.';

  @override
  String get authRegistrationSuccess => 'Account created. Sign in to continue.';

  @override
  String get authRegistrationSuccessWhatsapp =>
      'Account created and WhatsApp confirmation sent. Sign in to continue.';

  @override
  String get authRegistrationSuccessWhatsAppPending =>
      'Account created, but the WhatsApp confirmation could not be sent. Sign in to continue.';

  @override
  String get authLoading => 'Signing in...';

  @override
  String get authSecureConnectionRequired =>
      'HTTP sign-in is allowed only for local/private hosts. Use HTTPS for public servers.';

  @override
  String get authRegistering => 'Creating your account...';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authForgotTitle => 'Reset password';

  @override
  String get authForgotDescription =>
      'Enter the email address linked to your AgriAI account. If it exists, we will send a reset code.';

  @override
  String get authResetCodeDescription =>
      'Enter the 8-digit code sent to your email and choose a new password.';

  @override
  String get authResetCodeLabel => '8-digit reset code';

  @override
  String get authResetSubmit => 'Request password reset';

  @override
  String get authResetConfirm => 'Reset password';

  @override
  String get authResetResend => 'Resend code';

  @override
  String get authResetCodeSent =>
      'If an account exists for this address, a reset code will be sent.';

  @override
  String get authResetInvalidCode =>
      'The reset code is invalid or expired. Request a new code and try again.';

  @override
  String get authResetSuccess =>
      'Password changed. You can now sign in with your new password.';

  @override
  String get authResetNotConfigured =>
      'Password reset is not configured on this server yet. No email was sent.';

  @override
  String get authEmailUnavailable =>
      'Email could not be delivered. Please try again later.';

  @override
  String get authLogout => 'Log out';

  @override
  String get authLogoutConfirmMessage =>
      'Are you sure you want to log out of AgriAI?';

  @override
  String get authLanguageSelectionLabel => 'Select language';

  @override
  String get profileState => 'State';

  @override
  String get profileDistrict => 'District';

  @override
  String get profileFarmName => 'Farm name';

  @override
  String get profileCrops => 'Crops cultivated';

  @override
  String get profileOtherCrops => 'Other crops (comma-separated)';

  @override
  String get profileIrrigation => 'Irrigation method';

  @override
  String get profileExperience => 'Farming experience (years)';

  @override
  String get profileRequired => 'This field is required.';

  @override
  String get profileAreaInvalid => 'Enter a valid farm size.';

  @override
  String get profileSaveError =>
      'Could not save your profile. Please try again.';

  @override
  String get commonRequired => 'Required';

  @override
  String get commonEnterNumber => 'Enter a number';

  @override
  String get commonUnknown => 'Unknown';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String dashboardWelcomeFarmer(Object farmerName) {
    return 'Welcome, $farmerName!';
  }

  @override
  String get dashboardDiagnosticTools => 'Diagnostic AI Tools';

  @override
  String get dashboardWeatherSetup => 'Set up local weather';

  @override
  String get dashboardWeatherSetupSubtitle =>
      'See today’s conditions and useful alerts.';

  @override
  String get dashboardWeatherToday => 'Weather today';

  @override
  String get resultViewCareSteps => 'View care steps';

  @override
  String get resultViewFertilizerPlan => 'View fertilizer plan';

  @override
  String get resultAskAgriai => 'Ask AgriAI';

  @override
  String get resultOpenPdf => 'Open / download PDF';

  @override
  String get resultSavedToHistory => 'Saved to your history';

  @override
  String get leafStagePreparingImage => 'Preparing image';

  @override
  String get leafStageCheckingLeaf => 'Checking leaf';

  @override
  String get leafStagePreparingResult => 'Preparing result';

  @override
  String get dashboardLeafTool => 'Leaf Disease Vision Detection';

  @override
  String get dashboardLeafToolDesc =>
      'Deep CNN vision classification across 40 pathological classes with Grad-CAM heatmaps.';

  @override
  String get dashboardSoilTool => 'Soil Health & SHAP Analytics';

  @override
  String get dashboardSoilToolDesc =>
      'Evaluate physicochemical and spectral sensor features using XGBoost decision trees.';

  @override
  String get dashboardAdvisoryTool => 'Full Multimodal Decision Advisory';

  @override
  String get dashboardAdvisoryToolDesc =>
      'Combine leaf disease predictions and soil intelligence to generate unified agricultural recommendations.';

  @override
  String get dashboardSupportedModels => 'Supported Crop Models';

  @override
  String get dashboardRecentFieldDiagnoses => 'Recent Field Diagnoses';

  @override
  String get dashboardArchives => 'Archives';

  @override
  String get dashboardEmptyHistory =>
      'No diagnosis records yet. Try running Leaf Disease Vision or Multimodal Advisory!';

  @override
  String get diseaseTargetCrop => 'Target Cultivated Crop:';

  @override
  String get diseaseStepCrop => 'Choose crop';

  @override
  String get diseaseStepPhoto => 'Add leaf photo';

  @override
  String get diseaseStepAnalyze => 'Get result';

  @override
  String diseaseInferenceError(Object details) {
    return 'Inference error: $details';
  }

  @override
  String get diseaseRunningInference =>
      'Checking your leaf for signs of disease…';

  @override
  String get diseaseTopThree => 'Top-3 Candidate Predictions';

  @override
  String get diseaseProtectionRemedy => 'View Prescribed Protection Remedy';

  @override
  String diseaseCropConfidence(Object crop, Object confidence) {
    return 'Crop: $crop  •  Confidence: $confidence%';
  }

  @override
  String soilAnalysisError(Object details) {
    return 'Soil analysis error: $details';
  }

  @override
  String get soilResetDefaults => 'Reset Defaults';

  @override
  String get soilHealthyPreset => 'Healthy sample';

  @override
  String get soilSalinityPreset => 'Salinity case';

  @override
  String get soilStartWithSample =>
      'Start with a sample or enter your own soil readings.';

  @override
  String get soilChemistrySection => 'Nutrients & soil chemistry';

  @override
  String get soilChemistryDescription =>
      'Enter pH, conductivity, and the main nutrients from your soil test.';

  @override
  String get soilMicronutrientsDescription =>
      'Enter measured concentrations in ppm.';

  @override
  String get soilAnalyzing => 'Evaluating soil health…';

  @override
  String get soilAnalyze => 'Analyze soil health';

  @override
  String get soilAssessment => 'Soil health assessment';

  @override
  String get soilAssessmentDescription =>
      'Enter the 10 measurements from your soil test. Use the units shown beside each field.';

  @override
  String soilStatusLabel(Object status) {
    return 'Soil status: $status';
  }

  @override
  String soilCropHealthyProbability(Object crop, Object probability) {
    return 'Crop: $crop  •  Healthy probability: $probability%';
  }

  @override
  String get soilShapExplanation =>
      'Impact of individual sensor readings on XGBoost soil health classification:';

  @override
  String get soilNoShapFeatures => 'No SHAP features generated.';

  @override
  String get soilAmendments => 'View Prescribed Soil Amendments';

  @override
  String integratedError(Object details) {
    return 'Multimodal synthesis error: $details';
  }

  @override
  String get integratedStepCrop => 'Choose your crop';

  @override
  String get integratedSameField => 'Same-field sample';

  @override
  String get integratedSameFieldHint =>
      'Enable when the leaf and soil readings come from the same plot.';

  @override
  String get integratedStepLeaf => 'Add a leaf photo';

  @override
  String get integratedStepSoil => 'Soil sensor readings';

  @override
  String get integratedReadingsHint =>
      'A representative set of 19 soil and spectral readings is included with this advisory.';

  @override
  String get integratedMoreReadings => '3 more soil readings';

  @override
  String get integratedCombining => 'Combining crop and soil data…';

  @override
  String get integratedGenerate => 'Generate integrated advisory';

  @override
  String get integratedIntroTitle => 'Integrated farm advisory';

  @override
  String get integratedIntroDescription =>
      'Combine leaf disease vision with soil intelligence for a single field-specific assessment.';

  @override
  String integratedSampleLabel(Object sampleId) {
    return 'Sample: $sampleId';
  }

  @override
  String integratedCropPaired(Object crop, Object paired) {
    return 'Crop: $crop  •  Paired: $paired';
  }

  @override
  String integratedRiskLabel(Object risk) {
    return '$risk Risk';
  }

  @override
  String get integratedGuardrailAlerts => 'Agronomic Guardrail Alerts';

  @override
  String get integratedFertilizerList =>
      'Prescribed Fertilizers & Soil Amendments';

  @override
  String integratedRateAdvisory(Object dosage, Object advisory) {
    return 'Rate: $dosage\nAdvisory: $advisory';
  }

  @override
  String imagePickerError(Object details) {
    return 'Could not open image picker. $details';
  }

  @override
  String get imageRemove => 'Remove photo';

  @override
  String get imageChooseAnother => 'Choose another';

  @override
  String get imageTakePhoto => 'Take photo';

  @override
  String get imageChooseGallery => 'Choose from gallery';

  @override
  String get imageOpening => 'Opening photos…';

  @override
  String get imageSelected => 'Selected leaf image';

  @override
  String get gradcamUnavailable =>
      'Grad-CAM heatmap not available for this prediction.';

  @override
  String get gradcamRenderFailed => 'Failed to render heatmap image.';

  @override
  String get gradcamLoadFailed => 'Unable to load heatmap image.';

  @override
  String get gradcamCompare => 'Compare';

  @override
  String get gradcamOriginal => 'Original';

  @override
  String get gradcamOnly => 'Heatmap';

  @override
  String get gradcamIntensity => 'Heatmap intensity:';

  @override
  String get gradcamHighInfluence => 'High pathological influence (lesion)';

  @override
  String get gradcamHealthyBackground => 'Healthy / leaf background';

  @override
  String get historyRefreshRecords => 'Refresh records';

  @override
  String get historyFilterCropLabel => 'Filter crop:';

  @override
  String get historyEmptyTitle => 'No diagnosis records found.';

  @override
  String get historyEmptyDescription =>
      'Perform a leaf or soil diagnosis to archive results.';

  @override
  String get historyDeleteTitle => 'Delete record';

  @override
  String historyDeleteMessage(Object sampleId) {
    return 'Delete diagnosis record $sampleId?';
  }

  @override
  String historyDateLabel(Object date) {
    return 'Date: $date';
  }

  @override
  String historyRiskLabel(Object risk) {
    return 'Risk: $risk';
  }

  @override
  String historyConfidenceLabel(Object confidence) {
    return 'Confidence: $confidence%';
  }

  @override
  String historySampleLabel(Object sampleId) {
    return 'Sample ID: $sampleId';
  }

  @override
  String historyLeafDiagnosis(Object diagnosis) {
    return 'Leaf diagnosis: $diagnosis';
  }

  @override
  String historySoilHealth(Object status) {
    return 'Soil health: $status';
  }

  @override
  String get historyAgronomicSynthesis => 'Agronomic synthesis';

  @override
  String get historyViewPdf => 'View PDF report';

  @override
  String get historyViewOfficialPdf => 'View Official Diagnostic PDF';

  @override
  String get pdfShareReport => 'Share report';

  @override
  String pdfCropRisk(Object crop, Object risk) {
    return 'Target crop: $crop  •  Risk: $risk';
  }

  @override
  String get pdfSummaryTitle => 'Agronomic Diagnostic Summary';

  @override
  String get pdfFallbackSummary =>
      'Comprehensive multimodal report generated by EfficientNetB0 CNN and XGBoost Soil models.';

  @override
  String get pdfEndpoint => 'Official Report Endpoint:';

  @override
  String get pdfBackendAvailable => 'Report available on backend database';

  @override
  String pdfOpening(Object url) {
    return 'Opening PDF document: $url';
  }

  @override
  String get pdfDownloadOpen => 'Download / Open Official PDF';

  @override
  String get pdfEmailReport => 'Send report on WhatsApp';

  @override
  String get pdfEmailSent => 'The report was sent to your WhatsApp number.';

  @override
  String get pdfEmailNotConfigured =>
      'WhatsApp delivery is not configured on this server.';

  @override
  String get pdfEmailFailed =>
      'The report could not be sent on WhatsApp. Please try again later.';

  @override
  String get prescriptionTitle => 'Prescription Details';

  @override
  String get prescriptionDefaultTitle => 'Intervention Remedy';

  @override
  String get prescriptionDefaultDosage => 'Standard dose';

  @override
  String get prescriptionDefaultAction => 'Prescribed Action';

  @override
  String get prescriptionDefaultAdvisory => 'Follow label recommendations.';

  @override
  String prescriptionCropCategory(Object crop, Object category) {
    return 'Crop: $crop  •  Category: $category';
  }

  @override
  String get prescriptionDosageTitle => 'Prescribed Dosage & Application Rate';

  @override
  String get prescriptionAdvisoryTitle => 'Agronomic Field Advisory';

  @override
  String get prescriptionRationaleTitle => 'Etiological Rationale';

  @override
  String get prescriptionPrecaution =>
      'Agronomist precaution: Always wear protective masks during application. Spray during early morning (6:00 - 9:00 AM) or late afternoon to avoid leaf scorching.';

  @override
  String get prescriptionGypsumCompost =>
      'Agricultural Gypsum / Organic Bio-Compost';

  @override
  String get prescriptionGypsumAcidifyingCompost =>
      'Agricultural Gypsum / Acidifying Organic Compost';

  @override
  String prescriptionBroadcastIncorporation(Object amount) {
    return '$amount kg/ha broadcast and incorporated into soil';
  }

  @override
  String prescriptionBroadcastFlush(Object amount) {
    return '$amount kg/ha broadcast with heavy irrigation flushing';
  }

  @override
  String get prescriptionCounterbalanceIons =>
      'Counterbalance soil ionic imbalances before planting.';

  @override
  String get prescriptionLeachSalts =>
      'Leach excessive soluble salts before applying mineral fertilizers.';

  @override
  String get prescriptionSuboptimalSoil =>
      'Sensor indices indicate sub-optimal soil condition.';

  @override
  String get prescriptionSalinityBarrier =>
      'Salinity osmotic barrier prevents root absorption.';

  @override
  String get prescriptionNoFertilizer => 'No fertilizer';

  @override
  String get prescriptionStopFertilizerIrrigate =>
      'Cease fertilizer application and irrigate';

  @override
  String get cropLibraryTitle => 'Crop Pathology Library';

  @override
  String get cropOptimalPh => 'Optimal pH';

  @override
  String get cropOptimalEc => 'Optimal EC';

  @override
  String get cropRecognizedConditions => 'Recognized Pathologies & Conditions:';

  @override
  String get cropDescriptionGuava =>
      'A valuable fruit crop that can be affected by rust, fungal infection, anthracnose, algal leaf spot, and nutrient deficiencies.';

  @override
  String get cropDescriptionPapaya =>
      'A fast-growing tropical fruit crop that can be affected by Cercospora and anthracnose, bacterial leaf spot, black spot, leaf curl, mosaic, and nutrient deficiencies.';

  @override
  String get cropDescriptionBrinjal =>
      'A widely grown vegetable crop that can be affected by leaf spot, leaf curl, little leaf, mosaic, wilt, pest damage, and nutrient deficiencies.';

  @override
  String get cropDescriptionCastor =>
      'An important oilseed crop that can be affected by wilt, Alternaria and bacterial leaf blight, Cercospora leaf spot, pests, and potassium deficiency.';

  @override
  String get cropDescriptionCumin =>
      'A valuable spice crop that can be affected by wilt, powdery mildew, Alternaria blight, and insect damage.';

  @override
  String get languageChooseTitle => 'Choose Language';

  @override
  String get languagePreferred => 'Select Preferred Language';

  @override
  String get languageDescription =>
      'AgriAI provides native multilingual crop diagnostic reports, prescriptions, and voice-ready text.';

  @override
  String get languageEnglishSubtitle => 'Default international format';

  @override
  String get languageHindiSubtitle =>
      'Comprehensive agricultural guidance in Hindi';

  @override
  String get languageGujaratiSubtitle =>
      'Farmer-friendly regional guidance in Gujarati';

  @override
  String get languageConfirm => 'Confirm & Continue';

  @override
  String get settingsTestSuccess =>
      'Successfully connected to AgriAI backend server!';

  @override
  String settingsTestFailed(Object url) {
    return 'Connection failed. Verify server is running at $url';
  }

  @override
  String get settingsTestInsecure =>
      'HTTP sign-in is allowed only for local/private hosts. Use HTTPS for public servers.';

  @override
  String get settingsBackendConfig => 'Backend Server Configuration';

  @override
  String get settingsQuickPresets => 'Quick Presets:';

  @override
  String get settingsTestingLink => 'Testing link…';

  @override
  String get settingsSaveTest => 'Save & Test Connection';

  @override
  String get settingsDarkModeHint =>
      'Optimize contrast for direct field sunlight';

  @override
  String get settingsVersion => 'AgriAI App Version';

  @override
  String get settingsVersionDescription =>
      'v1.0.0 (EfficientNetB0 + XGBoost Multimodal)';

  @override
  String get helpTitle => 'Agronomy & AI Guidelines';

  @override
  String get helpMultimodalEngine => 'Multimodal AI Decision Engine';

  @override
  String get helpEngineDescription =>
      'AgriAI combines leaf image classification with soil fertility analytics. Cross-modal rules check agronomic plausibility before providing recommendations.';

  @override
  String get helpLeafPhoto => 'Leaf Photography Protocols';

  @override
  String get helpLeafTip1 =>
      'Capture in bright, indirect sunlight to prevent glare and deep shadows.';

  @override
  String get helpLeafTip2 =>
      'Frame the primary leaf lesion in the center of the image.';

  @override
  String get helpLeafTip3 =>
      'Review Grad-CAM heatmaps to see which leaf areas influenced the prediction.';

  @override
  String get helpSoilSampling => 'Soil Sampling & Sensor Rules';

  @override
  String get helpSoilTip1 =>
      'Collect 5–10 core samples in a zigzag pattern across the root zone (15–20 cm deep).';

  @override
  String get helpSoilTip2 =>
      'Air-dry and sieve samples before laboratory or probe testing.';

  @override
  String get helpSoilTip3 =>
      'Review SHAP feature contributions to identify limiting nutrients.';

  @override
  String get helpSalinityHazard => 'Salinity & Alkalinity Hazard Alert';

  @override
  String get helpSalinityDescription =>
      'High electrical conductivity or pH can limit water and nutrient uptake. Follow local agronomic advice before applying amendments.';

  @override
  String get helpSupportedCrops => 'Supported Crops & Pathogens';

  @override
  String get diseaseResultTitleScreen => 'Leaf Vision Diagnosis';

  @override
  String get diseaseVisionTitle => 'Leaf Disease Vision';

  @override
  String get diseaseSelectPhotoFirst =>
      'Please select or capture a leaf photo first.';

  @override
  String get integratedResultTitle => 'Integrated Multimodal Advisory';

  @override
  String resultRecordTitle(Object sampleId) {
    return 'Record: $sampleId';
  }

  @override
  String resultRiskLabel(Object risk) {
    return '$risk Risk';
  }

  @override
  String resultFeatureValue(Object feature, Object value) {
    return '$feature (Value: $value)';
  }

  @override
  String get imageAddPrompt => 'Add a crop leaf photo';

  @override
  String get imagePhotoInstructions =>
      'Use a clear, well-lit photo of one affected leaf. Avoid blur and shadows.';

  @override
  String get imageCropTitleOptional => 'Crop photo (optional)';

  @override
  String get imageCropOptionalHint =>
      'A suggested crop is ready. Adjust it around the leaf, or use the full photo.';

  @override
  String get imageUseFullImage => 'Use full photo';

  @override
  String get imageSkipCrop => 'Skip crop';

  @override
  String get imageCropAndSave => 'Crop and save';

  @override
  String prescriptionTargetDosage(Object target, Object dosage) {
    return 'Target: $target\nDosage: $dosage';
  }

  @override
  String get displaySoilAmendment => 'Soil amendment';

  @override
  String get displayNoChemical => 'No chemical fertilizer';

  @override
  String get displaySupplement => 'Nutrient supplement';

  @override
  String get displayImmediateApplication => 'Immediate application';

  @override
  String get displayStandardUrgency => 'Standard';

  @override
  String get integratedPlantProtectionTitle =>
      'Plant Protection & Bio-Control Prescriptions';

  @override
  String integratedWarningCropMismatch(Object crop, Object disease) {
    return 'Crop mismatch: selected $crop, while the image shows $disease. Recommendations may be inaccurate.';
  }

  @override
  String integratedWarningLowConfidence(Object confidence) {
    return 'Low vision confidence ($confidence%). Capture a clear leaf photo in natural light.';
  }

  @override
  String get integratedWarningUnpaired =>
      'The leaf image and soil test may come from different plots; combined recommendations are not verified.';

  @override
  String integratedWarningSalinity(Object ec, Object ph) {
    return 'High salinity or alkalinity (EC $ec µS/cm, pH $ph). Stop chemical fertilizers and seek local agronomic advice.';
  }

  @override
  String integratedWarningSoilModelLimit(Object features) {
    return 'Soil readings outside the model range: $features. The result is uncertain; confirm with a soil lab.';
  }

  @override
  String integratedSummaryOptimal(Object crop) {
    return '$crop shows healthy foliage and balanced soil. Continue routine crop care and irrigation.';
  }

  @override
  String integratedSummaryBiotic(Object disease) {
    return 'A leaf pathogen was identified ($disease). Soil nutrients are stable. Apply targeted plant protection; do not add extra fertilizer.';
  }

  @override
  String integratedSummarySoilDeficit(Object crop) {
    return '$crop shows nutrient deficiencies. Apply the prescribed soil-informed amendments.';
  }

  @override
  String integratedSummaryCompleted(Object crop) {
    return 'The multimodal assessment for $crop is complete. Review the plant-protection and soil-health guidance.';
  }

  @override
  String get displayPositiveImpact => 'Supports healthy classification';

  @override
  String get displayNegativeImpact => 'Reduces healthy classification';

  @override
  String get commonFarmer => 'Farmer';

  @override
  String get displayRiskLow => 'Low';

  @override
  String get displayRiskModerate => 'Moderate';

  @override
  String get displayRiskHigh => 'High';

  @override
  String get displayRiskSevere => 'Severe';

  @override
  String get displayDiseaseHealthy => 'Healthy';

  @override
  String get displayDiseaseEarlyLeafSpot => 'Early leaf spot';

  @override
  String get displayDiseaseWilt => 'Wilt';

  @override
  String get displayDiseaseLeafCurl => 'Leaf curl';

  @override
  String get displayDiseaseLittleLeaf => 'Little leaf';

  @override
  String get displayDiseaseMagnesiumDeficiency => 'Magnesium deficiency';

  @override
  String get displayDiseaseMosaic => 'Mosaic';

  @override
  String get displayDiseaseNitrogenDeficiency => 'Nitrogen deficiency';

  @override
  String get displayDiseasePestDamage => 'Pest damage';

  @override
  String get displayDiseasePotassiumDeficiency => 'Potassium deficiency';

  @override
  String get displayDiseaseAlternariaBlight => 'Alternaria leaf blight';

  @override
  String get displayDiseaseBacterialBlight => 'Bacterial leaf blight';

  @override
  String get displayDiseaseCercosporaSpot => 'Cercospora leaf spot';

  @override
  String get displayDiseaseInsectInfection => 'Insect infection';

  @override
  String get displayDiseasePowderyMildew => 'Powdery mildew';

  @override
  String get displayDiseaseAlgalSpot => 'Algal leaf spot';

  @override
  String get displayDiseaseAnthracnose => 'Anthracnose';

  @override
  String get displayDiseaseFungalInfection => 'Fungal infection';

  @override
  String get displayDiseasePhosphorusDeficiency => 'Phosphorus deficiency';

  @override
  String get displayDiseaseBacterialSpot => 'Bacterial leaf spot';

  @override
  String get displayDiseaseBlackSpot => 'Black spot';

  @override
  String get displayDiseaseRust => 'Rust';

  @override
  String get displayDiseaseAnthracnoseCercospora => 'Anthracnose / Cercospora';

  @override
  String get displayCopperOxychloride => 'Copper oxychloride';

  @override
  String get displayProtectionBroadSpectrumCopper =>
      'Validated Broad-Spectrum Bio-fungicide / Copper oxychloride';

  @override
  String get displayProtectionBiofungicideCopper =>
      'Validated Bio-Fungicide / Copper oxychloride';

  @override
  String displayProtectionDosagePerLiter(Object amount) {
    return '$amount gm/L water';
  }

  @override
  String displayProtectionDosageFoliar(Object amount) {
    return '$amount gm/L water foliar spray';
  }

  @override
  String get displayProtectionIsolateAndSpray =>
      'Isolate infected foliage and spray in early morning or late evening.';

  @override
  String reportSummaryTitle(Object sampleId) {
    return 'Report Summary: $sampleId';
  }

  @override
  String get reportShareSuccess =>
      'Report summary and link copied to clipboard.';

  @override
  String reportSavedSuccess(Object path) {
    return 'PDF saved: $path';
  }

  @override
  String reportDownloadFailed(Object error) {
    return 'Failed to download PDF: $error';
  }

  @override
  String reportSavedTo(Object path) {
    return 'Saved to: $path';
  }

  @override
  String get profilePersonalDetails => 'Personal Details';

  @override
  String get profileFarmDetails => 'Farm Details';

  @override
  String get soilDeficientPreset => 'Nutrient Deficient';

  @override
  String get soilQuickFillLabel => 'Quick Fill (if no exact decimals):';

  @override
  String get soilLevelLow => 'Low';

  @override
  String get soilLevelMedium => 'Medium (Ideal)';

  @override
  String get soilLevelHigh => 'High';

  @override
  String get soilAdvancedReadings => 'Micronutrients';

  @override
  String soilReadingsProgress(int count) {
    return '$count of 10 readings entered';
  }

  @override
  String get soilPhRangeError => 'Enter a pH value from 0 to 14.';

  @override
  String get soilNonNegativeError => 'Enter zero or a positive value.';

  @override
  String get soilClearInputs => 'Clear all soil readings';

  @override
  String integratedProgressStep(Object current, Object total) {
    return 'Step $current of $total';
  }

  @override
  String get integratedSalinePreset => 'Saline / High EC';

  @override
  String integratedIdealRange(Object range) {
    return 'Ideal: $range';
  }

  @override
  String get historyRenameTooltip => 'Rename test';

  @override
  String get historyRenameTitle => 'Rename Test Record';

  @override
  String get historyRenameHint => 'e.g. North Plot Guava Leaf / Plot 2 Soil';

  @override
  String get resultListenReport => 'Listen to Report';

  @override
  String get resultStopAudio => 'Stop Audio';

  @override
  String get resultListenDiagnosis => 'Listen to Diagnosis';

  @override
  String get soilWhatReportMeans => 'What Your Soil Report Means';

  @override
  String get soilTechnicalDetails => 'Technical / Scientist Details (SHAP)';

  @override
  String get imageCrop => 'Crop';

  @override
  String get farmPlannerTitle => 'Farm Planner';

  @override
  String get farmPlannerSubtitle =>
      'Local weather, crop calendar, and pest guidance for your farm.';

  @override
  String get farmPlannerOpen => 'Open planner';

  @override
  String get farmPlannerLoading => 'Preparing your farm plan…';

  @override
  String get farmPlannerLoadError =>
      'We could not load your farm plan. Check your connection and try again.';

  @override
  String get farmPlannerRetry => 'Try again';

  @override
  String get farmPlannerWeatherTitle => 'Local weather alerts';

  @override
  String get farmPlannerWeatherUnavailableTitle => 'Forecast not available';

  @override
  String get farmPlannerWeatherUnavailableBody =>
      'Try again in a moment. Your crop calendar and pest guide are still available.';

  @override
  String get farmPlannerWeatherNoLocation =>
      'Add a village or city and district to your profile to get local weather.';

  @override
  String get farmPlannerWeatherNotFound =>
      'We could not match this saved location. Check the village, district, and state in your profile.';

  @override
  String get farmPlannerWeatherPrivacyNotice =>
      'Approximate location (about 1 km) is sent to AgriAI and Open-Meteo for this forecast.';

  @override
  String get farmPlannerWeatherSource =>
      'Weather data: Open-Meteo.com · CC BY 4.0';

  @override
  String get farmPlannerWeatherUpdated => 'Updated';

  @override
  String get farmPlannerSavedDataNotice =>
      'Showing saved planner details. Tap refresh to check for updates.';

  @override
  String get farmPlannerWeatherNow => 'Current conditions';

  @override
  String get farmPlannerWeatherOutlook => '3-day outlook';

  @override
  String get farmPlannerWeatherHigh => 'High';

  @override
  String get farmPlannerWeatherLow => 'Low';

  @override
  String get farmPlannerWeatherRain => 'Rain';

  @override
  String get farmPlannerWeatherWind => 'Wind';

  @override
  String get farmPlannerWeatherHumidity => 'Humidity';

  @override
  String get farmPlannerWeatherFeelsLike => 'Feels like';

  @override
  String get farmPlannerCopySource => 'Copy source link';

  @override
  String get farmPlannerSourceCopied => 'Source link copied';

  @override
  String get farmPlannerLocation => 'Saved farm location';

  @override
  String get farmPlannerCalendarTitle => 'Crop calendar';

  @override
  String get farmPlannerSeasonNote =>
      'Season timing can vary by district, variety, and rainfall. Confirm important dates locally.';

  @override
  String get farmPlannerCurrentMonth => 'This month';

  @override
  String get farmPlannerPestTitle => 'Pest and disease watch';

  @override
  String get farmPlannerWeeklyCheck => 'Weekly field check';

  @override
  String get farmPlannerSigns => 'Signs to look for';

  @override
  String get farmPlannerWhatToDo => 'Practical next steps';

  @override
  String get farmPlannerSources => 'Source guidance';

  @override
  String get farmPlannerSelectCrop => 'Choose a saved crop';

  @override
  String get farmPlannerLatestDiagnosis => 'Recent diagnosis for this crop';

  @override
  String get farmPlannerNoCrop =>
      'Add a supported crop in your profile to personalize this planner.';

  @override
  String get locationAccessTitle => 'Use your farm area';

  @override
  String get locationAccessMessage =>
      'AgriAI needs foreground location access to show local weather, the crop calendar, and pest guidance. Your approximate location (about 1 km) is sent to AgriAI and Open-Meteo for the forecast. It is not saved to your farmer profile. If you cancel or deny access, planner details will not be loaded.';

  @override
  String get locationPermissionTitle => 'Location permission needed';

  @override
  String get locationPermissionMessage =>
      'Allow location while using AgriAI to load your local farm planner. You can try again whenever you open this feature.';

  @override
  String get locationPermissionSettingsTitle => 'Allow location in Settings';

  @override
  String get locationPermissionSettingsMessage =>
      'Location access was previously blocked. Open AgriAI app settings, allow location while using the app, then return and tap Try again.';

  @override
  String get locationServicesTitle => 'Turn on device location';

  @override
  String get locationServicesMessage =>
      'Device location is turned off. Turn it on to load local planner details. AgriAI will not fetch them if you cancel.';

  @override
  String get locationCancel => 'Cancel';

  @override
  String get locationContinue => 'Continue';

  @override
  String get locationTryAgain => 'Try again';

  @override
  String get locationEnableGps => 'Turn on location';

  @override
  String get locationOpenSettings => 'Open app settings';

  @override
  String get farmReminderPermissionTitle => 'Allow farm reminders';

  @override
  String get farmReminderPermissionBody =>
      'AgriAI can remind you about field checks, pest follow-ups, and irrigation at the time you choose. Reminders use your device’s notification sound and vibration settings.';

  @override
  String get farmReminderLater => 'Later';

  @override
  String get farmReminderEnable => 'Enable notifications';

  @override
  String get farmReminderPestCheck => 'Pest check';

  @override
  String get farmReminderIrrigation => 'Irrigation';

  @override
  String get farmReminderCustom => 'Other task';

  @override
  String get farmReminderFieldCheck => 'Field check';

  @override
  String get farmReminderAdd => 'Add reminder';

  @override
  String get farmReminderEdit => 'Edit reminder';

  @override
  String get farmReminderTaskTitle => 'Reminder';

  @override
  String get farmReminderTaskHint => 'e.g. Check leaves';

  @override
  String get farmReminderTitleRequired => 'Enter a reminder title';

  @override
  String get farmReminderCategory => 'Task type';

  @override
  String get farmReminderCrop => 'Crop (optional)';

  @override
  String get farmReminderLocalOnly =>
      'Saved on this device. Notifications can appear while AgriAI is closed.';

  @override
  String get farmReminderChooseFuture =>
      'Choose a time in the future for this reminder.';

  @override
  String farmReminderNotificationTitle(String crop) {
    return '$crop farm reminder';
  }

  @override
  String farmReminderNotificationBody(String task) {
    return 'It’s time to: $task';
  }

  @override
  String get farmReminderYourFarm => 'Your farm';

  @override
  String get farmReminderSaved => 'Reminder saved and notification scheduled.';

  @override
  String get farmReminderSavedWithoutNotification =>
      'Reminder saved. Turn on notifications to receive an alert.';

  @override
  String get farmReminderOneDayBefore => 'Remind me one day before';

  @override
  String get farmReminderOneDayBeforeHint =>
      'Get one extra alert a day earlier.';

  @override
  String farmReminderDayBeforeBody(String task) {
    return 'Tomorrow: $task';
  }

  @override
  String get farmReminderPermissionDenied =>
      'Notifications are still off. Allow AgriAI notifications in app settings.';

  @override
  String get farmReminderPermissionFailed =>
      'Could not enable notifications. Please try again from app settings.';

  @override
  String get farmReminderScheduleFailed =>
      'Reminder saved, but its alert could not be scheduled. Check notification settings and try again.';

  @override
  String get farmReminderCalendarTitle => 'Farm reminders';

  @override
  String get farmReminderNotificationsOn => 'Device notifications are on';

  @override
  String get farmReminderNotificationsOff =>
      'Turn on notifications to receive reminders';

  @override
  String get farmReminderEmptyTitle => 'Plan your next field task';

  @override
  String get farmReminderEmptyBody =>
      'Add a reminder for a field check, pest follow-up, or irrigation.';

  @override
  String get farmReminderCompleted => 'Completed';

  @override
  String get farmReminderOverdue => 'Due';

  @override
  String get farmReminderSnooze => 'Move to tomorrow morning';

  @override
  String get farmReminderDeleteTitle => 'Delete reminder?';

  @override
  String farmReminderDeleteMessage(String task) {
    return 'Delete “$task” and its scheduled notification?';
  }

  @override
  String get farmPlannerLocationUnavailable =>
      'AgriAI could not get a location fix. Check that Location and Wi-Fi are on, then try again.';
}
