// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appTitle => 'ऊस पान डॉक्टर';

  @override
  String get chooseLanguageTitle => 'तुमची भाषा निवडा';

  @override
  String get chooseLanguageSubtitle =>
      'ऊस पान तपासणी, आवाज मार्गदर्शन आणि शेती सल्ल्यासाठी भाषा निवडा.';

  @override
  String get languageEnglish => 'English (इंग्रजी)';

  @override
  String get languageHindi => 'हिंदी (हिन्दी)';

  @override
  String get languageMarathi => 'मराठी';

  @override
  String get continueLabel => 'पुढे जा';

  @override
  String get tabHome => 'होम';

  @override
  String get tabScan => 'स्कॅन';

  @override
  String get tabReports => 'अहवाल';

  @override
  String get tabChat => 'कृषी-चॅट';

  @override
  String get tabProfile => 'प्रोफाइल';

  @override
  String get scanGuideBanner => '1:1 चौकोनात 1 पान ठेवा • ऑफलाइन AI तपासणी';

  @override
  String get pickFromGallery => 'गॅलरीतून निवडा';

  @override
  String get analyzingLeaf => 'ऊसाच्या पानाची ऑफलाइन तपासणी सुरू आहे...';

  @override
  String get cameraUnavailable =>
      'कॅमेरा उपलब्ध नाही. तुम्ही गॅलरीतून पानाचा फोटो निवडू शकता.';

  @override
  String get retryCamera => 'कॅमेरा पुन्हा सुरू करा';

  @override
  String get flashToggleTooltip => 'फ्लॅश चालू/बंद करा';

  @override
  String get scanTipsTitle => 'स्पष्ट फोटो काढण्यासाठी ३ सोप्या पायऱ्या';

  @override
  String get scanTipStep1 =>
      '1. स्वच्छ सूर्यप्रकाशात उभे राहा — पानावर गडद सावली पडू देऊ नका.';

  @override
  String get scanTipStep2 =>
      '2. पानापासून १५–२५ सेमी अंतर ठेवा जेणेकरून एक रोगग्रस्त पान चौकोनात येईल.';

  @override
  String get scanTipStep3 =>
      '3. पाठीमागे माती किंवा आकाश ठेवा आणि हात स्थिर धरून फोटो काढा.';

  @override
  String get uncertainTitle => 'तपासणी अस्पष्ट आहे — कृपया पुन्हा फोटो काढा';

  @override
  String uncertainSubtitle(String pct, String className) {
    return 'विश्वासार्हता $pct% आली (70% पेक्षा कमी; संभाव्य: $className).';
  }

  @override
  String get uncertainTip1 =>
      'स्वच्छ उजेडात या — गडद सावली किंवा फ्लॅशची चमक टाळा.';

  @override
  String get uncertainTip2 =>
      '1:1 चौकोनात फक्त एक पान किंवा मध्यशीर (१५–२५ सेमी अंतरावरून) धरा.';

  @override
  String get uncertainTip3 =>
      'मागे साधी पार्श्वभूमी ठेवा म्हणजे इतर पानांमुळे गोंधळ होणार नाही.';

  @override
  String get retakePhoto => 'पुन्हा फोटो काढा';

  @override
  String get inspectAnyway => 'अस्पष्ट निकाल पहा (सेव्ह होणार नाही)';

  @override
  String get reportTitle => 'तपासणी अहवाल';

  @override
  String get shareReport => 'अहवाल शेअर करा';

  @override
  String get showHeatmapTitle => 'AI फोकस हीटमॅप पहा';

  @override
  String get showHeatmapSubtitle =>
      '4x4 ग्रिड दाखवते की AI ने पानाच्या कोणत्या भागावर लक्ष केंद्रित केले';

  @override
  String get computingHeatmap => '4x4 AI फोकस मॅप तयार होत आहे...';

  @override
  String get aiFocusLow => 'कमी';

  @override
  String get aiFocusHigh => 'जास्त';

  @override
  String get listenToReport => 'अहवाल ऐका';

  @override
  String get stopListening => 'आवाज थांबवा';

  @override
  String get confidentDetection => 'खात्रीशीर निदान';

  @override
  String get uncertainDetection => 'अस्पष्ट (< 70% मर्यादा)';

  @override
  String pathogenLabel(String type) {
    return 'रोगजनक: $type';
  }

  @override
  String get probabilityBreakdown => '५-वर्ग शक्यता प्रमाण';

  @override
  String get cardConfirmationTitle => 'शेतातील खात्रीशीर तपासणी';

  @override
  String get cardConfirmationSub => 'फवारणीपूर्वी शेतात प्रत्यक्ष तपासणी करा';

  @override
  String get cardImmediateTitle => 'तात्काळ उपाययोजना';

  @override
  String get cardImmediateSub => 'रोगट बेटे उपटणे, निचरा आणि स्वच्छता';

  @override
  String get cardControlTitle => 'जैविक आणि रासायनिक / कीड नियंत्रण';

  @override
  String get cardControlSubViral =>
      'रस शोषक किडींचे नियंत्रण (विषाणूवर थेट औषध नाही)';

  @override
  String get cardControlSubFungal =>
      'जैविक मित्र बुरशी आणि शिफारस केलेली बुरशीनाशके';

  @override
  String get cardAntibioticsTitle => 'प्रतिजैविक (Antibiotics) चेतावणी';

  @override
  String get cardAntibioticsSub => 'महत्त्वाची शास्त्रीय खबरदारी';

  @override
  String get cardPreventionTitle => 'पुढील हंगामासाठी प्रतिबंध';

  @override
  String get cardPreventionSub =>
      'MPKV राहुरी व VSI पुणे वाण, 50–52°C बेणे प्रक्रिया आणि पीक फेरपालट';

  @override
  String get cardKvkTitle =>
      'कृषी विज्ञान केंद्र (KVK), MPKV राहुरी व VSI पुणे सूचना';

  @override
  String get cardKvkBody =>
      'ही AI तपासणी प्राथमिक मदतीसाठी आहे. प्रत्यक्ष फवारणीपूर्वी जवळचे कृषी विज्ञान केंद्र (KVK), महात्मा फुले कृषी विद्यापीठ (MPKV राहुरी) किंवा वसंतदादा शुगर इन्स्टिट्यूट (VSI पुणे) तज्ज्ञांचा सल्ला घ्या.';

  @override
  String get askAiAboutReport => 'या अहवालाबद्दल AI ला विचारा';

  @override
  String get bioAgentPrefix => 'जैविक घटक';

  @override
  String get viralBioAgentNote =>
      'जैविक घटक: विषाणूजन्य रोगांवर उपयोगी नाहीत (निरोगी बेणे व मावा कीड नियंत्रणावर लक्ष द्या).';

  @override
  String get healthyChemicalNote =>
      'रासायनिक नियंत्रण: निरोगी पिकावर फवारणीची आवश्यकता नाही.';

  @override
  String get dosageCalcTitle => 'गुंठा / एकर फवारणी प्रमाण कॅल्क्युलेटर';

  @override
  String get dosageCalcSubtitle =>
      '४० गुंठे = १ एकर • प्रति एकर २०० लिटर पाणी प्रमाण';

  @override
  String get plotUnitGuntha => 'गुंठा';

  @override
  String get plotUnitAcre => 'एकर';

  @override
  String get plotSizeLabel => 'क्षेत्रफळ';

  @override
  String get waterNeededLabel => 'पाण्याचे प्रमाण';

  @override
  String get sprayTankCount => '१५ लि. फवारणी पंप';

  @override
  String get dosageRecommendationLabel => 'अंदाजित औषध / जैविक प्रमाण';

  @override
  String get gunthaAcreHint => 'तुमच्या ऊसाच्या प्लॉटनुसार स्लायडर सरकवा.';

  @override
  String get savedReportsTitle => 'जतन केलेले अहवाल';

  @override
  String get filterAll => 'सर्व';

  @override
  String get emptyReportsAll => 'अजून कोणताही अहवाल जतन केलेला नाही';

  @override
  String emptyReportsFiltered(String filter) {
    return '$filter चे कोणतेही अहवाल नाहीत';
  }

  @override
  String get emptyReportsHint =>
      '70% किंवा त्यापेक्षा जास्त खात्रीचे अहवाल येथे आपोआप जतन होतात.';

  @override
  String deletedReport(String name) {
    return '$name अहवाल काढला';
  }

  @override
  String get refreshTooltip => 'रिफ्रेश करा';

  @override
  String get deleteTooltip => 'अहवाल काढा';

  @override
  String get chatTitle => 'कृषी-चॅट';

  @override
  String get onlineLabel => 'ऑनलाइन';

  @override
  String get offlineLabel => 'ऑफलाइन';

  @override
  String get clearChatTooltip => 'चॅट साफ करा';

  @override
  String get settingsTooltip => 'Gemini API आणि भाषा सेटिंग्ज';

  @override
  String attachedScanPrefix(String label, String pct) {
    return 'जोडलेला स्कॅन: $label ($pct%)';
  }

  @override
  String get detachScanTooltip => 'स्कॅन काढा';

  @override
  String get emptyChatTitle => 'ऊस कृषी तज्ज्ञ सहाय्यक';

  @override
  String get emptyChatWithKey =>
      'मराठी, हिंदी किंवा English मध्ये बोलून किंवा टाइप करून विचारा. Gemini 2.5 Flash व ऑफलाइन MPKV/VSI सल्ला उपलब्ध आहे.';

  @override
  String get emptyChatNoKey =>
      'तांबूस सड, तांबेरा (Rust), मोझेक, पिवळेपणा, खोडवा व्यवस्थापन किंवा जैविक उपायांबद्दल विचारा. थेट AI साठी सेटिंग्जमध्ये Gemini API की भरा.';

  @override
  String get thinkingLabel => 'उत्तर तयार होत आहे...';

  @override
  String get chatInputHint =>
      'मराठी, हिंदी किंवा English मध्ये लिहा किंवा माइक दाबा...';

  @override
  String get micListeningHint => 'ऐकत आहे... स्पष्ट बोला';

  @override
  String get micUnavailable =>
      'या फोनवर माइक परवानगी किंवा स्पीच सेवा उपलब्ध नाही.';

  @override
  String get listenMessageTooltip => 'उत्तर ऐका';

  @override
  String get stopSpeakingTooltip => 'वाचन थांबवा';

  @override
  String get geminiSourceLabel => 'Gemini 2.5 Flash';

  @override
  String get offlineSourceLabel => 'ऑफलाइन कृषी सल्ला';

  @override
  String get quickQ1 => 'शेतात पक्की ओळख कशी करावी?';

  @override
  String get quickQ2 => 'जैविक उपाय व फवारणी?';

  @override
  String get quickQ3 => 'अँटीबायोटिक्स उपयोगी पडतात का?';

  @override
  String get quickQ4 => '50–52°C गरम पाणी बेणे प्रक्रिया';

  @override
  String get quickQ5 => 'Co 86032 व खोडवा व्यवस्थापन';

  @override
  String get quickQ6 => 'गुंठ्यानुसार फवारणी प्रमाण';

  @override
  String get settingsDialogTitle => 'सेटिंग्ज';

  @override
  String get geminiKeyLabel => 'पर्यायी Gemini API की';

  @override
  String get geminiKeyHint => 'AIza... (ऑफलाइन मोडसाठी रिकामे ठेवा)';

  @override
  String get geminiKeyHelp =>
      'इंटरनेट आणि की असल्यास Gemini 2.5 Flash तुमच्या निवडलेल्या भाषेत उत्तर देईल; अन्यथा ऑफलाइन सल्ला काम करेल.';

  @override
  String get preferredLanguageLabel => 'अ‍ॅप आणि आवाजाची भाषा';

  @override
  String get cancelLabel => 'रद्द करा';

  @override
  String get saveLabel => 'जतन करा';

  @override
  String get themeToggleTooltip => 'उन्हाचा (लाइट) / डार्क मोड बदला';

  @override
  String get classHealthy => 'निरोगी पान';

  @override
  String get classMosaic => 'ऊस मोझेक (Mosaic)';

  @override
  String get classRedRot => 'तांबूस सड / लाल सड (Red Rot)';

  @override
  String get classRust => 'ऊस तांबेरा (Rust)';

  @override
  String get classYellow => 'पिवळी पाने रोग (Yellow Leaf)';

  @override
  String get authLoginTitle => 'शेतकरी लॉगिन';

  @override
  String get authRegisterTitle => 'नवीन शेतकरी खाते तयार करा';

  @override
  String get authSubtitle =>
      'ऑफलाइन-फर्स्ट खाते • इंटरनेट असताना स्कॅन व चॅट आपोआप सिंक होतील';

  @override
  String get authLoginTab => 'लॉगिन';

  @override
  String get authRegisterTab => 'नोंदणी';

  @override
  String get authFullNameLabel => 'पूर्ण नाव';

  @override
  String get authIdentifierLabel => 'मोबाइल नंबर किंवा ईमेल';

  @override
  String get authIdentifierHint => 'उदा. 9876543210 किंवा name@example.com';

  @override
  String get authVillageLabel => 'गाव / तालुका';

  @override
  String get authFarmAcresLabel => 'एकर';

  @override
  String get authPasswordLabel => 'पासवर्ड';

  @override
  String get authConfirmPasswordLabel => 'पासवर्डची खात्री करा';

  @override
  String get authLoginAction => 'लॉगिन करा';

  @override
  String get authRegisterAction => 'नोंदणी करा व पुढे जा';

  @override
  String get authOfflineNote =>
      '१००% ऑफलाइनही काम करते. तुमचे खाते, स्कॅन व चॅट आधी फोनमध्ये जतन होतात आणि इंटरनेट मिळताच डेटाबेसमध्ये सिंक होतात.';

  @override
  String get authErrorInvalidName => 'कृपया किमान २ अक्षरांचे पूर्ण नाव लिहा.';

  @override
  String get authErrorInvalidIdentifier =>
      'कृपया वैध मोबाइल नंबर किंवा ईमेल लिहा.';

  @override
  String get authErrorWeakPassword => 'पासवर्ड किमान ६ अक्षरांचा असावा.';

  @override
  String get authErrorPasswordMismatch => 'दोन्ही पासवर्ड जुळत नाहीत.';

  @override
  String get authErrorAccountExists =>
      'या मोबाइल नंबर किंवा ईमेलचे खाते आधीच अस्तित्वात आहे.';

  @override
  String get authErrorInvalidCredentials =>
      'मोबाइल/ईमेल किंवा पासवर्ड चुकीचा आहे.';

  @override
  String homeGreeting(String name) {
    return 'नमस्कार, $name';
  }

  @override
  String get homeFarmerFallback => 'शेतकरी';

  @override
  String get homeLocalDbSynced =>
      'स्थानिक डेटाबेस आणि क्लाउड नोंदी अद्ययावत आहेत.';

  @override
  String homeLocalDbPending(int count) {
    return '$count स्थानिक नोंदी इंटरनेट सिंकच्या प्रतीक्षेत आहेत.';
  }

  @override
  String get homeQuickActionsTitle => 'त्वरित विभाग';

  @override
  String get homeActionScanTitle => 'पान स्कॅन';

  @override
  String get homeActionScanSub => 'कॅमेरा किंवा गॅलरी AI तपासणी';

  @override
  String get homeActionChatTitle => 'कृषी-चॅट';

  @override
  String get homeActionChatSub => 'आवाज, मजकूर आणि पानाचा फोटो';

  @override
  String get homeActionReportsTitle => 'जतन अहवाल';

  @override
  String homeReportsCount(int count) {
    return '$count जतन स्कॅन';
  }

  @override
  String get homeActionCalcTitle => 'फवारणी कॅल्क्युलेटर';

  @override
  String get homeActionCalcSub => 'गुंठा व एकर प्रमाण';

  @override
  String get homeLatestScanTitle => 'ताजी पान तपासणी';

  @override
  String get homeNoScansYet =>
      'अजून कोणताही स्कॅन नाही. ऊसाचे पान स्कॅन करून MPKV/VSI सल्ला मिळवा.';

  @override
  String get homeDiseaseGuideTitle => 'ऊस रोग मार्गदर्शिका (MPKV / VSI)';

  @override
  String get homeSelectDiseaseLabel => 'रोग / वर्ग निवडा';

  @override
  String get profileTitle => 'प्रोफाइल आणि सिंक';

  @override
  String get profileDetailsTitle => 'शेतकरी माहिती';

  @override
  String get saveProfileButton => 'माहिती स्थानिक जतन व सिंक करा';

  @override
  String get profileSavedMessage => 'प्रोफाइल स्थानिक जतन झाले.';

  @override
  String get syncSectionTitle => 'लोकल-फर्स्ट डेटाबेस सिंक';

  @override
  String get syncNeverLabel => 'अजून सिंक झालेले नाही';

  @override
  String syncPendingSummary(int total, int chats, int reports) {
    return '$total प्रलंबित ($chats चॅट, $reports अहवाल)';
  }

  @override
  String syncLastTimeLabel(String time) {
    return 'शेवटचे सिंक: $time';
  }

  @override
  String get syncNowButton => 'आता डेटाबेसमध्ये सिंक करा';

  @override
  String get syncSuccessMessage =>
      'सर्व प्रलंबित चॅट, अहवाल आणि प्रोफाइल डेटाबेसमध्ये सिंक झाले.';

  @override
  String get syncAllUpToDate => 'सर्व स्थानिक नोंदी आधीच सिंक आहेत.';

  @override
  String get syncOfflineMessage =>
      'इंटरनेट उपलब्ध नाही. माहिती फोनमध्ये सुरक्षित आहे.';

  @override
  String get syncNoEndpointMessage =>
      'स्थानिक जतन झाले. क्लाउड सिंकसाठी खाली Remote Database URL भरा.';

  @override
  String get syncFailedMessage =>
      'क्लाउड सिंक अयशस्वी. माहिती फोनमध्ये सुरक्षित आहे.';

  @override
  String get cloudAndAiConfigTitle => 'AI व रिमोट डेटाबेस सेटिंग्ज';

  @override
  String get remoteDbProviderLabel => 'डेटाबेस बॅकएंड प्रकार';

  @override
  String get remoteProviderAuto => 'URL वरून आपोआप ओळखा';

  @override
  String get remoteProviderCustom => 'कस्टम REST API';

  @override
  String get remoteDbUrlLabel => 'रिमोट डेटाबेस एंडपॉइंट URL';

  @override
  String get remoteDbKeyLabel => 'डेटाबेस API की / टोकन';

  @override
  String get remoteDbHelp =>
      'चॅट, स्कॅन आणि वापरकर्ता नोंदी आधी स्थानिक SQLite मध्ये जतन केल्या जातात आणि इंटरनेट उपलब्ध होताच Firebase RTDB, Supabase REST किंवा कस्टम REST डेटाबेसमध्ये सिंक होतात.';

  @override
  String get saveCloudConfigButton => 'सेटिंग्ज जतन करा व सिंक करा';

  @override
  String get cloudSettingsSavedMessage => 'सेटिंग्ज जतन झाल्या.';

  @override
  String get logoutLabel => 'लॉगआउट';

  @override
  String get logoutConfirmMessage =>
      'तुम्हाला लॉगआउट करायचे आहे का? तुमचे स्थानिक अहवाल व चॅट या फोनवर सुरक्षित राहतील.';

  @override
  String get chatAttachPhotoTooltip => 'पान स्कॅन करा किंवा फोटो जोडा';

  @override
  String get chatScanCameraOption => 'कॅमेऱ्याने पान स्कॅन करा';

  @override
  String get chatAddGalleryOption => 'गॅलरीतून पानाचा फोटो जोडा';

  @override
  String get chatAttachSavedReportOption => 'जतन केलेला अहवाल जोडा';

  @override
  String get chatAnalyzePhotoPrompt =>
      'या ऊसाच्या पानाच्या फोटोची तपासणी करून MPKV/VSI उपाय सांगा.';

  @override
  String get chatPhotoError => 'फोटो प्रक्रिया अयशस्वी';

  @override
  String get chatStatusSynced => 'डेटाबेसमध्ये सिंक';

  @override
  String get chatStatusSavedLocally => 'स्थानिक जतन';

  @override
  String get chatEmptySubtitle =>
      'टाइप करून, बोलून किंवा पानाचा फोटो जोडून ऊस शेती किंवा रोगांबद्दल कोणताही प्रश्न विचारा.';

  @override
  String get chatSuggestedQuestionsTitle => 'सुचवलेले प्रश्न';

  @override
  String get chatSenderYou => 'तुम्ही';

  @override
  String get chatSenderAgent => 'कृषी-डॉक्टर';

  @override
  String get farmerLandDetailsTitle => 'शेतकरी आणि जमीन माहिती';

  @override
  String get landVarietyLabel => 'मुख्य ऊस वाण';

  @override
  String get landSoilLabel => 'मातीचा प्रकार';

  @override
  String get landIrrigationLabel => 'सिंचन पद्धत';

  @override
  String get landPlantingStageLabel => 'लागवड प्रकार';

  @override
  String get dataStorageTitle => 'तुमचा डेटा आणि साठवणूक';

  @override
  String get dataStorageDescription =>
      'तुमची शेतकरी माहिती, जमिनीचा तपशील, पानांचे फोटो, तपासणी अहवाल आणि कृषी-चॅट प्रथम तुमच्या फोनमध्ये सुरक्षितपणे जतन केले जातात जेणेकरून सर्व काही ऑफलाइन चालेल, आणि इंटरनेट उपलब्ध होताच क्लाउड डेटाबेसमध्ये आपोआप सिंक केले जातात.';

  @override
  String get dataPendingLabel => 'सिंक बाकी';

  @override
  String get syncSavedLocallyOnlyMessage =>
      'माहिती फोनमध्ये सुरक्षित जतन आहे. क्लाउड सिंक प्रशासकामार्फत व्यवस्थापित केले जाते.';

  @override
  String reportsStorageSummary(int total, int synced, int localOnly) {
    return '$total फोनमध्ये जतन • $synced सिंक • $localOnly सिंक बाकी';
  }
}
