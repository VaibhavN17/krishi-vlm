import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Wraps Text-to-Speech (TTS) and Speech-to-Text (STT) for Marathi, Hindi, and English.
class VoiceService {
  final FlutterTts _tts = FlutterTts();
  final SpeechToText _stt = SpeechToText();

  final ValueNotifier<bool> isSpeaking = ValueNotifier<bool>(false);
  final ValueNotifier<String?> activeSpeakingId = ValueNotifier<String?>(null);
  final ValueNotifier<bool> isListening = ValueNotifier<bool>(false);
  final ValueNotifier<String> liveTranscript = ValueNotifier<String>('');

  bool _ttsConfigured = false;
  bool _sttAvailable = false;
  bool _sttInitialized = false;

  /// Maps app language code (`mr`, `hi`, `en`) to Indian locale tag (`mr-IN`, `hi-IN`, `en-IN`).
  static String localeTagFor(String languageCode) {
    switch (languageCode) {
      case 'mr':
        return 'mr-IN';
      case 'hi':
        return 'hi-IN';
      default:
        return 'en-IN';
    }
  }

  Future<void> _ensureTtsConfigured() async {
    if (_ttsConfigured) return;
    _tts.setStartHandler(() {
      isSpeaking.value = true;
    });
    _tts.setCompletionHandler(() {
      isSpeaking.value = false;
      activeSpeakingId.value = null;
    });
    _tts.setCancelHandler(() {
      isSpeaking.value = false;
      activeSpeakingId.value = null;
    });
    _tts.setErrorHandler((_) {
      isSpeaking.value = false;
      activeSpeakingId.value = null;
    });
    await _tts.setSpeechRate(0.46);
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);
    _ttsConfigured = true;
  }

  Future<void> speak(
    String text, {
    required String languageCode,
    String? utteranceId,
  }) async {
    final cleaned = _cleanMarkdownForSpeech(text);
    if (cleaned.isEmpty) return;

    await _ensureTtsConfigured();
    await stopSpeaking();

    final primaryLocale = localeTagFor(languageCode);
    final candidates = <String>[
      primaryLocale,
      if (languageCode == 'mr') 'hi-IN',
      'en-IN',
      'en-US',
    ];

    for (final candidate in candidates) {
      try {
        final available = await _tts.isLanguageAvailable(candidate);
        if (available == true || available == 1) {
          await _tts.setLanguage(candidate);
          break;
        }
      } catch (_) {
        // Continue trying fallback locales.
      }
    }

    activeSpeakingId.value = utteranceId;
    isSpeaking.value = true;
    await _tts.speak(cleaned);
  }

  Future<void> stopSpeaking() async {
    try {
      await _tts.stop();
    } catch (_) {}
    isSpeaking.value = false;
    activeSpeakingId.value = null;
  }

  Future<bool> startListening({
    required String languageCode,
    required ValueChanged<String> onResult,
    VoidCallback? onUnavailable,
  }) async {
    await stopSpeaking();

    if (!_sttInitialized) {
      try {
        _sttAvailable = await _stt.initialize(
          onStatus: (status) {
            if (status == 'done' || status == 'notListening') {
              isListening.value = false;
            }
          },
          onError: (_) {
            isListening.value = false;
          },
        );
      } catch (_) {
        _sttAvailable = false;
      }
      _sttInitialized = true;
    }

    if (!_sttAvailable) {
      isListening.value = false;
      onUnavailable?.call();
      return false;
    }

    liveTranscript.value = '';
    isListening.value = true;

    final targetLocale = localeTagFor(languageCode);
    String? chosenLocaleId;
    try {
      final locales = await _stt.locales();
      final normalizedTarget = targetLocale.replaceAll('-', '_').toLowerCase();
      for (final loc in locales) {
        final id = loc.localeId.replaceAll('-', '_').toLowerCase();
        if (id == normalizedTarget ||
            id.startsWith('${languageCode.toLowerCase()}_')) {
          chosenLocaleId = loc.localeId;
          break;
        }
      }
    } catch (_) {}

    await _stt.listen(
      listenOptions: SpeechListenOptions(
        localeId: chosenLocaleId ?? targetLocale,
        listenMode: ListenMode.dictation,
        partialResults: true,
        cancelOnError: true,
      ),
      onResult: (result) {
        final words = result.recognizedWords.trim();
        liveTranscript.value = words;
        if (words.isNotEmpty) {
          onResult(words);
        }
        if (result.finalResult) {
          isListening.value = false;
        }
      },
    );
    return true;
  }

  Future<void> stopListening() async {
    try {
      await _stt.stop();
    } catch (_) {}
    isListening.value = false;
  }

  String _cleanMarkdownForSpeech(String raw) {
    return raw
        .replaceAll(RegExp(r'\*\*|\*|_'), '')
        .replaceAll('•', '. ')
        .replaceAll('\n', '. ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  void dispose() {
    _tts.stop();
    _stt.stop();
    isSpeaking.dispose();
    activeSpeakingId.dispose();
    isListening.dispose();
    liveTranscript.dispose();
  }
}
