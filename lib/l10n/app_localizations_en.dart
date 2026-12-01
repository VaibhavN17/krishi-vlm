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
  String get tabScan => 'Scan';

  @override
  String get tabReports => 'Reports';

  @override
  String get tabChat => 'Agri-Chat';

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
}
