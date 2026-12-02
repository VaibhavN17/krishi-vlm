import 'dart:convert';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import '../models/disease_advisory.dart';

/// Loads and caches trilingual sugarcane pathology advisories (`en`, `hi`, `mr`).
class AdvisoryService {
  final AssetBundle _assetBundle;
  final Map<String, Map<String, DiseaseAdvisory>> _cacheByLang = {};
  final Map<String, Future<void>> _inFlightLoads = {};

  AdvisoryService({AssetBundle? assetBundle})
      : _assetBundle = assetBundle ?? rootBundle;

  static String _assetPathFor(String languageCode) {
    switch (languageCode) {
      case 'hi':
        return 'assets/data/disease_advisory_hi.json';
      case 'mr':
        return 'assets/data/disease_advisory_mr.json';
      default:
        return 'assets/data/disease_advisory_en.json';
    }
  }

  bool isLoaded({String languageCode = 'en'}) =>
      _cacheByLang.containsKey(languageCode);

  /// Ensures advisories for [languageCode] are loaded into memory.
  Future<void> ensureLoaded({String languageCode = 'en'}) {
    final code = _normalizeLang(languageCode);
    if (_cacheByLang.containsKey(code)) {
      return Future.value();
    }
    return _inFlightLoads[code] ??= _loadFromAssets(code);
  }

  Future<void> _loadFromAssets(String languageCode) async {
    final primaryPath = _assetPathFor(languageCode);
    String jsonString;
    try {
      jsonString = await _assetBundle.loadString(primaryPath);
    } catch (_) {
      jsonString = await _assetBundle.loadString(
        'assets/data/disease_advisory.json',
      );
    }

    final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
    final parsed = <String, DiseaseAdvisory>{};

    for (final entry in decoded.entries) {
      final value = entry.value;
      if (value is Map<String, dynamic>) {
        parsed[entry.key] = DiseaseAdvisory.fromJson(entry.key, value);
      }
    }

    _cacheByLang[languageCode] = Map.unmodifiable(parsed);
  }

  /// Returns the advisory for [className] in [languageCode], or null if not yet loaded.
  DiseaseAdvisory? getAdvisory(
    String className, {
    String languageCode = 'en',
  }) {
    final code = _normalizeLang(languageCode);
    final map = _cacheByLang[code] ?? _cacheByLang['en'];
    if (map == null) return null;

    if (map.containsKey(className)) {
      return map[className];
    }

    final target = className.trim().toLowerCase();
    for (final entry in map.entries) {
      if (entry.key.toLowerCase() == target ||
          entry.value.displayName.toLowerCase() == target) {
        return entry.value;
      }
    }
    return null;
  }

  /// Loads advisories for [languageCode] if needed and returns the matching [DiseaseAdvisory].
  Future<DiseaseAdvisory?> loadAdvisory(
    String className, {
    String languageCode = 'en',
  }) async {
    final code = _normalizeLang(languageCode);
    await ensureLoaded(languageCode: code);
    return getAdvisory(className, languageCode: code);
  }

  Map<String, DiseaseAdvisory> allAdvisories({String languageCode = 'en'}) {
    final code = _normalizeLang(languageCode);
    return _cacheByLang[code] ?? _cacheByLang['en'] ?? const {};
  }

  List<DiseaseAdvisory> diseaseList({String languageCode = 'en'}) =>
      allAdvisories(languageCode: languageCode).values.toList();

  String _normalizeLang(String code) {
    if (code == 'hi' || code == 'mr') return code;
    return 'en';
  }
}
