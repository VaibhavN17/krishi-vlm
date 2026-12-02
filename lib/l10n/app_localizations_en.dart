// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Sugarcane Leaf Doctor';

  @override
  String get chooseLanguageTitle => 'Choose Your Language';

  @override
  String get chooseLanguageSubtitle =>
      'Select your preferred language for leaf diagnosis, voice alerts, and farming advice.';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिंदी (Hindi)';

  @override
  String get languageMarathi => 'मराठी (Marathi)';

  @override
  String get continueLabel => 'Continue';

  @override
  String get tabHome => 'Home';

  @override
  String get tabScan => 'Scan';

  @override
  String get tabReports => 'Reports';

  @override
  String get tabChat => 'Agri-Chat';

  @override
  String get tabProfile => 'Profile';

  @override
  String get scanGuideBanner =>
      'Align 1 leaf inside the 1:1 square • On-device AI';

  @override
  String get pickFromGallery => 'Pick from Gallery';

  @override
  String get analyzingLeaf => 'Analyzing sugarcane leaf offline...';

  @override
  String get cameraUnavailable =>
      'Camera unavailable. You can still pick a leaf photo from Gallery.';

  @override
  String get retryCamera => 'Retry Camera';

  @override
  String get flashToggleTooltip => 'Toggle Flash';

  @override
  String get scanTipsTitle => 'How to take a clear leaf photo';

  @override
  String get scanTipStep1 =>
      '1. Stand in bright, even daylight without harsh shadows on the leaf.';

  @override
  String get scanTipStep2 =>
      '2. Hold 15–25 cm away so one symptomatic leaf fills the square.';

  @override
  String get scanTipStep3 =>
      '3. Keep soil or sky behind the leaf and tap once to hold steady.';

  @override
  String get uncertainTitle => 'Uncertain Leaf Scan — Please Retake';

  @override
  String uncertainSubtitle(String pct, String className) {
    return 'Confidence was $pct% (below 70% threshold; nearest: $className).';
  }

  @override
  String get uncertainTip1 =>
      'Move to bright, even daylight — avoid heavy shadow or flash glare.';

  @override
  String get uncertainTip2 =>
      'Fill the 1:1 square guide with a single leaf blade or midrib (15–25 cm away).';

  @override
  String get uncertainTip3 =>
      'Hold steady against soil or sky so background leaves do not confuse the model.';

  @override
  String get retakePhoto => 'Retake Photo';

  @override
  String get inspectAnyway => 'Inspect Uncertain Result Anyway (Not Saved)';

  @override
  String get reportTitle => 'Diagnosis Report';

  @override
  String get shareReport => 'Share Report';

  @override
  String get showHeatmapTitle => 'Show AI Focus Heatmap';

  @override
  String get showHeatmapSubtitle =>
      '4x4 patch-occlusion highlights leaf regions driving prediction';

  @override
  String get computingHeatmap => 'Computing 4x4 AI Focus Map...';

  @override
  String get aiFocusLow => 'Low';

  @override
  String get aiFocusHigh => 'High';

  @override
  String get listenToReport => 'Listen to Report';

  @override
  String get stopListening => 'Stop Voice';

  @override
  String get confidentDetection => 'Confident Detection';

  @override
  String get uncertainDetection => 'Uncertain (< 70% threshold)';

  @override
  String pathogenLabel(String type) {
    return 'Pathogen: $type';
  }

  @override
  String get probabilityBreakdown => '5-Class Probability Breakdown';

  @override
  String get cardConfirmationTitle => 'Field Confirmation Check';

  @override
  String get cardConfirmationSub => 'Verify physically before taking action';

  @override
  String get cardImmediateTitle => 'Immediate Actions';

  @override
  String get cardImmediateSub => 'Field sanitation, roguing & drainage';

  @override
  String get cardControlTitle => 'Bio-Agents & Chemical / Vector Control';

  @override
  String get cardControlSubViral =>
      'Vector suppression (no chemical cure for virus)';

  @override
  String get cardControlSubFungal => 'Biological & targeted fungicide options';

  @override
  String get cardAntibioticsTitle => 'Antibiotics Warning';

  @override
  String get cardAntibioticsSub => 'Important pathology safeguard';

  @override
  String get cardPreventionTitle => 'Next-Season Prevention';

  @override
  String get cardPreventionSub =>
      'MPKV Rahuri & VSI Pune varieties, 50–52°C sett treatment & rotation';

  @override
  String get cardKvkTitle => 'KVK & VSI Pune Advisory Disclaimer';

  @override
  String get cardKvkBody =>
      'This AI screening assists field scouting and does not replace laboratory confirmation. Consult your nearest Krishi Vigyan Kendra (KVK), MPKV Rahuri, or VSI Pune extension officer for local variety and chemical dosage advice.';

  @override
  String get askAiAboutReport => 'Ask AI Assistant About This Report';

  @override
  String get bioAgentPrefix => 'Bio-Agent';

  @override
  String get viralBioAgentNote =>
      'Bio-Agents: Not applicable to viral diseases (focus on clean setts & aphid vector control).';

  @override
  String get healthyChemicalNote =>
      'Chemical Control: No fungicide or insecticide needed on healthy foliage.';

  @override
  String get dosageCalcTitle => 'Guntha / Acre Spray Calculator';

  @override
  String get dosageCalcSubtitle =>
      '40 Guntha = 1 Acre • Standard 200 L water per Acre';

  @override
  String get plotUnitGuntha => 'Guntha';

  @override
  String get plotUnitAcre => 'Acre';

  @override
  String get plotSizeLabel => 'Plot Size';

  @override
  String get waterNeededLabel => 'Water Volume';

  @override
  String get sprayTankCount => '15 L Knapsack Pumps';

  @override
  String get dosageRecommendationLabel => 'Suggested Mix Quantity';

  @override
  String get gunthaAcreHint =>
      'Adjust slider to match your sugarcane plot area.';

  @override
  String get savedReportsTitle => 'Saved Reports';

  @override
  String get filterAll => 'All';

  @override
  String get emptyReportsAll => 'No Saved Leaf Reports Yet';

  @override
  String emptyReportsFiltered(String filter) {
    return 'No $filter Reports Found';
  }

  @override
  String get emptyReportsHint =>
      'Confident leaf scans (70%+) are automatically saved here for field review and sharing.';

  @override
  String deletedReport(String name) {
    return 'Deleted $name report';
  }

  @override
  String get refreshTooltip => 'Refresh';

  @override
  String get deleteTooltip => 'Delete Report';

  @override
  String get chatTitle => 'Agri-Chat';

  @override
  String get onlineLabel => 'Online';

  @override
  String get offlineLabel => 'Offline';

  @override
  String get clearChatTooltip => 'Clear Chat';

  @override
  String get settingsTooltip => 'Gemini API & Language Settings';

  @override
  String attachedScanPrefix(String label, String pct) {
    return 'Attached Scan: $label ($pct%)';
  }

  @override
  String get detachScanTooltip => 'Detach Scan Context';

  @override
  String get emptyChatTitle => 'Sugarcane Agronomist Assistant';

  @override
  String get emptyChatWithKey =>
      'Ask by voice or text in English, हिंदी, or मराठी. Connected to Gemini 2.5 Flash with automatic offline MPKV/VSI fallback.';

  @override
  String get emptyChatNoKey =>
      'Ask by voice or text about Red Rot, Rust, Mosaic, Yellow Leaf, ratoon care, or bio-agents. Add a Gemini API key in settings for live cloud AI.';

  @override
  String get thinkingLabel => 'Thinking...';

  @override
  String get chatInputHint => 'Type or tap Mic in English, हिंदी, मराठी...';

  @override
  String get micListeningHint => 'Listening... Speak clearly';

  @override
  String get micUnavailable =>
      'Voice input permission or speech engine unavailable on this device.';

  @override
  String get listenMessageTooltip => 'Listen to reply';

  @override
  String get stopSpeakingTooltip => 'Stop reading';

  @override
  String get geminiSourceLabel => 'Gemini 2.5 Flash';

  @override
  String get offlineSourceLabel => 'Offline Pathology Advisory';

  @override
  String get quickQ1 => 'How to confirm in the field?';

  @override
  String get quickQ2 => 'Best bio-agents & spray?';

  @override
  String get quickQ3 => 'Do antibiotics work?';

  @override
  String get quickQ4 => '50–52°C sett treatment';

  @override
  String get quickQ5 => 'Co 86032 & ratoon care';

  @override
  String get quickQ6 => 'Guntha spray calculation';

  @override
  String get settingsDialogTitle => 'Settings';

  @override
  String get geminiKeyLabel => 'Optional Gemini API Key';

  @override
  String get geminiKeyHint => 'AIza... (leave empty for offline mode)';

  @override
  String get geminiKeyHelp =>
      'When online with a key, replies use Gemini 2.5 Flash in your chosen language. Offline or without a key, built-in advisories answer locally.';

  @override
  String get preferredLanguageLabel => 'App & Voice Language';

  @override
  String get cancelLabel => 'Cancel';

  @override
  String get saveLabel => 'Save';

  @override
  String get themeToggleTooltip => 'Switch Sunlight / Dark Mode';

  @override
  String get classHealthy => 'Healthy Leaf';

  @override
  String get classMosaic => 'Sugarcane Mosaic';

  @override
  String get classRedRot => 'Red Rot';

  @override
  String get classRust => 'Sugarcane Rust';

  @override
  String get classYellow => 'Yellow Leaf Disease';

  @override
  String get authLoginTitle => 'Farmer Sign In';

  @override
  String get authRegisterTitle => 'Create Farmer Account';

  @override
  String get authSubtitle =>
      'Offline-first account • Scans & chats sync automatically when online';

  @override
  String get authLoginTab => 'Login';

  @override
  String get authRegisterTab => 'Register';

  @override
  String get authFullNameLabel => 'Full Name';

  @override
  String get authIdentifierLabel => 'Mobile Number or Email';

  @override
  String get authIdentifierHint => 'e.g. 9876543210 or name@example.com';

  @override
  String get authVillageLabel => 'Village / Taluka';

  @override
  String get authFarmAcresLabel => 'Acres';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authConfirmPasswordLabel => 'Confirm Password';

  @override
  String get authLoginAction => 'Sign In';

  @override
  String get authRegisterAction => 'Register & Continue';

  @override
  String get authOfflineNote =>
      'Works 100% offline. Your profile, scans, and chats are stored locally first and synced to the database when Internet is available.';

  @override
  String get authErrorInvalidName =>
      'Please enter your full name (at least 2 characters).';

  @override
  String get authErrorInvalidIdentifier =>
      'Please enter a valid mobile number or email.';

  @override
  String get authErrorWeakPassword => 'Password must be at least 6 characters.';

  @override
  String get authErrorPasswordMismatch => 'Passwords do not match.';

  @override
  String get authErrorAccountExists =>
      'An account with this mobile number or email already exists.';

  @override
  String get authErrorInvalidCredentials => 'Invalid mobile/email or password.';

  @override
  String homeGreeting(String name) {
    return 'Welcome, $name';
  }

  @override
  String get homeFarmerFallback => 'Farmer';

  @override
  String get homeLocalDbSynced =>
      'Local database & cloud records are up to date.';

  @override
  String homeLocalDbPending(int count) {
    return '$count local items waiting for Internet sync.';
  }

  @override
  String get homeQuickActionsTitle => 'Quick Sections';

  @override
  String get homeActionScanTitle => 'Scan Leaf';

  @override
  String get homeActionScanSub => 'Camera or gallery AI';

  @override
  String get homeActionChatTitle => 'Agri-Chat';

  @override
  String get homeActionChatSub => 'Voice, text & leaf photo';

  @override
  String get homeActionReportsTitle => 'Saved Reports';

  @override
  String homeReportsCount(int count) {
    return '$count saved scans';
  }

  @override
  String get homeActionCalcTitle => 'Spray Calc';

  @override
  String get homeActionCalcSub => 'Guntha & Acre dosage';

  @override
  String get homeLatestScanTitle => 'Latest Leaf Scan';

  @override
  String get homeNoScansYet =>
      'No scans yet. Scan a sugarcane leaf to inspect AI focus and get MPKV/VSI guidance.';

  @override
  String get homeDiseaseGuideTitle => 'Sugarcane Disease Guide (MPKV / VSI)';

  @override
  String get homeSelectDiseaseLabel => 'Select Disease / Class';

  @override
  String get profileTitle => 'Profile & Sync';

  @override
  String get profileDetailsTitle => 'Farmer Details';

  @override
  String get saveProfileButton => 'Save Profile Locally & Queue Sync';

  @override
  String get profileSavedMessage => 'Profile saved locally.';

  @override
  String get syncSectionTitle => 'Local-First Database Sync';

  @override
  String get syncNeverLabel => 'Not synced yet';

  @override
  String syncPendingSummary(int total, int chats, int reports) {
    return '$total pending ($chats chats, $reports reports)';
  }

  @override
  String syncLastTimeLabel(String time) {
    return 'Last synced: $time';
  }

  @override
  String get syncNowButton => 'Sync to Database Now';

  @override
  String get syncSuccessMessage =>
      'All pending chats, reports, and profile synced to database.';

  @override
  String get syncAllUpToDate => 'All local records are already synced.';

  @override
  String get syncOfflineMessage =>
      'No Internet access. Data remains safely saved locally.';

  @override
  String get syncNoEndpointMessage =>
      'Saved locally. Add a Remote Database URL below to enable cloud sync.';

  @override
  String get syncFailedMessage =>
      'Cloud sync failed. Data remains safely saved locally.';

  @override
  String get cloudAndAiConfigTitle => 'AI & Remote Database Settings';

  @override
  String get remoteDbProviderLabel => 'Database Backend Type';

  @override
  String get remoteProviderAuto => 'Auto-detect from URL';

  @override
  String get remoteProviderCustom => 'Custom REST API';

  @override
  String get remoteDbUrlLabel => 'Remote Database Endpoint URL';

  @override
  String get remoteDbKeyLabel => 'Database API Key / Auth Token';

  @override
  String get remoteDbHelp =>
      'Chats, scans, and user records are always saved in local SQLite first and automatically pushed to Firebase RTDB, Supabase REST, or your custom REST API when Internet access is available.';

  @override
  String get saveCloudConfigButton => 'Save Settings & Sync';

  @override
  String get cloudSettingsSavedMessage => 'Settings saved.';

  @override
  String get logoutLabel => 'Logout';

  @override
  String get logoutConfirmMessage =>
      'Sign out of this account? Your locally saved scans and chats will remain safely on this device.';

  @override
  String get chatAttachPhotoTooltip => 'Scan or add leaf photo';

  @override
  String get chatScanCameraOption => 'Scan Leaf with Camera';

  @override
  String get chatAddGalleryOption => 'Add Leaf Photo from Gallery';

  @override
  String get chatAttachSavedReportOption => 'Attach Saved Report Context';

  @override
  String get chatAnalyzePhotoPrompt =>
      'Analyze this sugarcane leaf photo and suggest MPKV/VSI actions.';

  @override
  String get chatPhotoError => 'Could not process photo';

  @override
  String get chatStatusSynced => 'Synced to DB';

  @override
  String get chatStatusSavedLocally => 'Saved locally';

  @override
  String get chatEmptySubtitle =>
      'Ask any sugarcane farming or disease question by text, voice, or leaf photo.';

  @override
  String get chatSuggestedQuestionsTitle => 'Suggested questions';

  @override
  String get chatSenderYou => 'You';

  @override
  String get chatSenderAgent => 'Agri-Doctor';

  @override
  String get farmerLandDetailsTitle => 'Farmer & Land Details';

  @override
  String get landVarietyLabel => 'Primary Sugarcane Variety';

  @override
  String get landSoilLabel => 'Soil Type';

  @override
  String get landIrrigationLabel => 'Irrigation';

  @override
  String get landPlantingStageLabel => 'Planting Stage';

  @override
  String get dataStorageTitle => 'Your Data & Storage';

  @override
  String get dataStorageDescription =>
      'Your farmer profile, land details, leaf scan photos, reports, and Agri-Chat history are saved locally on your phone first so everything works offline, and automatically synced to the cloud database when Internet connectivity is available.';

  @override
  String get dataPendingLabel => 'Pending Sync';

  @override
  String get syncSavedLocallyOnlyMessage =>
      'Saved locally on device. Cloud sync is managed by your administrator.';

  @override
  String reportsStorageSummary(int total, int synced, int localOnly) {
    return '$total saved locally • $synced synced • $localOnly awaiting sync';
  }
}
