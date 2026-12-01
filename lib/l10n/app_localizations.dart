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

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Sugarcane Leaf Doctor'**
  String get appTitle;

  /// No description provided for @chooseLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Language'**
  String get chooseLanguageTitle;

  /// No description provided for @chooseLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select your preferred language for leaf diagnosis, voice alerts, and farming advice.'**
  String get chooseLanguageSubtitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिंदी (Hindi)'**
  String get languageHindi;

  /// No description provided for @languageMarathi.
  ///
  /// In en, this message translates to:
  /// **'मराठी (Marathi)'**
  String get languageMarathi;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @tabScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get tabScan;

  /// No description provided for @tabReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get tabReports;

  /// No description provided for @tabChat.
  ///
  /// In en, this message translates to:
  /// **'Agri-Chat'**
  String get tabChat;

  /// No description provided for @scanGuideBanner.
  ///
  /// In en, this message translates to:
  /// **'Align 1 leaf inside the 1:1 square • On-device AI'**
  String get scanGuideBanner;

  /// No description provided for @pickFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Pick from Gallery'**
  String get pickFromGallery;

  /// No description provided for @analyzingLeaf.
  ///
  /// In en, this message translates to:
  /// **'Analyzing sugarcane leaf offline...'**
  String get analyzingLeaf;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable. You can still pick a leaf photo from Gallery.'**
  String get cameraUnavailable;

  /// No description provided for @retryCamera.
  ///
  /// In en, this message translates to:
  /// **'Retry Camera'**
  String get retryCamera;

  /// No description provided for @flashToggleTooltip.
  ///
  /// In en, this message translates to:
  /// **'Toggle Flash'**
  String get flashToggleTooltip;

  /// No description provided for @scanTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'How to take a clear leaf photo'**
  String get scanTipsTitle;

  /// No description provided for @scanTipStep1.
  ///
  /// In en, this message translates to:
  /// **'1. Stand in bright, even daylight without harsh shadows on the leaf.'**
  String get scanTipStep1;

  /// No description provided for @scanTipStep2.
  ///
  /// In en, this message translates to:
  /// **'2. Hold 15–25 cm away so one symptomatic leaf fills the square.'**
  String get scanTipStep2;

  /// No description provided for @scanTipStep3.
  ///
  /// In en, this message translates to:
  /// **'3. Keep soil or sky behind the leaf and tap once to hold steady.'**
  String get scanTipStep3;

  /// No description provided for @uncertainTitle.
  ///
  /// In en, this message translates to:
  /// **'Uncertain Leaf Scan — Please Retake'**
  String get uncertainTitle;

  /// No description provided for @uncertainSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Confidence was {pct}% (below 70% threshold; nearest: {className}).'**
  String uncertainSubtitle(String pct, String className);

  /// No description provided for @uncertainTip1.
  ///
  /// In en, this message translates to:
  /// **'Move to bright, even daylight — avoid heavy shadow or flash glare.'**
  String get uncertainTip1;

  /// No description provided for @uncertainTip2.
  ///
  /// In en, this message translates to:
  /// **'Fill the 1:1 square guide with a single leaf blade or midrib (15–25 cm away).'**
  String get uncertainTip2;

  /// No description provided for @uncertainTip3.
  ///
  /// In en, this message translates to:
  /// **'Hold steady against soil or sky so background leaves do not confuse the model.'**
  String get uncertainTip3;

  /// No description provided for @retakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Retake Photo'**
  String get retakePhoto;

  /// No description provided for @inspectAnyway.
  ///
  /// In en, this message translates to:
  /// **'Inspect Uncertain Result Anyway (Not Saved)'**
  String get inspectAnyway;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis Report'**
  String get reportTitle;

  /// No description provided for @shareReport.
  ///
  /// In en, this message translates to:
  /// **'Share Report'**
  String get shareReport;

  /// No description provided for @showHeatmapTitle.
  ///
  /// In en, this message translates to:
  /// **'Show AI Focus Heatmap'**
  String get showHeatmapTitle;

  /// No description provided for @showHeatmapSubtitle.
  ///
  /// In en, this message translates to:
  /// **'4x4 patch-occlusion highlights leaf regions driving prediction'**
  String get showHeatmapSubtitle;

  /// No description provided for @computingHeatmap.
  ///
  /// In en, this message translates to:
  /// **'Computing 4x4 AI Focus Map...'**
  String get computingHeatmap;

  /// No description provided for @aiFocusLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get aiFocusLow;

  /// No description provided for @aiFocusHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get aiFocusHigh;

  /// No description provided for @listenToReport.
  ///
  /// In en, this message translates to:
  /// **'Listen to Report'**
  String get listenToReport;

  /// No description provided for @stopListening.
  ///
  /// In en, this message translates to:
  /// **'Stop Voice'**
  String get stopListening;

  /// No description provided for @confidentDetection.
  ///
  /// In en, this message translates to:
  /// **'Confident Detection'**
  String get confidentDetection;

  /// No description provided for @uncertainDetection.
  ///
  /// In en, this message translates to:
  /// **'Uncertain (< 70% threshold)'**
  String get uncertainDetection;

  /// No description provided for @pathogenLabel.
  ///
  /// In en, this message translates to:
  /// **'Pathogen: {type}'**
  String pathogenLabel(String type);

  /// No description provided for @probabilityBreakdown.
  ///
  /// In en, this message translates to:
  /// **'5-Class Probability Breakdown'**
  String get probabilityBreakdown;

  /// No description provided for @cardConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Field Confirmation Check'**
  String get cardConfirmationTitle;

  /// No description provided for @cardConfirmationSub.
  ///
  /// In en, this message translates to:
  /// **'Verify physically before taking action'**
  String get cardConfirmationSub;

  /// No description provided for @cardImmediateTitle.
  ///
  /// In en, this message translates to:
  /// **'Immediate Actions'**
  String get cardImmediateTitle;

  /// No description provided for @cardImmediateSub.
  ///
  /// In en, this message translates to:
  /// **'Field sanitation, roguing & drainage'**
  String get cardImmediateSub;

  /// No description provided for @cardControlTitle.
  ///
  /// In en, this message translates to:
  /// **'Bio-Agents & Chemical / Vector Control'**
  String get cardControlTitle;

  /// No description provided for @cardControlSubViral.
  ///
  /// In en, this message translates to:
  /// **'Vector suppression (no chemical cure for virus)'**
  String get cardControlSubViral;

  /// No description provided for @cardControlSubFungal.
  ///
  /// In en, this message translates to:
  /// **'Biological & targeted fungicide options'**
  String get cardControlSubFungal;

  /// No description provided for @cardAntibioticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Antibiotics Warning'**
  String get cardAntibioticsTitle;

  /// No description provided for @cardAntibioticsSub.
  ///
  /// In en, this message translates to:
  /// **'Important pathology safeguard'**
  String get cardAntibioticsSub;

  /// No description provided for @cardPreventionTitle.
  ///
  /// In en, this message translates to:
  /// **'Next-Season Prevention'**
  String get cardPreventionTitle;

  /// No description provided for @cardPreventionSub.
  ///
  /// In en, this message translates to:
  /// **'MPKV Rahuri & VSI Pune varieties, 50–52°C sett treatment & rotation'**
  String get cardPreventionSub;

  /// No description provided for @cardKvkTitle.
  ///
  /// In en, this message translates to:
  /// **'KVK & VSI Pune Advisory Disclaimer'**
  String get cardKvkTitle;

  /// No description provided for @cardKvkBody.
  ///
  /// In en, this message translates to:
  /// **'This AI screening assists field scouting and does not replace laboratory confirmation. Consult your nearest Krishi Vigyan Kendra (KVK), MPKV Rahuri, or VSI Pune extension officer for local variety and chemical dosage advice.'**
  String get cardKvkBody;

  /// No description provided for @askAiAboutReport.
  ///
  /// In en, this message translates to:
  /// **'Ask AI Assistant About This Report'**
  String get askAiAboutReport;

  /// No description provided for @bioAgentPrefix.
  ///
  /// In en, this message translates to:
  /// **'Bio-Agent'**
  String get bioAgentPrefix;

  /// No description provided for @viralBioAgentNote.
  ///
  /// In en, this message translates to:
  /// **'Bio-Agents: Not applicable to viral diseases (focus on clean setts & aphid vector control).'**
  String get viralBioAgentNote;

  /// No description provided for @healthyChemicalNote.
  ///
  /// In en, this message translates to:
  /// **'Chemical Control: No fungicide or insecticide needed on healthy foliage.'**
  String get healthyChemicalNote;

  /// No description provided for @dosageCalcTitle.
  ///
  /// In en, this message translates to:
  /// **'Guntha / Acre Spray Calculator'**
  String get dosageCalcTitle;

  /// No description provided for @dosageCalcSubtitle.
  ///
  /// In en, this message translates to:
  /// **'40 Guntha = 1 Acre • Standard 200 L water per Acre'**
  String get dosageCalcSubtitle;

  /// No description provided for @plotUnitGuntha.
  ///
  /// In en, this message translates to:
  /// **'Guntha'**
  String get plotUnitGuntha;

  /// No description provided for @plotUnitAcre.
  ///
  /// In en, this message translates to:
  /// **'Acre'**
  String get plotUnitAcre;

  /// No description provided for @plotSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Plot Size'**
  String get plotSizeLabel;

  /// No description provided for @waterNeededLabel.
  ///
  /// In en, this message translates to:
  /// **'Water Volume'**
  String get waterNeededLabel;

  /// No description provided for @sprayTankCount.
  ///
  /// In en, this message translates to:
  /// **'15 L Knapsack Pumps'**
  String get sprayTankCount;

  /// No description provided for @dosageRecommendationLabel.
  ///
  /// In en, this message translates to:
  /// **'Suggested Mix Quantity'**
  String get dosageRecommendationLabel;

  /// No description provided for @gunthaAcreHint.
  ///
  /// In en, this message translates to:
  /// **'Adjust slider to match your sugarcane plot area.'**
  String get gunthaAcreHint;

  /// No description provided for @savedReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Reports'**
  String get savedReportsTitle;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @emptyReportsAll.
  ///
  /// In en, this message translates to:
  /// **'No Saved Leaf Reports Yet'**
  String get emptyReportsAll;

  /// No description provided for @emptyReportsFiltered.
  ///
  /// In en, this message translates to:
  /// **'No {filter} Reports Found'**
  String emptyReportsFiltered(String filter);

  /// No description provided for @emptyReportsHint.
  ///
  /// In en, this message translates to:
  /// **'Confident leaf scans (70%+) are automatically saved here for field review and sharing.'**
  String get emptyReportsHint;

  /// No description provided for @deletedReport.
  ///
  /// In en, this message translates to:
  /// **'Deleted {name} report'**
  String deletedReport(String name);

  /// No description provided for @refreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshTooltip;

  /// No description provided for @deleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete Report'**
  String get deleteTooltip;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Agri-Chat'**
  String get chatTitle;

  /// No description provided for @onlineLabel.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get onlineLabel;

  /// No description provided for @offlineLabel.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offlineLabel;

  /// No description provided for @clearChatTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear Chat'**
  String get clearChatTooltip;

  /// No description provided for @settingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Gemini API & Language Settings'**
  String get settingsTooltip;

  /// No description provided for @attachedScanPrefix.
  ///
  /// In en, this message translates to:
  /// **'Attached Scan: {label} ({pct}%)'**
  String attachedScanPrefix(String label, String pct);

  /// No description provided for @detachScanTooltip.
  ///
  /// In en, this message translates to:
  /// **'Detach Scan Context'**
  String get detachScanTooltip;

  /// No description provided for @emptyChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Sugarcane Agronomist Assistant'**
  String get emptyChatTitle;

  /// No description provided for @emptyChatWithKey.
  ///
  /// In en, this message translates to:
  /// **'Ask by voice or text in English, हिंदी, or मराठी. Connected to Gemini 2.5 Flash with automatic offline MPKV/VSI fallback.'**
  String get emptyChatWithKey;

  /// No description provided for @emptyChatNoKey.
  ///
  /// In en, this message translates to:
  /// **'Ask by voice or text about Red Rot, Rust, Mosaic, Yellow Leaf, ratoon care, or bio-agents. Add a Gemini API key in settings for live cloud AI.'**
  String get emptyChatNoKey;

  /// No description provided for @thinkingLabel.
  ///
  /// In en, this message translates to:
  /// **'Thinking...'**
  String get thinkingLabel;

  /// No description provided for @chatInputHint.
  ///
  /// In en, this message translates to:
  /// **'Type or tap Mic in English, हिंदी, मराठी...'**
  String get chatInputHint;

  /// No description provided for @micListeningHint.
  ///
  /// In en, this message translates to:
  /// **'Listening... Speak clearly'**
  String get micListeningHint;

  /// No description provided for @micUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice input permission or speech engine unavailable on this device.'**
  String get micUnavailable;

  /// No description provided for @listenMessageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Listen to reply'**
  String get listenMessageTooltip;

  /// No description provided for @stopSpeakingTooltip.
  ///
  /// In en, this message translates to:
  /// **'Stop reading'**
  String get stopSpeakingTooltip;

  /// No description provided for @geminiSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Gemini 2.5 Flash'**
  String get geminiSourceLabel;

  /// No description provided for @offlineSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Offline Pathology Advisory'**
  String get offlineSourceLabel;

  /// No description provided for @quickQ1.
  ///
  /// In en, this message translates to:
  /// **'How to confirm in the field?'**
  String get quickQ1;

  /// No description provided for @quickQ2.
  ///
  /// In en, this message translates to:
  /// **'Best bio-agents & spray?'**
  String get quickQ2;

  /// No description provided for @quickQ3.
  ///
  /// In en, this message translates to:
  /// **'Do antibiotics work?'**
  String get quickQ3;

  /// No description provided for @quickQ4.
  ///
  /// In en, this message translates to:
  /// **'50–52°C sett treatment'**
  String get quickQ4;

  /// No description provided for @quickQ5.
  ///
  /// In en, this message translates to:
  /// **'Co 86032 & ratoon care'**
  String get quickQ5;

  /// No description provided for @quickQ6.
  ///
  /// In en, this message translates to:
  /// **'Guntha spray calculation'**
  String get quickQ6;

  /// No description provided for @settingsDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsDialogTitle;

  /// No description provided for @geminiKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Optional Gemini API Key'**
  String get geminiKeyLabel;

  /// No description provided for @geminiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'AIza... (leave empty for offline mode)'**
  String get geminiKeyHint;

  /// No description provided for @geminiKeyHelp.
  ///
  /// In en, this message translates to:
  /// **'When online with a key, replies use Gemini 2.5 Flash in your chosen language. Offline or without a key, built-in advisories answer locally.'**
  String get geminiKeyHelp;

  /// No description provided for @preferredLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'App & Voice Language'**
  String get preferredLanguageLabel;

  /// No description provided for @cancelLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelLabel;

  /// No description provided for @saveLabel.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveLabel;

  /// No description provided for @themeToggleTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch Sunlight / Dark Mode'**
  String get themeToggleTooltip;

  /// No description provided for @classHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy Leaf'**
  String get classHealthy;

  /// No description provided for @classMosaic.
  ///
  /// In en, this message translates to:
  /// **'Sugarcane Mosaic'**
  String get classMosaic;

  /// No description provided for @classRedRot.
  ///
  /// In en, this message translates to:
  /// **'Red Rot'**
  String get classRedRot;

  /// No description provided for @classRust.
  ///
  /// In en, this message translates to:
  /// **'Sugarcane Rust'**
  String get classRust;

  /// No description provided for @classYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow Leaf Disease'**
  String get classYellow;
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
