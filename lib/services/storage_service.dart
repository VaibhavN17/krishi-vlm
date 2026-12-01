import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chat_message.dart';
import '../models/diagnosis_result.dart';

/// Persists scan history, optional Gemini API key, and chat preferences locally.
class StorageService {
  static const String _historyKey = 'sugarcane_scan_history_v1';
  static const String _geminiApiKeyKey = 'sugarcane_gemini_api_key_v1';
  static const String _languageKey = 'sugarcane_preferred_language_v1';
  static const String _chatHistoryKey = 'sugarcane_chat_history_v1';
  static const int _maxHistoryEntries = 100;
  static const int _maxChatEntries = 100;

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  /// Loads saved diagnosis records sorted newest-first.
  Future<List<DiagnosisResult>> loadHistory() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_historyKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final results = decoded
          .whereType<Map<String, dynamic>>()
          .map(DiagnosisResult.fromJson)
          .toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return results;
    } catch (_) {
      return [];
    }
  }

  /// Saves a new diagnosis at the top of the scan history.
  Future<void> saveDiagnosis(DiagnosisResult result) async {
    final history = await loadHistory();
    history.removeWhere((item) => item.id == result.id);
    history.insert(0, result);
    if (history.length > _maxHistoryEntries) {
      history.removeRange(_maxHistoryEntries, history.length);
    }
    await _persistHistory(history);
  }

  /// Updates an existing diagnosis entry (for example after XAI heatmap generation).
  Future<void> updateDiagnosis(DiagnosisResult updated) async {
    final history = await loadHistory();
    final index = history.indexWhere((item) => item.id == updated.id);
    if (index >= 0) {
      history[index] = updated;
      await _persistHistory(history);
    } else {
      await saveDiagnosis(updated);
    }
  }

  /// Deletes a single diagnosis entry by [id].
  Future<void> deleteDiagnosis(String id) async {
    final history = await loadHistory();
    history.removeWhere((item) => item.id == id);
    await _persistHistory(history);
  }

  /// Clears all saved diagnosis entries.
  Future<void> clearHistory() async {
    final prefs = await _prefs;
    await prefs.remove(_historyKey);
  }

  Future<void> _persistHistory(List<DiagnosisResult> history) async {
    final prefs = await _prefs;
    final encoded = jsonEncode(history.map((e) => e.toJson()).toList());
    await prefs.setString(_historyKey, encoded);
  }

  /// Reads the optional user-provided Gemini API key.
  Future<String?> getGeminiApiKey() async {
    final prefs = await _prefs;
    final key = prefs.getString(_geminiApiKeyKey)?.trim();
    if (key == null || key.isEmpty) {
      return null;
    }
    return key;
  }

  /// Saves or clears the optional Gemini API key.
  Future<void> setGeminiApiKey(String? apiKey) async {
    final prefs = await _prefs;
    final trimmed = apiKey?.trim() ?? '';
    if (trimmed.isEmpty) {
      await prefs.remove(_geminiApiKeyKey);
    } else {
      await prefs.setString(_geminiApiKeyKey, trimmed);
    }
  }

  /// Preferred assistant language code (`en`, `hi`, or `mr`).
  Future<String> getPreferredLanguage() async {
    final prefs = await _prefs;
    return prefs.getString(_languageKey) ?? 'en';
  }

  /// Persists preferred assistant language code (`en`, `hi`, or `mr`).
  Future<void> setPreferredLanguage(String languageCode) async {
    final prefs = await _prefs;
    await prefs.setString(_languageKey, languageCode);
  }

  /// Loads saved agronomist chat messages in chronological order.
  Future<List<ChatMessage>> loadChatHistory() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_chatHistoryKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(ChatMessage.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Persists agronomist chat messages locally.
  Future<void> saveChatHistory(List<ChatMessage> messages) async {
    final prefs = await _prefs;
    final trimmed = messages.length > _maxChatEntries
        ? messages.sublist(messages.length - _maxChatEntries)
        : messages;
    final encoded = jsonEncode(trimmed.map((e) => e.toJson()).toList());
    await prefs.setString(_chatHistoryKey, encoded);
  }

  /// Clears saved chat history.
  Future<void> clearChatHistory() async {
    final prefs = await _prefs;
    await prefs.remove(_chatHistoryKey);
  }
}
