import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../models/chat_message.dart';
import '../models/diagnosis_result.dart';
import '../models/user_account.dart';

/// Counts of locally queued records waiting to sync to the remote database.
class PendingSyncCounts {
  final int users;
  final int reports;
  final int chats;

  const PendingSyncCounts({
    required this.users,
    required this.reports,
    required this.chats,
  });

  int get total => users + reports + chats;
}

/// Offline-first SQLite database (`sugarcane_doctor.db`) with SharedPreferences
/// fallback for headless test environments where native SQLite is unavailable.
class LocalDatabaseService {
  static const String _dbName = 'sugarcane_doctor.db';
  static const int _dbVersion = 2;

  static const String _fbUsersKey = 'sugarcane_local_db_users_v1';
  static const String _fbReportsKey = 'sugarcane_local_db_reports_v1';
  static const String _fbChatsKey = 'sugarcane_local_db_chats_v1';

  Database? _db;
  bool _useFallback = false;
  Future<void>? _initFuture;

  Future<void> ensureInitialized() {
    if (_db != null || _useFallback) {
      return Future.value();
    }
    return _initFuture ??= _init();
  }

  Future<void> _init() async {
    try {
      final dbPath = await getDatabasesPath();
      final path = p.join(dbPath, _dbName);
      _db = await openDatabase(
        path,
        version: _dbVersion,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE users (
              id TEXT PRIMARY KEY,
              full_name TEXT NOT NULL,
              identifier TEXT NOT NULL UNIQUE,
              village TEXT NOT NULL,
              farm_area_acres REAL NOT NULL,
              soil_type TEXT NOT NULL DEFAULT '',
              irrigation_type TEXT NOT NULL DEFAULT '',
              cane_variety TEXT NOT NULL DEFAULT 'Co 86032',
              planting_type TEXT NOT NULL DEFAULT '',
              password_hash TEXT NOT NULL,
              salt TEXT NOT NULL,
              created_at TEXT NOT NULL,
              updated_at TEXT NOT NULL,
              sync_status TEXT NOT NULL,
              synced_at TEXT
            )
          ''');
          await db.execute('''
            CREATE TABLE scan_reports (
              id TEXT PRIMARY KEY,
              user_id TEXT NOT NULL,
              image_path TEXT NOT NULL,
              predicted_class TEXT NOT NULL,
              confidence REAL NOT NULL,
              status TEXT NOT NULL,
              probabilities_json TEXT NOT NULL,
              occlusion_heatmap_json TEXT,
              timestamp TEXT NOT NULL,
              sync_status TEXT NOT NULL,
              synced_at TEXT
            )
          ''');
          await db.execute('''
            CREATE TABLE chat_messages (
              id TEXT PRIMARY KEY,
              user_id TEXT NOT NULL,
              role TEXT NOT NULL,
              text TEXT NOT NULL,
              timestamp TEXT NOT NULL,
              source TEXT,
              attached_diagnosis_id TEXT,
              attached_diagnosis_label TEXT,
              image_path TEXT,
              is_error INTEGER NOT NULL,
              sync_status TEXT NOT NULL,
              synced_at TEXT
            )
          ''');
          await db.execute(
            'CREATE INDEX idx_reports_user ON scan_reports (user_id, timestamp DESC)',
          );
          await db.execute(
            'CREATE INDEX idx_chats_user ON chat_messages (user_id, timestamp ASC)',
          );
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute(
              "ALTER TABLE users ADD COLUMN soil_type TEXT NOT NULL DEFAULT ''",
            );
            await db.execute(
              "ALTER TABLE users ADD COLUMN irrigation_type TEXT NOT NULL DEFAULT ''",
            );
            await db.execute(
              "ALTER TABLE users ADD COLUMN cane_variety TEXT NOT NULL DEFAULT 'Co 86032'",
            );
            await db.execute(
              "ALTER TABLE users ADD COLUMN planting_type TEXT NOT NULL DEFAULT ''",
            );
          }
        },
      );
    } on MissingPluginException {
      _useFallback = true;
    } on UnimplementedError {
      _useFallback = true;
    } catch (_) {
      _useFallback = true;
    }
  }

  // ---------------------------------------------------------------------------
  // Users
  // ---------------------------------------------------------------------------

  Future<void> upsertUser(UserAccount user) async {
    await ensureInitialized();
    if (_useFallback) {
      final list = await _readFallbackList(_fbUsersKey);
      list.removeWhere((e) => e['id'] == user.id);
      list.add(user.toJson());
      await _writeFallbackList(_fbUsersKey, list);
      return;
    }

    await _db!.insert(
      'users',
      {
        'id': user.id,
        'full_name': user.fullName,
        'identifier': user.identifier,
        'village': user.village,
        'farm_area_acres': user.farmAreaAcres,
        'soil_type': user.soilType,
        'irrigation_type': user.irrigationType,
        'cane_variety': user.caneVariety,
        'planting_type': user.plantingType,
        'password_hash': user.passwordHash,
        'salt': user.salt,
        'created_at': user.createdAt.toIso8601String(),
        'updated_at': user.updatedAt.toIso8601String(),
        'sync_status': user.syncStatus,
        'synced_at': user.syncedAt?.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<UserAccount?> getUserById(String id) async {
    await ensureInitialized();
    if (_useFallback) {
      final list = await _readFallbackList(_fbUsersKey);
      for (final item in list) {
        if (item['id'] == id) return UserAccount.fromJson(item);
      }
      return null;
    }

    final rows = await _db!.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserAccount.fromJson(rows.first);
  }

  Future<UserAccount?> getUserByIdentifier(String identifier) async {
    await ensureInitialized();
    final normalized = identifier.trim().toLowerCase();
    if (_useFallback) {
      final list = await _readFallbackList(_fbUsersKey);
      for (final item in list) {
        if ((item['identifier'] as String? ?? '').toLowerCase() == normalized) {
          return UserAccount.fromJson(item);
        }
      }
      return null;
    }

    final rows = await _db!.query(
      'users',
      where: 'LOWER(identifier) = ?',
      whereArgs: [normalized],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserAccount.fromJson(rows.first);
  }

  Future<List<UserAccount>> getPendingUsers(String userId) async {
    await ensureInitialized();
    if (_useFallback) {
      final list = await _readFallbackList(_fbUsersKey);
      return list
          .where((e) => e['id'] == userId && e['sync_status'] != 'synced')
          .map(UserAccount.fromJson)
          .toList();
    }

    final rows = await _db!.query(
      'users',
      where: 'id = ? AND sync_status != ?',
      whereArgs: [userId, 'synced'],
    );
    return rows.map(UserAccount.fromJson).toList();
  }

  Future<void> markUserSynced(String userId, DateTime syncedAt) async {
    await ensureInitialized();
    final iso = syncedAt.toIso8601String();
    if (_useFallback) {
      final list = await _readFallbackList(_fbUsersKey);
      for (final item in list) {
        if (item['id'] == userId) {
          item['sync_status'] = 'synced';
          item['synced_at'] = iso;
        }
      }
      await _writeFallbackList(_fbUsersKey, list);
      return;
    }

    await _db!.update(
      'users',
      {'sync_status': 'synced', 'synced_at': iso},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // ---------------------------------------------------------------------------
  // Scan Reports
  // ---------------------------------------------------------------------------

  Future<List<DiagnosisResult>> loadReports({required String userId}) async {
    await ensureInitialized();
    if (_useFallback) {
      final list = await _readFallbackList(_fbReportsKey);
      final results = list
          .where((e) => (e['user_id'] ?? userId) == userId)
          .map(DiagnosisResult.fromJson)
          .toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return results;
    }

    final rows = await _db!.query(
      'scan_reports',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'timestamp DESC',
    );
    return rows.map(_reportFromRow).toList();
  }

  Future<void> upsertReport(
    DiagnosisResult result, {
    required String userId,
  }) async {
    await ensureInitialized();
    final scoped = result.copyWith(userId: result.userId ?? userId);
    if (_useFallback) {
      final list = await _readFallbackList(_fbReportsKey);
      list.removeWhere((e) => e['id'] == scoped.id);
      list.insert(0, scoped.toJson());
      await _writeFallbackList(_fbReportsKey, list);
      return;
    }

    await _db!.insert(
      'scan_reports',
      {
        'id': scoped.id,
        'user_id': scoped.userId ?? userId,
        'image_path': scoped.imagePath,
        'predicted_class': scoped.predictedClass,
        'confidence': scoped.confidence,
        'status': scoped.status,
        'probabilities_json': jsonEncode(scoped.probabilities),
        'occlusion_heatmap_json': scoped.occlusionHeatmap != null
            ? jsonEncode(scoped.occlusionHeatmap)
            : null,
        'timestamp': scoped.timestamp.toIso8601String(),
        'sync_status': scoped.syncStatus,
        'synced_at': scoped.syncedAt?.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteReport(String id) async {
    await ensureInitialized();
    if (_useFallback) {
      final list = await _readFallbackList(_fbReportsKey);
      list.removeWhere((e) => e['id'] == id);
      await _writeFallbackList(_fbReportsKey, list);
      return;
    }

    await _db!.delete('scan_reports', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearReports(String userId) async {
    await ensureInitialized();
    if (_useFallback) {
      final list = await _readFallbackList(_fbReportsKey);
      list.removeWhere((e) => e['user_id'] == userId);
      await _writeFallbackList(_fbReportsKey, list);
      return;
    }
    await _db!.delete(
      'scan_reports',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  Future<List<DiagnosisResult>> getPendingReports(String userId) async {
    await ensureInitialized();
    if (_useFallback) {
      final list = await _readFallbackList(_fbReportsKey);
      return list
          .where((e) => e['user_id'] == userId && e['sync_status'] != 'synced')
          .map(DiagnosisResult.fromJson)
          .toList();
    }

    final rows = await _db!.query(
      'scan_reports',
      where: 'user_id = ? AND sync_status != ?',
      whereArgs: [userId, 'synced'],
      orderBy: 'timestamp ASC',
    );
    return rows.map(_reportFromRow).toList();
  }

  Future<void> markReportsSynced(List<String> ids, DateTime syncedAt) async {
    if (ids.isEmpty) return;
    await ensureInitialized();
    final iso = syncedAt.toIso8601String();
    if (_useFallback) {
      final idSet = ids.toSet();
      final list = await _readFallbackList(_fbReportsKey);
      for (final item in list) {
        if (idSet.contains(item['id'])) {
          item['sync_status'] = 'synced';
          item['synced_at'] = iso;
        }
      }
      await _writeFallbackList(_fbReportsKey, list);
      return;
    }

    final batch = _db!.batch();
    for (final id in ids) {
      batch.update(
        'scan_reports',
        {'sync_status': 'synced', 'synced_at': iso},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
    await batch.commit(noResult: true);
  }

  // ---------------------------------------------------------------------------
  // Chat Messages
  // ---------------------------------------------------------------------------

  Future<List<ChatMessage>> loadChatMessages({required String userId}) async {
    await ensureInitialized();
    if (_useFallback) {
      final list = await _readFallbackList(_fbChatsKey);
      final msgs = list
          .where((e) => (e['user_id'] ?? userId) == userId)
          .map(ChatMessage.fromJson)
          .toList()
        ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
      return msgs;
    }

    final rows = await _db!.query(
      'chat_messages',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'timestamp ASC',
    );
    return rows.map(_chatFromRow).toList();
  }

  Future<void> upsertChatMessage(
    ChatMessage message, {
    required String userId,
  }) async {
    await ensureInitialized();
    final scoped = message.copyWith(userId: message.userId ?? userId);
    if (_useFallback) {
      final list = await _readFallbackList(_fbChatsKey);
      list.removeWhere((e) => e['id'] == scoped.id);
      list.add(scoped.toJson());
      await _writeFallbackList(_fbChatsKey, list);
      return;
    }

    await _db!.insert(
      'chat_messages',
      {
        'id': scoped.id,
        'user_id': scoped.userId ?? userId,
        'role': scoped.role.name,
        'text': scoped.text,
        'timestamp': scoped.timestamp.toIso8601String(),
        'source': scoped.source?.name,
        'attached_diagnosis_id': scoped.attachedDiagnosisId,
        'attached_diagnosis_label': scoped.attachedDiagnosisLabel,
        'image_path': scoped.imagePath,
        'is_error': scoped.isError ? 1 : 0,
        'sync_status': scoped.syncStatus,
        'synced_at': scoped.syncedAt?.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> saveAllChatMessages(
    List<ChatMessage> messages, {
    required String userId,
  }) async {
    await ensureInitialized();
    if (_useFallback) {
      final existing = await _readFallbackList(_fbChatsKey);
      existing.removeWhere((e) => e['user_id'] == userId);
      for (final msg in messages) {
        existing.add(msg.copyWith(userId: msg.userId ?? userId).toJson());
      }
      await _writeFallbackList(_fbChatsKey, existing);
      return;
    }

    final batch = _db!.batch();
    for (final msg in messages) {
      final scoped = msg.copyWith(userId: msg.userId ?? userId);
      batch.insert(
        'chat_messages',
        {
          'id': scoped.id,
          'user_id': scoped.userId ?? userId,
          'role': scoped.role.name,
          'text': scoped.text,
          'timestamp': scoped.timestamp.toIso8601String(),
          'source': scoped.source?.name,
          'attached_diagnosis_id': scoped.attachedDiagnosisId,
          'attached_diagnosis_label': scoped.attachedDiagnosisLabel,
          'image_path': scoped.imagePath,
          'is_error': scoped.isError ? 1 : 0,
          'sync_status': scoped.syncStatus,
          'synced_at': scoped.syncedAt?.toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> clearChatMessages({required String userId}) async {
    await ensureInitialized();
    if (_useFallback) {
      final list = await _readFallbackList(_fbChatsKey);
      list.removeWhere((e) => e['user_id'] == userId);
      await _writeFallbackList(_fbChatsKey, list);
      return;
    }

    await _db!.delete(
      'chat_messages',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  Future<List<ChatMessage>> getPendingChatMessages(String userId) async {
    await ensureInitialized();
    if (_useFallback) {
      final list = await _readFallbackList(_fbChatsKey);
      return list
          .where((e) => e['user_id'] == userId && e['sync_status'] != 'synced')
          .map(ChatMessage.fromJson)
          .toList()
        ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    }

    final rows = await _db!.query(
      'chat_messages',
      where: 'user_id = ? AND sync_status != ?',
      whereArgs: [userId, 'synced'],
      orderBy: 'timestamp ASC',
    );
    return rows.map(_chatFromRow).toList();
  }

  Future<void> markChatMessagesSynced(
    List<String> ids,
    DateTime syncedAt,
  ) async {
    if (ids.isEmpty) return;
    await ensureInitialized();
    final iso = syncedAt.toIso8601String();
    if (_useFallback) {
      final idSet = ids.toSet();
      final list = await _readFallbackList(_fbChatsKey);
      for (final item in list) {
        if (idSet.contains(item['id'])) {
          item['sync_status'] = 'synced';
          item['synced_at'] = iso;
        }
      }
      await _writeFallbackList(_fbChatsKey, list);
      return;
    }

    final batch = _db!.batch();
    for (final id in ids) {
      batch.update(
        'chat_messages',
        {'sync_status': 'synced', 'synced_at': iso},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
    await batch.commit(noResult: true);
  }

  Future<PendingSyncCounts> countPendingSync(String userId) async {
    final users = await getPendingUsers(userId);
    final reports = await getPendingReports(userId);
    final chats = await getPendingChatMessages(userId);
    return PendingSyncCounts(
      users: users.length,
      reports: reports.length,
      chats: chats.length,
    );
  }

  // ---------------------------------------------------------------------------
  // Row / Fallback Helpers
  // ---------------------------------------------------------------------------

  DiagnosisResult _reportFromRow(Map<String, Object?> row) {
    final rawProbs =
        jsonDecode(row['probabilities_json'] as String? ?? '{}')
            as Map<String, dynamic>;
    final rawHeatmap = row['occlusion_heatmap_json'] as String?;

    return DiagnosisResult.fromJson({
      'id': row['id'],
      'user_id': row['user_id'],
      'image_path': row['image_path'],
      'predicted_class': row['predicted_class'],
      'confidence': row['confidence'],
      'status': row['status'],
      'probabilities': rawProbs,
      if (rawHeatmap != null && rawHeatmap.isNotEmpty)
        'occlusion_heatmap': jsonDecode(rawHeatmap),
      'timestamp': row['timestamp'],
      'sync_status': row['sync_status'],
      'synced_at': row['synced_at'],
    });
  }

  ChatMessage _chatFromRow(Map<String, Object?> row) {
    return ChatMessage.fromJson({
      'id': row['id'],
      'user_id': row['user_id'],
      'role': row['role'],
      'text': row['text'],
      'timestamp': row['timestamp'],
      'source': row['source'],
      'attached_diagnosis_id': row['attached_diagnosis_id'],
      'attached_diagnosis_label': row['attached_diagnosis_label'],
      'image_path': row['image_path'],
      'is_error': (row['is_error'] as int? ?? 0) == 1,
      'sync_status': row['sync_status'],
      'synced_at': row['synced_at'],
    });
  }

  Future<List<Map<String, dynamic>>> _readFallbackList(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeFallbackList(
    String key,
    List<Map<String, dynamic>> list,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(list));
  }
}
