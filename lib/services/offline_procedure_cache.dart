import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../data/medical_procedures_database.dart';
import '../models/procedure_step.dart';

/// Hive-backed cache for AI-resolved / backend-fetched procedures, plus a
/// pre-loaded set of fallback essential emergency procedures for
/// zero-connectivity use.
///
/// Boxes:
///  - `procedure_cache`: key = hash(query+language) -> serialized JSON string
///  - `fallback_procedures`: key = procedure id -> serialized JSON string
///    (pre-seeded from the static database on first run)
class OfflineProcedureCache {
  static const String cacheBoxName = 'procedure_cache';
  static const String fallbackBoxName = 'fallback_procedures';

  /// Simple LRU cap — oldest entries are evicted once this is exceeded.
  static const int maxCacheEntries = 200;

  late Box<String> _cacheBox;
  late Box<String> _fallbackBox;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _cacheBox = await Hive.openBox<String>(cacheBoxName);
    _fallbackBox = await Hive.openBox<String>(fallbackBoxName);
    await _seedFallbacksIfEmpty();
    _initialized = true;
  }

  Future<void> _seedFallbacksIfEmpty() async {
    if (_fallbackBox.isNotEmpty) return;
    // Pre-load every critical-severity procedure so it's always available
    // offline, even before the user has ever queried anything.
    for (final procedure in medicalProceduresDatabase) {
      if (procedure.severity == ProcedureSeverity.critical) {
        await _fallbackBox.put(procedure.id, jsonEncode(procedure.toJson()));
      }
    }
  }

  String _cacheKey(String query, String language) {
    final normalized = '${query.toLowerCase().trim()}::$language';
    return normalized.hashCode.toString();
  }

  Future<void> cacheProcedure(String query, String language, MedicalProcedure procedure) async {
    final key = _cacheKey(query, language);
    await _cacheBox.put(key, jsonEncode(procedure.toJson()));
    await _evictIfNeeded();
  }

  Future<MedicalProcedure?> getCachedProcedure(String query, String language) async {
    final key = _cacheKey(query, language);
    final raw = _cacheBox.get(key);
    if (raw == null) return null;
    // Touch the entry so it's treated as recently used (move to end).
    await _cacheBox.delete(key);
    await _cacheBox.put(key, raw);
    return MedicalProcedure.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  MedicalProcedure? getFallbackProcedure(String procedureId) {
    final raw = _fallbackBox.get(procedureId);
    if (raw != null) {
      return MedicalProcedure.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }
    // Last resort: pull directly from the bundled static database.
    return findProcedureById(procedureId);
  }

  Future<void> _evictIfNeeded() async {
    if (_cacheBox.length <= maxCacheEntries) return;
    final keysToEvict = _cacheBox.keys.take(_cacheBox.length - maxCacheEntries).toList();
    for (final key in keysToEvict) {
      await _cacheBox.delete(key);
    }
  }

  Future<void> clearCache() async {
    await _cacheBox.clear();
  }
}
