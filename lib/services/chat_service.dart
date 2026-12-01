import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';
import '../models/diagnosis_result.dart';
import '../models/disease_advisory.dart';
import 'advisory_service.dart';
import 'storage_service.dart';

/// Hybrid sugarcane agronomist assistant supporting Gemini 2.5 Flash online
/// (strictly replying in the selected app language) and an offline trilingual matcher.
class ChatService {
  static const String _geminiEndpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';
  static const Duration _requestTimeout = Duration(seconds: 25);

  final AdvisoryService _advisoryService;
  final StorageService _storageService;
  final http.Client _httpClient;

  ChatService({
    required AdvisoryService advisoryService,
    required StorageService storageService,
    http.Client? httpClient,
  })  : _advisoryService = advisoryService,
        _storageService = storageService,
        _httpClient = httpClient ?? http.Client();

  /// Sends [userMessage] with optional [diagnosisContext] and prior [history].
  Future<ChatMessage> sendMessage({
    required String userMessage,
    List<ChatMessage> history = const [],
    DiagnosisResult? diagnosisContext,
    String languageCode = 'en',
  }) async {
    await _advisoryService.ensureLoaded(languageCode: languageCode);

    final trimmed = userMessage.trim();
    final apiKey = await _storageService.getGeminiApiKey();

    if (apiKey != null && apiKey.isNotEmpty) {
      try {
        final replyText = await _callGemini(
          apiKey: apiKey,
          userMessage: trimmed,
          history: history,
          diagnosisContext: diagnosisContext,
          languageCode: languageCode,
        );

        return ChatMessage(
          id: '${DateTime.now().microsecondsSinceEpoch}_ai',
          role: ChatRole.assistant,
          text: replyText,
          timestamp: DateTime.now(),
          source: ChatSource.gemini,
          attachedDiagnosisId: diagnosisContext?.id,
          attachedDiagnosisLabel: diagnosisContext?.predictedClass,
        );
      } on SocketException {
        // Offline: fall back seamlessly.
      } on TimeoutException {
        // Timeout: fall back seamlessly.
      } on http.ClientException {
        // Network error: fall back seamlessly.
      } catch (e) {
        final offlineReply = _buildOfflineReply(
          query: trimmed,
          diagnosisContext: diagnosisContext,
          languageCode: languageCode,
        );
        return ChatMessage(
          id: '${DateTime.now().microsecondsSinceEpoch}_off',
          role: ChatRole.assistant,
          text: '$offlineReply\n\n_(Offline fallback: $e)_',
          timestamp: DateTime.now(),
          source: ChatSource.offline,
          attachedDiagnosisId: diagnosisContext?.id,
          attachedDiagnosisLabel: diagnosisContext?.predictedClass,
        );
      }
    }

    final offlineText = _buildOfflineReply(
      query: trimmed,
      diagnosisContext: diagnosisContext,
      languageCode: languageCode,
    );

    return ChatMessage(
      id: '${DateTime.now().microsecondsSinceEpoch}_off',
      role: ChatRole.assistant,
      text: offlineText,
      timestamp: DateTime.now(),
      source: ChatSource.offline,
      attachedDiagnosisId: diagnosisContext?.id,
      attachedDiagnosisLabel: diagnosisContext?.predictedClass,
    );
  }

  Future<String> _callGemini({
    required String apiKey,
    required String userMessage,
    required List<ChatMessage> history,
    required DiagnosisResult? diagnosisContext,
    required String languageCode,
  }) async {
    final systemPrompt = _buildSystemPrompt(
      diagnosisContext: diagnosisContext,
      languageCode: languageCode,
    );

    final contents = <Map<String, dynamic>>[];
    final recent = history.length > 10
        ? history.sublist(history.length - 10)
        : history;

    for (final msg in recent) {
      if (msg.text.trim().isEmpty) continue;
      contents.add({
        'role': msg.isUser ? 'user' : 'model',
        'parts': [
          {'text': msg.text},
        ],
      });
    }

    contents.add({
      'role': 'user',
      'parts': [
        {'text': userMessage},
      ],
    });

    final body = jsonEncode({
      'system_instruction': {
        'parts': [
          {'text': systemPrompt},
        ],
      },
      'contents': contents,
      'generationConfig': {
        'temperature': 0.3,
        'maxOutputTokens': 950,
      },
    });

    final response = await _httpClient
        .post(
          Uri.parse(_geminiEndpoint),
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': apiKey,
          },
          body: body,
        )
        .timeout(_requestTimeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'Gemini API returned HTTP ${response.statusCode}',
        uri: Uri.parse(_geminiEndpoint),
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List<dynamic>? ?? const [];
    if (candidates.isEmpty) {
      throw const FormatException('Empty Gemini response candidates.');
    }

    final content =
        (candidates.first as Map<String, dynamic>)['content']
            as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>? ?? const [];
    final buffer = StringBuffer();
    for (final part in parts) {
      if (part is Map<String, dynamic> && part['text'] is String) {
        buffer.write(part['text'] as String);
      }
    }

    final answer = buffer.toString().trim();
    if (answer.isEmpty) {
      throw const FormatException('Empty Gemini response text.');
    }
    return answer;
  }

  String _buildSystemPrompt({
    required DiagnosisResult? diagnosisContext,
    required String languageCode,
  }) {
    final strictLanguageDirective = switch (languageCode) {
      'mr' =>
        'STRICT OUTPUT LANGUAGE: Reply ONLY in natural Marathi (Devanagari script, महाराष्ट्रातील शेतकऱ्यांना समजेल अशी सोपी मराठी). Do NOT reply in English or Hindi unless using standard variety names like Co 86032 or CoM 0265.',
      'hi' =>
        'STRICT OUTPUT LANGUAGE: Reply ONLY in natural Hindi (Devanagari script, किसानों के लिए सरल हिंदी). Do NOT reply in English or Marathi unless using standard variety names like Co 86032 or CoM 0265.',
      _ =>
        'STRICT OUTPUT LANGUAGE: Reply ONLY in clear, simple English suitable for farmers and field workers.',
    };

    final buffer = StringBuffer()
      ..writeln(
        'You are an expert sugarcane plant pathologist and practical field agronomist aligned with MPKV Rahuri and VSI Pune recommendations for Maharashtra and India.',
      )
      ..writeln(strictLanguageDirective)
      ..writeln(
        'Key agronomic rules: '
        '1) Explicitly warn that antibiotics do NOT cure fungal (Red Rot, Rust) or viral (Mosaic, Yellow Leaf) sugarcane diseases. '
        '2) Recommend physical field checks first (splitting Red Rot stalks for white cross-bands, rubbing Rust undersides for spore powder, checking Yellow Leaf midrib undersides). '
        '3) Include bio-agents (Trichoderma viride, Pseudomonas fluorescens) for fungal diseases, aphid vector control for viral diseases, MPKV/VSI varieties (Co 86032, CoM 0265; replacing susceptible CoC 671), ratoon (khodwa/खोडवा) care, 50–52°C hot-water sett treatment, rice rotation, and Guntha/Acre guidance (40 Guntha = 1 Acre, 200 L water/Acre).',
      );

    if (diagnosisContext != null) {
      final advisory = _advisoryService.getAdvisory(
        diagnosisContext.predictedClass,
        languageCode: languageCode,
      );
      final pct = (diagnosisContext.confidence * 100).toStringAsFixed(1);
      buffer
        ..writeln('\nAttached Leaf Scan Context:')
        ..writeln('- Top predicted class: ${diagnosisContext.predictedClass}')
        ..writeln('- Confidence: $pct% (status: ${diagnosisContext.status})')
        ..writeln(
          '- Probabilities: ${diagnosisContext.sortedProbabilities.map((e) => '${e.key}: ${(e.value * 100).toStringAsFixed(1)}%').join(', ')}',
        );

      if (advisory != null) {
        buffer
          ..writeln('- Localized Reference Advisory (${advisory.displayName}):')
          ..writeln('  Pathogen: ${advisory.pathogen} (${advisory.pathogenType})')
          ..writeln('  Confirmation check: ${advisory.confirmationCheck}')
          ..writeln('  Immediate actions: ${advisory.immediateActions.join(' | ')}')
          ..writeln(
            '  Bio-agents: ${advisory.bioAgents.isEmpty ? 'None' : advisory.bioAgents.join(' | ')}',
          )
          ..writeln(
            '  Chemical/Vector control: ${advisory.chemicalControl.isEmpty ? 'None' : advisory.chemicalControl.join(' | ')}',
          )
          ..writeln('  Antibiotics note: ${advisory.antibioticsNote}');
      }
    }

    return buffer.toString();
  }

  String _buildOfflineReply({
    required String query,
    required DiagnosisResult? diagnosisContext,
    required String languageCode,
  }) {
    final lower = query.toLowerCase();
    final detectedClass = _detectDiseaseClass(lower, diagnosisContext);
    final advisory = detectedClass != null
        ? _advisoryService.getAdvisory(
            detectedClass,
            languageCode: languageCode,
          )
        : null;

    if (_matchesAny(lower, [
      'antibiotic',
      'streptomycin',
      'tetracycline',
      'एंटीबायोटिक',
      'प्रतिजैविक',
      'अँटीबायोटिक',
    ])) {
      final fallbackNote = switch (languageCode) {
        'mr' =>
          'स्ट्रेप्टोमायसिन किंवा टेट्रासायक्लिन सारखी अँटीबायोटिक्स ऊसातील बुरशीजन्य (लाल सड, तांबेरा) किंवा विषाणूजन्य (मोझेक, पिवळी पाने) रोग बरे करत नाहीत. अँटीबायोटिक्स फवारू नका.',
        'hi' =>
          'स्ट्रेप्टोमाइसिन या टेट्रासाइक्लिन जैसे एंटीबायोटिक गन्ने के फफूंद (लाल सड़न, तांबेरा) या वायरस (मोज़ेक, पीली पत्ती) रोगों को ठीक नहीं करते। एंटीबायोटिक का छिड़काव न करें।',
        _ =>
          'Antibiotics (such as streptomycin or tetracycline) do NOT cure fungal (Red Rot, Rust) or viral (Mosaic, Yellow Leaf) sugarcane diseases. Do not spray antibiotics.',
      };
      return _withHeader(
        languageCode: languageCode,
        en: 'Antibiotics Warning (Offline Advisory)',
        hi: 'एंटीबायोटिक चेतावनी (ऑफ़लाइन सलाह)',
        mr: 'अँटीबायोटिक्स चेतावणी (ऑफलाइन सल्ला)',
        body: advisory?.antibioticsNote ?? fallbackNote,
      );
    }

    if (_matchesAny(lower, [
      'guntha',
      'acre',
      'spray calculation',
      'water',
      'tank',
      'pump',
      'गुंठा',
      'गुंठे',
      'एकड़',
      'एकर',
      'पंप',
      'लिटर',
    ])) {
      return _withHeader(
        languageCode: languageCode,
        en: 'Guntha / Acre Spray Formula',
        hi: 'गुंठा / एकड़ छिड़काव गणना',
        mr: 'गुंठा / एकर फवारणी प्रमाण',
        body: switch (languageCode) {
          'mr' =>
            '• ४० गुंठे = १ एकर (१ एकरासाठी मानक २०० लिटर पाणी).\n'
            '• १ गुंठ्यासाठी सुमारे ५ लिटर पाणी लागते (१५ लिटरचा १ पंप म्हणजे सुमारे ३ गुंठे).\n'
            '• अझॉक्सिस्ट्रोबिन + डायफेनोकोनाझोल / प्रोपिकोनाझोल १ मि.ली./लिटर = १५ लिटर पंपात १५ मि.ली. (१ एकरास २०० मि.ली.).\n'
            '• स्यूडोमोनास फवारणी (५ ग्रॅ./लिटर) = १५ लिटर पंपात ७५ ग्रॅम (१ एकरास १ किग्रॅ.).',
          'hi' =>
            '• 40 गुंठा = 1 एकड़ (1 एकड़ के लिए मानक 200 लीटर पानी).\n'
            '• 1 गुंठा के लिए लगभग 5 लीटर पानी लगता है (15 लीटर के 1 पंप से लगभग 3 गुंठा क्षेत्र).\n'
            '• एज़ोक्सीस्ट्रोबिन + डाइफेनोकोनाज़ोल / प्रोपिकोनाज़ोल 1 मि.ली./लीटर = 15 लीटर पंप में 15 मि.ली. (1 एकड़ के लिए 200 मि.ली.).\n'
            '• स्यूडोमोनास छिड़काव (5 ग्रा./लीटर) = 15 लीटर पंप में 75 ग्राम (1 एकड़ के लिए 1 किग्रा.).',
          _ =>
            '• 40 Guntha = 1 Acre (standard spray volume: 200 L water per Acre, or 5 L per Guntha).\n'
            '• One 15 L knapsack pump covers roughly 3 Guntha.\n'
            '• Azoxystrobin + Difenoconazole or Propiconazole @ 1 mL/L = 15 mL per 15 L pump (200 mL/Acre).\n'
            '• Pseudomonas fluorescens @ 5 g/L = 75 g per 15 L pump (1 kg/Acre).',
        },
      );
    }

    if (_matchesAny(lower, [
      'hot water',
      'sett',
      '50',
      '52',
      'nursery',
      'गर्म पानी',
      'बीज उपचार',
      'बेणे',
      'गरम पाणी',
    ])) {
      return _withHeader(
        languageCode: languageCode,
        en: '50–52°C Hot-Water Sett Treatment',
        hi: '50–52°C गर्म पानी बीज (सेट) उपचार',
        mr: '५०–५२°C गरम पाणी बेणे प्रक्रिया',
        body: switch (languageCode) {
          'mr' =>
            '• MPKV राहुरी व VSI पुणे शिफारसीनुसार रोपवाटिकेतील बेणे ५०–५२°C गरम पाण्यात किंवा बाष्प प्रक्रियेत २ तास ठेवा.\n'
            '• बेणे थंड झाल्यावर ट्रायकोडर्मा व्हिरीडी (१० ग्रॅ./लिटर) किंवा बुरशीनाशक द्रावणात १५–२० मिनिटे बुडवा.\n'
            '• लाल सड किंवा मोझेक आलेल्या प्लॉटमधून बेणे घेऊ नका; कोयते १०% ब्लीचने स्वच्छ करा.',
          'hi' =>
            '• MPKV राहुरी व VSI पुणे की सिफारिश के अनुसार नर्सरी सेट को 50–52°C गर्म पानी या भाप में 2 घंटे उपचारित करें।\n'
            '• ठंडा होने पर ट्राइकोडर्मा विरिडी (10 ग्रा./लीटर) या अनुशंसित फफूंदनाशी घोल में 15–20 मिनट डुबोएं।\n'
            '• लाल सड़न या मोज़ेक प्रभावित खेत से बीज न लें; चाकू 10% ब्लीच से साफ़ करें।',
          _ =>
            '• Per MPKV Rahuri & VSI Pune nurseries, treat setts at 50–52°C hot water or aerated steam for 2 hours.\n'
            '• After cooling, dip setts for 15–20 minutes in Trichoderma viride (10 g/L) or a recommended fungicide.\n'
            '• Never select setts from Red Rot, Mosaic, or Yellow Leaf plots; sanitize knives with 10% bleach.',
        },
      );
    }

    if (_matchesAny(lower, [
      '86032',
      '0265',
      '671',
      'variety',
      'varieties',
      'ratoon',
      'khodwa',
      'mpkv',
      'vsi',
      'खोडवा',
      'पेड़ी',
      'वाण',
      'किस्म',
    ])) {
      return _withHeader(
        languageCode: languageCode,
        en: 'MPKV Rahuri & VSI Pune Varieties & Ratoon Care',
        hi: 'MPKV राहुरी व VSI पुणे किस्में और पेड़ी (खोडवा) देखभाल',
        mr: 'MPKV राहुरी व VSI पुणे वाण आणि खोडवा व्यवस्थापन',
        body: switch (languageCode) {
          'mr' =>
            '• शिफारस केलेले रोगसहनशील वाण: Co 86032 (फुले ८६०३२) आणि CoM 0265 (फुले २६५).\n'
            '• CoC 671 हा वाण तांबूस सड (Red Rot) साठी अत्यंत संवेदनशील असल्याने प्रादुर्भावग्रस्त भागात टाळावा.\n'
            '• खोडवा (ratoon) व्यवस्थापन: लाल सड किंवा जास्त पिवळी पाने असल्यास खोडवा ठेवू नका व भात/कडधान्य फेरपालट करा. निरोगी पिकात बुडखे छाटणी, पाचट आच्छादन व ट्रायकोडर्मा वापरा.',
          'hi' =>
            '• अनुशंसित रोग-सहनशील किस्में: Co 86032 और CoM 0265।\n'
            '• CoC 671 लाल सड़न (Red Rot) के प्रति बहुत संवेदनशील है, इसलिए प्रकोप वाले क्षेत्रों में इसे बदलें।\n'
            '• पेड़ी (खोडवा) देखभाल: लाल सड़न या अधिक पीली पत्ती वाले खेत में पेड़ी न रखें और धान से फसल चक्र करें। स्वस्थ पेड़ी में ठूंठ छंटाई, मल्चिंग व ट्राइकोडर्मा दें।',
          _ =>
            '• Recommended MPKV Rahuri & VSI Pune varieties: Co 86032 and CoM 0265.\n'
            '• CoC 671 is highly susceptible to Red Rot—replace it with resistant varieties in affected belts.\n'
            '• Ratoon (khodwa) care: Do NOT ratoon Red Rot or heavily Yellow Leaf-affected fields; rotate with rice. In healthy ratoons, practice stubble shaving, trash mulching, and Trichoderma application.',
        },
      );
    }

    if (advisory != null) {
      return _formatLocalizedAdvisory(
        advisory: advisory,
        diagnosisContext: diagnosisContext,
        languageCode: languageCode,
      );
    }

    return _withHeader(
      languageCode: languageCode,
      en: 'Sugarcane Agronomist (Offline Mode)',
      hi: 'गन्ना कृषि विशेषज्ञ (ऑफ़लाइन मोड)',
      mr: 'ऊस कृषी तज्ज्ञ (ऑफलाइन मोड)',
      body: switch (languageCode) {
        'mr' =>
          'मी तांबूस सड, तांबेरा, मोझेक, पिवळी पाने, ५०–५२°C बेणे प्रक्रिया, MPKV राहुरी / VSI पुणे वाण (Co 86032, CoM 0265) आणि गुंठा फवारणी प्रमाणाबद्दल ऑफलाइन मदत करू शकतो.',
        'hi' =>
          'मैं लाल सड़न, तांबेरा (रस्ट), मोज़ेक, पीली पत्ती, 50–52°C बीज उपचार, MPKV राहुरी / VSI पुणे किस्में (Co 86032, CoM 0265) और गुंठा छिड़काव मात्रा पर ऑफलाइन मदद कर सकता हूँ।',
        _ =>
          'I can help offline with Red Rot, Rust, Mosaic, Yellow Leaf, 50–52°C sett treatment, MPKV Rahuri / VSI Pune varieties (Co 86032, CoM 0265), and Guntha/Acre spray calculations.',
      },
    );
  }

  String _formatLocalizedAdvisory({
    required DiseaseAdvisory advisory,
    required DiagnosisResult? diagnosisContext,
    required String languageCode,
  }) {
    final sections = <String>[];

    if (diagnosisContext != null &&
        diagnosisContext.predictedClass == advisory.className) {
      final pct = (diagnosisContext.confidence * 100).toStringAsFixed(1);
      sections.add('${advisory.displayName} ($pct%)');
    }

    sections.add('${advisory.pathogen} (${advisory.pathogenType})');
    sections.add(advisory.confirmationCheck);
    if (advisory.immediateActions.isNotEmpty) {
      sections.add('• ${advisory.immediateActions.join('\n• ')}');
    }
    if (advisory.bioAgents.isNotEmpty) {
      sections.add('• ${advisory.bioAgents.join('\n• ')}');
    }
    if (advisory.chemicalControl.isNotEmpty) {
      sections.add('• ${advisory.chemicalControl.join('\n• ')}');
    }
    sections.add(advisory.antibioticsNote);
    if (advisory.prevention.isNotEmpty) {
      sections.add('• ${advisory.prevention.join('\n• ')}');
    }

    return _withHeader(
      languageCode: languageCode,
      en: '${advisory.displayName} — Offline Advisory',
      hi: '${advisory.displayName} — ऑफ़लाइन सलाह',
      mr: '${advisory.displayName} — ऑफलाइन सल्ला',
      body: sections.join('\n\n'),
    );
  }

  String? _detectDiseaseClass(
    String lowerQuery,
    DiagnosisResult? diagnosisContext,
  ) {
    if (_matchesAny(lowerQuery, [
      'red rot',
      'redrot',
      'colletotrichum',
      'लाल सड़न',
      'लाल सडन',
      'तांबूस सड',
      'लाल सड',
    ])) {
      return 'RedRot';
    }
    if (_matchesAny(lowerQuery, [
      'rust',
      'puccinia',
      'तांबेरा',
      'रतुआ',
      'गेरुआ',
    ])) {
      return 'Rust';
    }
    if (_matchesAny(lowerQuery, [
      'mosaic',
      'scmv',
      'मोज़ेक',
      'मोझेक',
    ])) {
      return 'Mosaic';
    }
    if (_matchesAny(lowerQuery, [
      'yellow',
      'scylv',
      'midrib',
      'पीली पत्ती',
      'पिवळी पाने',
      'पिवळेपणा',
    ])) {
      return 'Yellow';
    }
    if (_matchesAny(lowerQuery, [
      'healthy',
      'स्वस्थ',
      'निरोगी',
    ])) {
      return 'Healthy';
    }
    return diagnosisContext?.predictedClass;
  }

  bool _matchesAny(String text, List<String> terms) {
    for (final term in terms) {
      if (text.contains(term)) {
        return true;
      }
    }
    return false;
  }

  String _withHeader({
    required String languageCode,
    required String en,
    required String hi,
    required String mr,
    required String body,
  }) {
    final title = switch (languageCode) {
      'hi' => hi,
      'mr' => mr,
      _ => en,
    };
    return '**$title**\n\n$body';
  }
}
