// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'गन्ना पत्ती डॉक्टर';

  @override
  String get chooseLanguageTitle => 'अपनी भाषा चुनें';

  @override
  String get chooseLanguageSubtitle =>
      'पत्ती जांच, आवाज़ संदेश और खेती सलाह के लिए अपनी भाषा चुनें।';

  @override
  String get languageEnglish => 'English (अंग्रेज़ी)';

  @override
  String get languageHindi => 'हिंदी';

  @override
  String get languageMarathi => 'मराठी';

  @override
  String get continueLabel => 'आगे बढ़ें';

  @override
  String get tabScan => 'स्कैन';

  @override
  String get tabReports => 'रिपोर्ट्स';

  @override
  String get tabChat => 'कृषि-चैट';

  @override
  String get scanGuideBanner =>
      '1:1 चौकोर बॉक्स में 1 पत्ती रखें • ऑफ़लाइन AI जांच';

  @override
  String get pickFromGallery => 'गैलरी से चुनें';

  @override
  String get analyzingLeaf => 'गन्ने की पत्ती की ऑफ़लाइन जांच हो रही है...';

  @override
  String get cameraUnavailable =>
      'कैमरा उपलब्ध नहीं है। आप गैलरी से पत्ती की फ़ोटो चुन सकते हैं।';

  @override
  String get retryCamera => 'कैमरा फिर चलाएं';

  @override
  String get flashToggleTooltip => 'फ़्लैश चालू/बंद करें';

  @override
  String get scanTipsTitle => 'साफ़ पत्ती फ़ोटो लेने के 3 आसान तरीके';

  @override
  String get scanTipStep1 =>
      '1. तेज़, समान दिन की रोशनी में खड़े हों — पत्ती पर गहरी छाया न पड़े।';

  @override
  String get scanTipStep2 =>
      '2. पत्ती से 15–25 सेमी दूर रखें ताकि एक रोगग्रस्त पत्ती चौकोर बॉक्स में आ जाए।';

  @override
  String get scanTipStep3 =>
      '3. पीछे मिट्टी या आसमान रखें और फ़ोटो लेते समय हाथ स्थिर रखें।';

  @override
  String get uncertainTitle => 'जांच अस्पष्ट है — कृपया दोबारा फ़ोटो लें';

  @override
  String uncertainSubtitle(String pct, String className) {
    return 'विश्वसनीयता $pct% रही (70% से कम; संभावित: $className)।';
  }

  @override
  String get uncertainTip1 =>
      'साफ़ दिन की रोशनी में जाएं — गहरी छाया या फ़्लैश चमक से बचें।';

  @override
  String get uncertainTip2 =>
      '1:1 चौकोर गाइड में एक ही पत्ती या मध्यशिरा (15–25 सेमी दूर से) भरें।';

  @override
  String get uncertainTip3 =>
      'पीछे सादा बैकग्राउंड रखें ताकि अन्य पत्तियां मॉडल को भ्रमित न करें।';

  @override
  String get retakePhoto => 'दोबारा फ़ोटो लें';

  @override
  String get inspectAnyway => 'अस्पष्ट परिणाम देखें (सेव नहीं होगा)';

  @override
  String get reportTitle => 'जांच रिपोर्ट';

  @override
  String get shareReport => 'रिपोर्ट शेयर करें';

  @override
  String get showHeatmapTitle => 'AI फ़ोकस हीटमैप दिखाएं';

  @override
  String get showHeatmapSubtitle =>
      '4x4 ग्रिड दिखाता है कि AI ने पत्ती के किस हिस्से पर ध्यान दिया';

  @override
  String get computingHeatmap => '4x4 AI फ़ोकस मैप बन रहा है...';

  @override
  String get aiFocusLow => 'कम';

  @override
  String get aiFocusHigh => 'अधिक';

  @override
  String get listenToReport => 'रिपोर्ट सुनें';

  @override
  String get stopListening => 'आवाज़ रोकें';

  @override
  String get confidentDetection => 'सटीक पहचान';

  @override
  String get uncertainDetection => 'अस्पष्ट (< 70% सीमा)';

  @override
  String pathogenLabel(String type) {
    return 'रोग कारक: $type';
  }

  @override
  String get probabilityBreakdown => '5-वर्ग संभावना विवरण';

  @override
  String get cardConfirmationTitle => 'खेत में पक्की पहचान जांच';

  @override
  String get cardConfirmationSub => 'दवा डालने से पहले खेत में जांच अवश्य करें';

  @override
  String get cardImmediateTitle => 'तत्काल खेत उपाय';

  @override
  String get cardImmediateSub => 'रोगग्रस्त पौधे निकालना, जल निकासी और सफाई';

  @override
  String get cardControlTitle => 'जैविक व रासायनिक / कीट नियंत्रण';

  @override
  String get cardControlSubViral =>
      'रस चूसक कीट नियंत्रण (वायरस की सीधी दवा नहीं है)';

  @override
  String get cardControlSubFungal => 'जैविक उपचार और अनुशंसित फफूंदनाशी';

  @override
  String get cardAntibioticsTitle => 'एंटीबायोटिक चेतावनी';

  @override
  String get cardAntibioticsSub => 'महत्वपूर्ण वैज्ञानिक सावधानी';

  @override
  String get cardPreventionTitle => 'अगले सीज़न के बचाव उपाय';

  @override
  String get cardPreventionSub =>
      'MPKV राहुरी व VSI पुणे किस्में, 50–52°C बीज उपचार और फसल चक्र';

  @override
  String get cardKvkTitle => 'कृषि विज्ञान केंद्र (KVK) व VSI पुणे सलाह';

  @override
  String get cardKvkBody =>
      'यह AI जांच केवल प्रारंभिक मदद के लिए है। छिड़काव से पहले अपने नज़दीकी कृषि विज्ञान केंद्र (KVK), MPKV राहुरी या VSI पुणे विशेषज्ञ से किस्म व मात्रा की पुष्टि अवश्य करें।';

  @override
  String get askAiAboutReport => 'इस रिपोर्ट के बारे में AI से पूछें';

  @override
  String get bioAgentPrefix => 'जैविक मित्र';

  @override
  String get viralBioAgentNote =>
      'जैविक एजेंट: वायरल रोगों पर लागू नहीं होते (रोगमुक्त बीज व माहू नियंत्रण पर ध्यान दें)।';

  @override
  String get healthyChemicalNote =>
      'रासायनिक नियंत्रण: स्वस्थ फसल पर किसी छिड़काव की आवश्यकता नहीं है।';

  @override
  String get dosageCalcTitle => 'गुंठा / एकड़ छिड़काव कैलकुलेटर';

  @override
  String get dosageCalcSubtitle =>
      '40 गुंठा = 1 एकड़ • प्रति एकड़ 200 लीटर पानी मानक';

  @override
  String get plotUnitGuntha => 'गुंठा';

  @override
  String get plotUnitAcre => 'एकड़';

  @override
  String get plotSizeLabel => 'खेत का क्षेत्रफल';

  @override
  String get waterNeededLabel => 'पानी की मात्रा';

  @override
  String get sprayTankCount => '15 ली. स्प्रे पंप';

  @override
  String get dosageRecommendationLabel => 'अनुमानित दवा / जैविक मात्रा';

  @override
  String get gunthaAcreHint => 'अपने गन्ने के खेत के अनुसार स्लाइडर सेट करें।';

  @override
  String get savedReportsTitle => 'सहेजी गई रिपोर्ट्स';

  @override
  String get filterAll => 'सभी';

  @override
  String get emptyReportsAll => 'अभी कोई रिपोर्ट सहेजी नहीं गई है';

  @override
  String emptyReportsFiltered(String filter) {
    return '$filter की कोई रिपोर्ट नहीं मिली';
  }

  @override
  String get emptyReportsHint =>
      '70% या अधिक विश्वसनीयता वाले स्कैन अपने-आप यहां सहेजे जाते हैं।';

  @override
  String deletedReport(String name) {
    return '$name रिपोर्ट हटाई गई';
  }

  @override
  String get refreshTooltip => 'ताज़ा करें';

  @override
  String get deleteTooltip => 'रिपोर्ट हटाएं';

  @override
  String get chatTitle => 'कृषि-चैट';

  @override
  String get onlineLabel => 'ऑनलाइन';

  @override
  String get offlineLabel => 'ऑफ़लाइन';

  @override
  String get clearChatTooltip => 'चैट साफ़ करें';

  @override
  String get settingsTooltip => 'Gemini API और भाषा सेटिंग्स';

  @override
  String attachedScanPrefix(String label, String pct) {
    return 'संलग्न स्कैन: $label ($pct%)';
  }

  @override
  String get detachScanTooltip => 'स्कैन हटाएं';

  @override
  String get emptyChatTitle => 'गन्ना कृषि विशेषज्ञ सहायक';

  @override
  String get emptyChatWithKey =>
      'हिंदी, मराठी या English में बोलकर या लिखकर पूछें। Gemini 2.5 Flash और ऑफ़लाइन MPKV/VSI सलाह उपलब्ध है।';

  @override
  String get emptyChatNoKey =>
      'लाल सड़न, गेरुआ (रस्ट), मोज़ेक, पीली पत्ती, पेड़ी प्रबंधन या जैविक उपचार पूछें। लाइव AI के लिए सेटिंग्स में Gemini API कुंजी जोड़ें।';

  @override
  String get thinkingLabel => 'उत्तर तैयार हो रहा है...';

  @override
  String get chatInputHint =>
      'हिंदी, मराठी या English में लिखें या माइक दबाएं...';

  @override
  String get micListeningHint => 'सुन रहे हैं... साफ़ बोलें';

  @override
  String get micUnavailable =>
      'इस फ़ोन पर माइक्रोफ़ोन अनुमति या स्पीच सेवा उपलब्ध नहीं है।';

  @override
  String get listenMessageTooltip => 'उत्तर सुनें';

  @override
  String get stopSpeakingTooltip => 'आवाज़ रोकें';

  @override
  String get geminiSourceLabel => 'Gemini 2.5 Flash';

  @override
  String get offlineSourceLabel => 'ऑफ़लाइन कृषि सलाह';

  @override
  String get quickQ1 => 'खेत में पक्की पहचान कैसे करें?';

  @override
  String get quickQ2 => 'जैविक उपाय और छिड़काव?';

  @override
  String get quickQ3 => 'क्या एंटीबायोटिक असर करते हैं?';

  @override
  String get quickQ4 => '50–52°C गर्म पानी बीज उपचार';

  @override
  String get quickQ5 => 'Co 86032 व पेड़ी (खोडवा) देखभाल';

  @override
  String get quickQ6 => 'गुंठा छिड़काव मात्रा';

  @override
  String get settingsDialogTitle => 'सेटिंग्स';

  @override
  String get geminiKeyLabel => 'वैकल्पिक Gemini API कुंजी';

  @override
  String get geminiKeyHint => 'AIza... (ऑफ़लाइन मोड के लिए खाली छोड़ें)';

  @override
  String get geminiKeyHelp =>
      'इंटरनेट व कुंजी होने पर Gemini 2.5 Flash आपकी चुनी भाषा में उत्तर देगा; अन्यथा ऑफ़लाइन सलाह काम करेगी।';

  @override
  String get preferredLanguageLabel => 'ऐप और आवाज़ की भाषा';

  @override
  String get cancelLabel => 'रद्द करें';

  @override
  String get saveLabel => 'सहेजें';

  @override
  String get themeToggleTooltip => 'धूप (लाइट) / डार्क मोड बदलें';

  @override
  String get classHealthy => 'स्वस्थ पत्ती';

  @override
  String get classMosaic => 'गन्ना मोज़ेक (Mosaic)';

  @override
  String get classRedRot => 'लाल सड़न (Red Rot)';

  @override
  String get classRust => 'गन्ना तांबेरा / रस्ट (Rust)';

  @override
  String get classYellow => 'पीली पत्ती रोग (Yellow Leaf)';
}
