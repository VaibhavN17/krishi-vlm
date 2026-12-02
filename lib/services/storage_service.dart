import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chat_message.dart';
import '../models/diagnosis_result.dart';
import '../models/user_account.dart';
import 'local_database_service.dart';

/// Persists scan history, chat messages, farmer profile/land details,
/// and active session locally first in SQLite (`sugarcane_doctor.db`).
class StorageService {
  static const String _legacyHistoryKey = 'sugarcane_scan_history_v1';
  static const String _legacyChatHistoryKey = 'sugarcane_chat_history_v1';
  static const String _languageKey = 'sugarcane_preferred_language_v1';
  static const String _activeUserIdKey = 'sugarcane_active_user_id_v1';
  static const String _lastSyncAtKey = 'sugarcane_last_sync_at_v1';
  static const String _migratedUsersKey = 'sugarcane_migrated_legacy_users_v1';
  static const String defaultUserId = 'local_default_user';

  final LocalDatabaseService localDb;

  StorageService({LocalDatabaseService? localDb})
      : localDb = localDb ?? LocalDatabaseService();

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<String> _resolvedUserId(String? userId) async {
    if (userId != null && userId.isNotEmpty) return userId;
    return await getActiveUserId() ?? defaultUserId;
  }

  Future<void> _migrateLegacyDataIfNeeded(String userId) async {
    final prefs = await _prefs;
    final migrated = prefs.getStringList(_migratedUsersKey) ?? [];
    if (migrated.contains(userId)) return;

    final legacyHistoryRaw = prefs.getString(_legacyHistoryKey);
    if (legacyHistoryRaw != null && legacyHistoryRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(legacyHistoryRaw) as List<dynamic>;
        for (final item in decoded.whereType<Map<String, dynamic>>()) {
          final report = DiagnosisResult.fromJson(item).copyWith(userId: userId);
          await localDb.upsertReport(report, userId: userId);
        }
        await prefs.remove(_legacyHistoryKey);
      } catch (_) {}
    }

    final legacyChatRaw = prefs.getString(_legacyChatHistoryKey);
    if (legacyChatRaw != null && legacyChatRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(legacyChatRaw) as List<dynamic>;
        for (final item in decoded.whereType<Map<String, dynamic>>()) {
          final msg = ChatMessage.fromJson(item).copyWith(userId: userId);
          await localDb.upsertChatMessage(msg, userId: userId);
        }
        await prefs.remove(_legacyChatHistoryKey);
      } catch (_) {}
    }

    migrated.add(userId);
    await prefs.setStringList(_migratedUsersKey, migrated);
  }

  // ---------------------------------------------------------------------------
  // Active Session & Farmer Accounts
  // ---------------------------------------------------------------------------

  Future<String?> getActiveUserId() async {
    final prefs = await _prefs;
    final id = prefs.getString(_activeUserIdKey);
    if (id == null || id.isEmpty) return null;
    return id;
  }

  Future<void> setActiveUserId(String? userId) async {
    final prefs = await _prefs;
    if (userId == null || userId.isEmpty) {
      await prefs.remove(_activeUserIdKey);
    } else {
      await prefs.setString(_activeUserIdKey, userId);
    }
  }

  Future<UserAccount?> getActiveUser() async {
    final id = await getActiveUserId();
    if (id == null) return null;
    return localDb.getUserById(id);
  }

  Future<void> saveUser(UserAccount user) => localDb.upsertUser(user);

  Future<UserAccount?> findUserByIdentifier(String identifier) =>
      localDb.getUserByIdentifier(identifier);

  // ---------------------------------------------------------------------------
  // Scan Reports (Local-first)
  // ---------------------------------------------------------------------------

  /// Loads saved diagnosis records sorted newest-first for the active user.
  Future<List<DiagnosisResult>> loadHistory({String? userId}) async {
    final uid = await _resolvedUserId(userId);
    await _migrateLegacyDataIfNeeded(uid);
    return localDb.loadReports(userId: uid);
  }

  /// Saves a new diagnosis locally first (marked pending sync).
  Future<void> saveDiagnosis(DiagnosisResult result, {String? userId}) async {
    final uid = await _resolvedUserId(userId);
    await localDb.upsertReport(
      result.copyWith(userId: uid, syncStatus: 'pending'),
      userId: uid,
    );
  }

  /// Updates an existing diagnosis entry (e.g. after XAI heatmap generation).
  Future<void> updateDiagnosis(DiagnosisResult updated, {String? userId}) async {
    final uid = await _resolvedUserId(userId);
    await localDb.upsertReport(
      updated.copyWith(userId: updated.userId ?? uid),
      userId: uid,
    );
  }

  /// Deletes a single diagnosis entry by [id].
  Future<void> deleteDiagnosis(String id) => localDb.deleteReport(id);

  /// Clears all saved diagnosis entries for the active user.
  Future<void> clearHistory({String? userId}) async {
    final uid = await _resolvedUserId(userId);
    await localDb.clearReports(uid);
  }

  // ---------------------------------------------------------------------------
  // Chat History (Local-first)
  // ---------------------------------------------------------------------------

  /// Loads saved agronomist chat messages in chronological order.
  Future<List<ChatMessage>> loadChatHistory({String? userId}) async {
    final uid = await _resolvedUserId(userId);
    await _migrateLegacyDataIfNeeded(uid);
    return localDb.loadChatMessages(userId: uid);
  }

  /// Appends or updates a single chat message locally first (pending sync).
  Future<void> saveChatMessage(ChatMessage message, {String? userId}) async {
    final uid = await _resolvedUserId(userId);
    await localDb.upsertChatMessage(
      message.copyWith(userId: uid, syncStatus: 'pending'),
      userId: uid,
    );
  }

  /// Persists agronomist chat messages locally.
  Future<void> saveChatHistory(
    List<ChatMessage> messages, {
    String? userId,
  }) async {
    final uid = await _resolvedUserId(userId);
    await localDb.saveAllChatMessages(messages, userId: uid);
  }

  /// Clears saved chat history for the active user.
  Future<void> clearChatHistory({String? userId}) async {
    final uid = await _resolvedUserId(userId);
    await localDb.clearChatMessages(userId: uid);
  }

  // ---------------------------------------------------------------------------
  // Preferences & Sync Timestamps
  // ---------------------------------------------------------------------------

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

  Future<DateTime?> getLastSyncAt() async {
    final prefs = await _prefs;
    final iso = prefs.getString(_lastSyncAtKey);
    if (iso == null || iso.isEmpty) return null;
    return DateTime.tryParse(iso);
  }

  Future<void> setLastSyncAt(DateTime time) async {
    final prefs = await _prefs;
    await prefs.setString(_lastSyncAtKey, time.toIso8601String());
  }
}
