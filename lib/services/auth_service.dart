import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import '../models/user_account.dart';
import 'remote_sync_service.dart';
import 'storage_service.dart';

/// Error codes returned by [AuthService] so UI can render localized messages.
enum AuthErrorCode {
  invalidName,
  invalidIdentifier,
  weakPassword,
  passwordMismatch,
  accountAlreadyExists,
  invalidCredentials,
}

class AuthResult {
  final UserAccount? user;
  final AuthErrorCode? error;

  const AuthResult.success(this.user) : error = null;
  const AuthResult.failure(this.error) : user = null;

  bool get isSuccess => user != null && error == null;
}

/// Manages local-first registration, login, session persistence, profile edits,
/// and automatic background sync to the remote database.
class AuthService extends ChangeNotifier {
  final StorageService _storageService;
  final RemoteSyncService _syncService;

  UserAccount? _currentUser;
  bool _initialized = false;

  AuthService({
    required StorageService storageService,
    required RemoteSyncService syncService,
  })  : _storageService = storageService,
        _syncService = syncService;

  UserAccount? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isInitialized => _initialized;

  Future<void> restoreSession() async {
    _currentUser = await _storageService.getActiveUser();
    _initialized = true;
    notifyListeners();
    if (_currentUser != null) {
      _syncService.syncPending(userId: _currentUser!.id);
    }
  }

  Future<AuthResult> register({
    required String fullName,
    required String identifier,
    required String password,
    required String confirmPassword,
    String village = '',
    double farmAreaAcres = 1.0,
    String soilType = '',
    String irrigationType = '',
    String caneVariety = 'Co 86032',
    String plantingType = '',
  }) async {
    final cleanName = fullName.trim();
    final cleanId = identifier.trim().toLowerCase();

    if (cleanName.length < 2) {
      return const AuthResult.failure(AuthErrorCode.invalidName);
    }
    if (cleanId.length < 5) {
      return const AuthResult.failure(AuthErrorCode.invalidIdentifier);
    }
    if (password.length < 6) {
      return const AuthResult.failure(AuthErrorCode.weakPassword);
    }
    if (password != confirmPassword) {
      return const AuthResult.failure(AuthErrorCode.passwordMismatch);
    }

    final existing = await _storageService.findUserByIdentifier(cleanId);
    if (existing != null) {
      return const AuthResult.failure(AuthErrorCode.accountAlreadyExists);
    }

    final salt = _generateSalt();
    final hash = _hashPassword(password, salt);
    final now = DateTime.now();

    final user = UserAccount(
      id: 'usr_${now.microsecondsSinceEpoch}',
      fullName: cleanName,
      identifier: cleanId,
      village: village.trim(),
      farmAreaAcres: farmAreaAcres <= 0 ? 1.0 : farmAreaAcres,
      soilType: soilType.trim(),
      irrigationType: irrigationType.trim(),
      caneVariety: caneVariety.trim().isEmpty ? 'Co 86032' : caneVariety.trim(),
      plantingType: plantingType.trim(),
      passwordHash: hash,
      salt: salt,
      createdAt: now,
      updatedAt: now,
      syncStatus: 'pending',
    );

    await _storageService.saveUser(user);
    await _storageService.setActiveUserId(user.id);
    _currentUser = user;
    notifyListeners();

    // Sync registration to remote DB if online.
    _syncService.syncPending(userId: user.id);

    return AuthResult.success(user);
  }

  Future<AuthResult> login({
    required String identifier,
    required String password,
  }) async {
    final cleanId = identifier.trim().toLowerCase();
    if (cleanId.isEmpty || password.isEmpty) {
      return const AuthResult.failure(AuthErrorCode.invalidCredentials);
    }

    final existing = await _storageService.findUserByIdentifier(cleanId);
    if (existing == null) {
      return const AuthResult.failure(AuthErrorCode.invalidCredentials);
    }

    final candidateHash = _hashPassword(password, existing.salt);
    if (candidateHash != existing.passwordHash) {
      return const AuthResult.failure(AuthErrorCode.invalidCredentials);
    }

    await _storageService.setActiveUserId(existing.id);
    _currentUser = existing;
    notifyListeners();

    _syncService.syncPending(userId: existing.id);
    return AuthResult.success(existing);
  }

  Future<void> updateProfile({
    required String fullName,
    required String village,
    required double farmAreaAcres,
    String? soilType,
    String? irrigationType,
    String? caneVariety,
    String? plantingType,
  }) async {
    final current = _currentUser;
    if (current == null) return;

    final updated = current.copyWith(
      fullName: fullName.trim().isEmpty ? current.fullName : fullName.trim(),
      village: village.trim(),
      farmAreaAcres: farmAreaAcres <= 0 ? current.farmAreaAcres : farmAreaAcres,
      soilType: soilType?.trim() ?? current.soilType,
      irrigationType: irrigationType?.trim() ?? current.irrigationType,
      caneVariety: caneVariety?.trim() ?? current.caneVariety,
      plantingType: plantingType?.trim() ?? current.plantingType,
      updatedAt: DateTime.now(),
      syncStatus: 'pending',
    );

    await _storageService.saveUser(updated);
    _currentUser = updated;
    notifyListeners();

    _syncService.syncPending(userId: updated.id);
  }

  Future<void> logout() async {
    await _storageService.setActiveUserId(null);
    _currentUser = null;
    notifyListeners();
  }

  String _generateSalt() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt:$password');
    return sha256.convert(bytes).toString();
  }
}
