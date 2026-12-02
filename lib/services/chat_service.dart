import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/chat_message.dart';
import '../models/diagnosis_result.dart';
import '../models/user_account.dart';
import 'advisory_service.dart';
import 'storage_service.dart';

/// Sugarcane agronomist chat service using admin-configured Gemini AI online
/// (with multimodal leaf photos, chat history, scan & farmer land context)
/// and returning an honest connectivity notice when offline/unreachable.
class ChatService {
  static const Duration _requestTimeout = Duration(seconds: 25);

  final AdvisoryService _advisoryService;
  final http.Client _httpClient;
  final String _apiKey;
  final String _model;
  final Future<bool> Function()? _internetChecker;

  ChatService({
    required AdvisoryService advisoryService,
    StorageService? storageService,
    http.Client? httpClient,
    String? geminiApiKeyOverride,
    String? geminiModelOverride,
    Future<bool> Function()? internetChecker,
  })  : _advisoryService = advisoryService,
        _httpClient = httpClient ?? http.Client(),
        _apiKey = (geminiApiKeyOverride ?? AppConfig.geminiApiKey).trim(),
        _model = (geminiModelOverride ?? AppConfig.geminiModel).trim(),
        _internetChecker = internetChecker;

  Uri get _endpoint => Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent',
      );

  Future<bool> _hasInternet() async {
    if (_internetChecker != null) {
      return _internetChecker();
    }
    try {
      final res = await InternetAddress.lookup(
        'dns.google',
      ).timeout(const Duration(seconds: 3));
      return res.isNotEmpty && res.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Sends [userMessage] (and optional [imagePath]) with [diagnosisContext],
  /// prior chat [history], [recentReports], and [farmerProfile] context.
  Future<ChatMessage> sendMessage({
    required String userMessage,
    List<ChatMessage> history = const [],
    DiagnosisResult? diagnosisContext,
    List<DiagnosisResult> recentReports = const [],
    UserAccount? farmerProfile,
    String? imagePath,
    String? userId,
    String languageCode = 'en',
  }) async {
    await _advisoryService.ensureLoaded(languageCode: languageCode);

    final trimmed = userMessage.trim();
    final online = await _hasInternet();

    if (!online) {
      return _buildNoInternetReply(
        languageCode: languageCode,
        diagnosisContext: diagnosisContext,
        hasNewPhoto: imagePath != null && imagePath.isNotEmpty,
        userId: userId,
      );
    }

    if (_apiKey.isEmpty) {
      return _buildServiceUnavailableReply(
        languageCode: languageCode,
        diagnosisContext: diagnosisContext,
        hasNewPhoto: imagePath != null && imagePath.isNotEmpty,
        userId: userId,
      );
    }

    try {
      final replyText = await _callGemini(
        apiKey: _apiKey,
        userMessage: trimmed,
        history: history,
        diagnosisContext: diagnosisContext,
        recentReports: recentReports,
        farmerProfile: farmerProfile,
        imagePath: imagePath,
        languageCode: languageCode,
      );

      return ChatMessage(
        id: '${DateTime.now().microsecondsSinceEpoch}_ai',
        userId: userId,
        role: ChatRole.assistant,
        text: replyText,
        timestamp: DateTime.now(),
        source: ChatSource.gemini,
        attachedDiagnosisId: diagnosisContext?.id,
        attachedDiagnosisLabel: diagnosisContext?.predictedClass,
        syncStatus: 'pending',
      );
    } on SocketException {
      return _buildNoInternetReply(
        languageCode: languageCode,
        diagnosisContext: diagnosisContext,
        hasNewPhoto: imagePath != null && imagePath.isNotEmpty,
        userId: userId,
      );
    } on TimeoutException {
      return _buildNoInternetReply(
        languageCode: languageCode,
        diagnosisContext: diagnosisContext,
        hasNewPhoto: imagePath != null && imagePath.isNotEmpty,
        userId: userId,
      );
    } on http.ClientException {
      return _buildNoInternetReply(
        languageCode: languageCode,
        diagnosisContext: diagnosisContext,
        hasNewPhoto: imagePath != null && imagePath.isNotEmpty,
        userId: userId,
      );
    } catch (_) {
      return _buildServiceUnavailableReply(
        languageCode: languageCode,
        diagnosisContext: diagnosisContext,
        hasNewPhoto: imagePath != null && imagePath.isNotEmpty,
        userId: userId,
      );
    }
  }

  Future<String> _callGemini({
    required String apiKey,
    required String userMessage,
    required List<ChatMessage> history,
    required DiagnosisResult? diagnosisContext,
    required List<DiagnosisResult> recentReports,
    required UserAccount? farmerProfile,
    required String? imagePath,
    required String languageCode,
  }) async {
    final systemPrompt = _buildSystemPrompt(
      diagnosisContext: diagnosisContext,
      history: history,
      recentReports: recentReports,
      farmerProfile: farmerProfile,
      languageCode: languageCode,
    );

    final contents = <Map<String, dynamic>>[];
    final recent = history.length > 12
        ? history.sublist(history.length - 12)
        : history;

    for (final msg in recent) {
      if (msg.text.trim().isEmpty && !msg.hasImage) continue;
      if (msg.isError) continue;
      final prefix = msg.attachedDiagnosisLabel != null
          ? '[Scan context: ${msg.attachedDiagnosisLabel}] '
          : '';
      contents.add({
        'role': msg.isUser ? 'user' : 'model',
        'parts': [
          {'text': '$prefix${msg.text}'.trim()},
        ],
      });
    }

    final currentParts = <Map<String, dynamic>>[
      if (userMessage.isNotEmpty) {'text': userMessage},
    ];

    if (imagePath != null && imagePath.isNotEmpty) {
      final file = File(imagePath);
      if (await file.exists()) {
        final bytes = await file.readAsBytes();
        currentParts.add({
          'inline_data': {
            'mime_type': _mimeTypeFor(imagePath),
            'data': base64Encode(bytes),
          },
        });
      }
    }

    if (currentParts.isEmpty) {
      currentParts.add({'text': 'Analyze this sugarcane leaf.'});
    }

    contents.add({
      'role': 'user',
      'parts': currentParts,
    });

    final body = jsonEncode({
      'system_instruction': {
        'parts': [
          {'text': systemPrompt},
        ],
      },
      'contents': contents,
      'generationConfig': {
        'temperature': 0.35,
        'maxOutputTokens': 950,
      },
    });

    final response = await _httpClient
        .post(
          _endpoint,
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
        uri: _endpoint,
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

  String _mimeTypeFor(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  String _buildSystemPrompt({
    required DiagnosisResult? diagnosisContext,
    required List<ChatMessage> history,
    required List<DiagnosisResult> recentReports,
    required UserAccount? farmerProfile,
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
        'Answer the user\'s exact question directly, concisely, and practically using the conversation history, any attached leaf photo/scan, and the farmer\'s land details. '
        'Key agronomic rules: '
        '1) Warn that antibiotics do NOT cure fungal (Red Rot, Rust) or viral (Mosaic, Yellow Leaf) sugarcane diseases. '
        '2) Recommend physical field checks when relevant (splitting Red Rot stalks, checking Rust undersides, checking Yellow Leaf midribs). '
        '3) Use MPKV/VSI guidance (bio-agents Trichoderma viride & Pseudomonas fluorescens, aphid vector control for viral diseases, Co 86032 / CoM 0265, ratoon/khodwa care, 50-52C hot-water sett treatment, Guntha/Acre math: 40 Guntha = 1 Acre, 200 L water/Acre).',
      );

    if (farmerProfile != null) {
      buffer
        ..writeln('\nFarmer & Land Context:')
        ..writeln('- Farmer: ${farmerProfile.fullName}')
        ..writeln(
          '- Land Area: ${farmerProfile.farmAreaAcres.toStringAsFixed(2)} Acres (${farmerProfile.farmAreaGuntha} Guntha)',
        );
      if (farmerProfile.village.isNotEmpty) {
        buffer.writeln('- Village/Taluka: ${farmerProfile.village}');
      }
      if (farmerProfile.caneVariety.isNotEmpty) {
        buffer.writeln('- Sugarcane Variety: ${farmerProfile.caneVariety}');
      }
      if (farmerProfile.soilType.isNotEmpty) {
        buffer.writeln('- Soil Type: ${farmerProfile.soilType}');
      }
      if (farmerProfile.irrigationType.isNotEmpty) {
        buffer.writeln('- Irrigation: ${farmerProfile.irrigationType}');
      }
      if (farmerProfile.plantingType.isNotEmpty) {
        buffer.writeln('- Planting Stage: ${farmerProfile.plantingType}');
      }
    }

    if (diagnosisContext != null) {
      final advisory = _advisoryService.getAdvisory(
        diagnosisContext.predictedClass,
        languageCode: languageCode,
      );
      final pct = (diagnosisContext.confidence * 100).toStringAsFixed(1);
      buffer
        ..writeln('\nActive Leaf Scan Context:')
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
    } else {
      final historyDisease = _inferDiseaseFromHistory(history);
      if (historyDisease != null) {
        buffer.writeln(
          '\nOngoing Chat Context: Earlier turns discussed $historyDisease.',
        );
      }
      if (recentReports.isNotEmpty) {
        final summary = recentReports
            .take(3)
            .map(
              (r) =>
                  '${r.predictedClass} (${(r.confidence * 100).toStringAsFixed(0)}%)',
            )
            .join(', ');
        buffer.writeln('\nFarmer Recent Saved Leaf Scans: $summary');
      }
    }

    return buffer.toString();
  }

  ChatMessage _buildNoInternetReply({
    required String languageCode,
    required DiagnosisResult? diagnosisContext,
    required bool hasNewPhoto,
    required String? userId,
  }) {
    final scanLine = _offlinePhotoScanSummary(
      languageCode: languageCode,
      diagnosisContext: diagnosisContext,
      hasNewPhoto: hasNewPhoto,
    );

    final baseNotice = switch (languageCode) {
      'mr' =>
        'माझ्याकडे सध्या इंटरनेट कनेक्टिव्हिटी नाही, त्यामुळे मी तुम्हाला योग्य उत्तर देऊ शकत नाही. तुमचा मेसेज फोनमध्ये जतन केला आहे—कृपया इंटरनेट सुरू करून पुन्हा विचारा.',
      'hi' =>
        'मेरे पास अभी इंटरनेट कनेक्टिविटी नहीं है, इसलिए मैं आपको सही जवाब नहीं दे सकता। आपका संदेश फोन में सेव कर लिया गया है—कृपया इंटरनेट से जुड़कर फिर से पूछें।',
      _ =>
        "I don't have Internet connectivity right now, so I can't respond to you properly. Your message has been saved locally—please connect to the Internet and try again.",
    };

    final text = scanLine == null ? baseNotice : '$scanLine\n\n$baseNotice';
    return ChatMessage(
      id: '${DateTime.now().microsecondsSinceEpoch}_off',
      userId: userId,
      role: ChatRole.assistant,
      text: text,
      timestamp: DateTime.now(),
      source: ChatSource.offline,
      attachedDiagnosisId: diagnosisContext?.id,
      attachedDiagnosisLabel: diagnosisContext?.predictedClass,
      isError: true,
      syncStatus: 'pending',
    );
  }

  ChatMessage _buildServiceUnavailableReply({
    required String languageCode,
    required DiagnosisResult? diagnosisContext,
    required bool hasNewPhoto,
    required String? userId,
  }) {
    final scanLine = _offlinePhotoScanSummary(
      languageCode: languageCode,
      diagnosisContext: diagnosisContext,
      hasNewPhoto: hasNewPhoto,
    );

    final baseNotice = switch (languageCode) {
      'mr' =>
        'सध्या AI सेवेशी संपर्क होऊ शकत नाही, त्यामुळे मी तुमच्या प्रश्नाचे योग्य उत्तर देऊ शकत नाही. तुमचा मेसेज स्थानिक पातळीवर जतन केला आहे—कृपया थोड्या वेळाने पुन्हा प्रयत्न करा.',
      'hi' =>
        'अभी AI सेवा से संपर्क नहीं हो पा रहा है, इसलिए मैं आपके सवाल का सही जवाब नहीं दे सकता। आपका संदेश स्थानीय रूप से सहेजा गया है—कृपया कुछ देर बाद पुनः प्रयास करें।',
      _ =>
        "I can't reach the AI assistant right now, so I can't respond to you properly. Your message is saved locally—please try again shortly.",
    };

    final text = scanLine == null ? baseNotice : '$scanLine\n\n$baseNotice';
    return ChatMessage(
      id: '${DateTime.now().microsecondsSinceEpoch}_off',
      userId: userId,
      role: ChatRole.assistant,
      text: text,
      timestamp: DateTime.now(),
      source: ChatSource.offline,
      attachedDiagnosisId: diagnosisContext?.id,
      attachedDiagnosisLabel: diagnosisContext?.predictedClass,
      isError: true,
      syncStatus: 'pending',
    );
  }

  String? _offlinePhotoScanSummary({
    required String languageCode,
    required DiagnosisResult? diagnosisContext,
    required bool hasNewPhoto,
  }) {
    if (!hasNewPhoto || diagnosisContext == null) return null;
    final advisory = _advisoryService.getAdvisory(
      diagnosisContext.predictedClass,
      languageCode: languageCode,
    );
    final label = advisory?.displayName ?? diagnosisContext.predictedClass;
    final pct = (diagnosisContext.confidence * 100).toStringAsFixed(1);

    return switch (languageCode) {
      'mr' => '**ऑफलाइन पान तपासणी:** $label ($pct%) — अहवाल विभागात जतन केले.',
      'hi' => '**ऑफ़लाइन पत्ती जांच:** $label ($pct%) — रिपोर्ट सेक्शन में सहेजा गया।',
      _ => '**On-Device Leaf Scan:** $label ($pct%) — saved in Reports.',
    };
  }

  String? _inferDiseaseFromHistory(List<ChatMessage> history) {
    for (var i = history.length - 1; i >= 0; i--) {
      final msg = history[i];
      if (msg.attachedDiagnosisLabel != null &&
          msg.attachedDiagnosisLabel!.isNotEmpty) {
        return msg.attachedDiagnosisLabel;
      }
    }
    return null;
  }
}
