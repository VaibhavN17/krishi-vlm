import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/chat_message.dart';
import '../models/diagnosis_result.dart';
import '../models/user_account.dart';
import 'local_database_service.dart';
import 'storage_service.dart';

/// Result of attempting to synchronize local records with the remote database.
enum SyncOutcome {
  synced,
  nothingPending,
  offline,
  noEndpointConfigured,
  failed,
}

/// Live snapshot observed by UI badges, Reports storage summary, and Profile.
class SyncSnapshot {
  final bool isOnline;
  final bool isSyncing;
  final bool hasRemoteEndpoint;
  final int pendingCount;
  final int pendingUsers;
  final int pendingReports;
  final int pendingChats;
  final DateTime? lastSyncAt;
  final String? lastError;

  const SyncSnapshot({
    this.isOnline = false,
    this.isSyncing = false,
    this.hasRemoteEndpoint = false,
    this.pendingCount = 0,
    this.pendingUsers = 0,
    this.pendingReports = 0,
    this.pendingChats = 0,
    this.lastSyncAt,
    this.lastError,
  });

  SyncSnapshot copyWith({
    bool? isOnline,
    bool? isSyncing,
    bool? hasRemoteEndpoint,
    int? pendingCount,
    int? pendingUsers,
    int? pendingReports,
    int? pendingChats,
    DateTime? lastSyncAt,
    String? lastError,
    bool clearError = false,
  }) {
    return SyncSnapshot(
      isOnline: isOnline ?? this.isOnline,
      isSyncing: isSyncing ?? this.isSyncing,
      hasRemoteEndpoint: hasRemoteEndpoint ?? this.hasRemoteEndpoint,
      pendingCount: pendingCount ?? this.pendingCount,
      pendingUsers: pendingUsers ?? this.pendingUsers,
      pendingReports: pendingReports ?? this.pendingReports,
      pendingChats: pendingChats ?? this.pendingChats,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      lastError: clearError ? null : (lastError ?? this.lastError),
    );
  }
}

/// Local-first synchronization engine reading admin-configured remote database
/// settings from [AppConfig]. Every chat, scan report, and farmer profile
/// record is saved locally first in SQLite and synced when Internet is available.
class RemoteSyncService {
  static const Duration _timeout = Duration(seconds: 12);

  final StorageService _storageService;
  final http.Client _httpClient;
  final Future<bool> Function()? _internetChecker;
  final String _remoteUrl;
  final String _remoteApiKey;
  final String _remoteProvider;

  final ValueNotifier<SyncSnapshot> syncState = ValueNotifier<SyncSnapshot>(
    const SyncSnapshot(),
  );

  bool _syncInFlight = false;
  Future<SyncOutcome>? _inFlightFuture;

  RemoteSyncService({
    required StorageService storageService,
    http.Client? httpClient,
    Future<bool> Function()? internetChecker,
    String? remoteDatabaseUrlOverride,
    String? remoteDatabaseApiKeyOverride,
    String? remoteDatabaseProviderOverride,
  })  : _storageService = storageService,
        _httpClient = httpClient ?? http.Client(),
        _internetChecker = internetChecker,
        _remoteUrl =
            (remoteDatabaseUrlOverride ?? AppConfig.remoteDatabaseUrl).trim(),
        _remoteApiKey =
            (remoteDatabaseApiKeyOverride ?? AppConfig.remoteDatabaseApiKey)
                .trim(),
        _remoteProvider =
            (remoteDatabaseProviderOverride ?? AppConfig.remoteDatabaseProvider)
                .trim();

  LocalDatabaseService get _db => _storageService.localDb;

  /// Verifies actual Internet reachability (not only Wi-Fi/mobile interface state).
  Future<bool> hasInternetAccess() async {
    if (_internetChecker != null) {
      return _internetChecker();
    }
    try {
      final result = await InternetAddress.lookup(
        'dns.google',
      ).timeout(const Duration(seconds: 4));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Refreshes online status, endpoint availability, and pending record counts.
  Future<void> refreshStatus({String? userId}) async {
    final uid = userId ?? await _storageService.getActiveUserId();
    final counts = uid != null
        ? await _db.countPendingSync(uid)
        : const PendingSyncCounts(users: 0, reports: 0, chats: 0);
    final lastSync = await _storageService.getLastSyncAt();
    final online = await hasInternetAccess();

    syncState.value = syncState.value.copyWith(
      isOnline: online,
      hasRemoteEndpoint: _remoteUrl.isNotEmpty,
      pendingCount: counts.total,
      pendingUsers: counts.users,
      pendingReports: counts.reports,
      pendingChats: counts.chats,
      lastSyncAt: lastSync,
    );
  }

  /// Pushes all pending local users, scan reports, and chat messages for [userId]
  /// to the admin-configured remote database if Internet access is available.
  Future<SyncOutcome> syncPending({String? userId}) async {
    if (_syncInFlight && _inFlightFuture != null) {
      await _inFlightFuture;
    }
    final uid = userId ?? await _storageService.getActiveUserId();
    if (uid == null || uid.isEmpty) return SyncOutcome.nothingPending;

    final future = _performSync(uid);
    _inFlightFuture = future;
    return future;
  }

  Future<SyncOutcome> _performSync(String uid) async {
    _syncInFlight = true;
    syncState.value = syncState.value.copyWith(
      isSyncing: true,
      clearError: true,
    );

    try {
      final counts = await _db.countPendingSync(uid);
      final online = await hasInternetAccess();

      syncState.value = syncState.value.copyWith(
        isOnline: online,
        hasRemoteEndpoint: _remoteUrl.isNotEmpty,
        pendingCount: counts.total,
        pendingUsers: counts.users,
        pendingReports: counts.reports,
        pendingChats: counts.chats,
      );

      if (!online) {
        return SyncOutcome.offline;
      }

      if (counts.total == 0) {
        return SyncOutcome.nothingPending;
      }

      if (_remoteUrl.isEmpty) {
        return SyncOutcome.noEndpointConfigured;
      }

      final pendingUsers = await _db.getPendingUsers(uid);
      final pendingReports = await _db.getPendingReports(uid);
      final pendingChats = await _db.getPendingChatMessages(uid);

      final provider = _resolveProvider(_remoteUrl, _remoteProvider);
      await _pushToRemote(
        provider: provider,
        baseUrl: _remoteUrl,
        apiKey: _remoteApiKey.isEmpty ? null : _remoteApiKey,
        userId: uid,
        users: pendingUsers,
        reports: pendingReports,
        chats: pendingChats,
      );

      final now = DateTime.now();
      for (final u in pendingUsers) {
        await _db.markUserSynced(u.id, now);
      }
      await _db.markReportsSynced(
        pendingReports.map((e) => e.id).toList(),
        now,
      );
      await _db.markChatMessagesSynced(
        pendingChats.map((e) => e.id).toList(),
        now,
      );
      await _storageService.setLastSyncAt(now);

      final updatedCounts = await _db.countPendingSync(uid);
      syncState.value = syncState.value.copyWith(
        isOnline: true,
        pendingCount: updatedCounts.total,
        pendingUsers: updatedCounts.users,
        pendingReports: updatedCounts.reports,
        pendingChats: updatedCounts.chats,
        lastSyncAt: now,
        clearError: true,
      );
      return SyncOutcome.synced;
    } catch (e) {
      syncState.value = syncState.value.copyWith(
        lastError: e.toString(),
      );
      return SyncOutcome.failed;
    } finally {
      _syncInFlight = false;
      _inFlightFuture = null;
      syncState.value = syncState.value.copyWith(isSyncing: false);
    }
  }

  String _resolveProvider(String baseUrl, String configured) {
    if (configured.isNotEmpty && configured != 'auto') return configured;
    final lower = baseUrl.toLowerCase();
    if (lower.contains('firebaseio.com') ||
        lower.contains('firebasedatabase.app')) {
      return 'firebase_rtdb';
    }
    if (lower.contains('supabase.co') || lower.contains('/rest/v1')) {
      return 'supabase';
    }
    return 'custom_rest';
  }

  Future<void> _pushToRemote({
    required String provider,
    required String baseUrl,
    required String? apiKey,
    required String userId,
    required List<UserAccount> users,
    required List<DiagnosisResult> reports,
    required List<ChatMessage> chats,
  }) async {
    final cleanBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;

    switch (provider) {
      case 'firebase_rtdb':
        final authQuery = (apiKey != null && apiKey.isNotEmpty)
            ? '?auth=${Uri.encodeQueryComponent(apiKey)}'
            : '';
        final payload = <String, dynamic>{};
        for (final u in users) {
          payload['users/${u.id}'] = u.toRemoteJson();
        }
        for (final r in reports) {
          payload['scan_reports/$userId/${r.id}'] = r.toRemoteJson();
        }
        for (final c in chats) {
          payload['chat_messages/$userId/${c.id}'] = c.toRemoteJson();
        }
        final uri = Uri.parse('$cleanBase/.json$authQuery');
        final res = await _httpClient
            .patch(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(payload),
            )
            .timeout(_timeout);
        if (res.statusCode < 200 || res.statusCode >= 300) {
          throw HttpException('Firebase RTDB sync HTTP ${res.statusCode}');
        }
        return;

      case 'supabase':
        final restBase = cleanBase.endsWith('/rest/v1')
            ? cleanBase
            : '$cleanBase/rest/v1';
        final headers = <String, String>{
          'Content-Type': 'application/json',
          'Prefer': 'resolution=merge-duplicates',
          if (apiKey != null && apiKey.isNotEmpty) ...{
            'apikey': apiKey,
            'Authorization': 'Bearer $apiKey',
          },
        };
        if (users.isNotEmpty) {
          await _postJson(
            Uri.parse('$restBase/users'),
            headers,
            users.map((u) => u.toRemoteJson()).toList(),
          );
        }
        if (reports.isNotEmpty) {
          await _postJson(
            Uri.parse('$restBase/scan_reports'),
            headers,
            reports.map((r) => r.toRemoteJson()).toList(),
          );
        }
        if (chats.isNotEmpty) {
          await _postJson(
            Uri.parse('$restBase/chat_messages'),
            headers,
            chats.map((c) => c.toRemoteJson()).toList(),
          );
        }
        return;

      default:
        final headers = <String, String>{
          'Content-Type': 'application/json',
          if (apiKey != null && apiKey.isNotEmpty)
            'Authorization': 'Bearer $apiKey',
        };
        await _postJson(
          Uri.parse(cleanBase),
          headers,
          {
            'user_id': userId,
            'users': users.map((u) => u.toRemoteJson()).toList(),
            'scan_reports': reports.map((r) => r.toRemoteJson()).toList(),
            'chat_messages': chats.map((c) => c.toRemoteJson()).toList(),
            'synced_at': DateTime.now().toIso8601String(),
          },
        );
    }
  }

  Future<void> _postJson(
    Uri uri,
    Map<String, String> headers,
    Object body,
  ) async {
    final res = await _httpClient
        .post(uri, headers: headers, body: jsonEncode(body))
        .timeout(_timeout);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw HttpException('Database sync returned HTTP ${res.statusCode}');
    }
  }

  void dispose() {
    syncState.dispose();
  }
}
