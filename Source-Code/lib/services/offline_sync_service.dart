import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/pet_report.dart';

enum SyncStatus { synced, offline, syncing, error }

class OfflineSyncService {
  static const _cacheKey = 'lost_paw_finder_reports_cache_v1';
  static const _lastSyncKey = 'lost_paw_finder_last_sync_v1';

  final Set<String> _inFlightKeys = <String>{};

  /// Caches loaded pet reports locally for offline viewing.
  Future<void> cacheReports(List<PetReport> reports) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = reports
        .map((r) => {
              'id': r.id,
              'type': r.type.name,
              'status': r.status.name,
              'name': r.name,
              'species': r.species,
              'breed': r.breed,
              'color': r.color,
              'area': r.area,
              'timeAgo': r.timeAgo,
              'description': r.description,
            })
        .toList();
    await prefs.setString(_cacheKey, jsonEncode(encoded));
    await prefs.setString(_lastSyncKey, DateTime.now().toIso8601String());
  }

  /// Loads previously cached reports when offline or before network sync completes.
  Future<List<PetReport>> loadCachedReports() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw == null || raw.isEmpty) return const [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((item) {
        final m = item as Map<String, dynamic>;
        return PetReport(
          id: m['id'] as String,
          type: ReportType.values.firstWhere((t) => t.name == m['type'], orElse: () => ReportType.missing),
          status: ReportStatus.values.firstWhere((s) => s.name == m['status'], orElse: () => ReportStatus.active),
          name: m['name'] as String,
          species: m['species'] as String,
          breed: m['breed'] as String,
          color: m['color'] as String,
          area: m['area'] as String,
          timeAgo: m['timeAgo'] as String,
          description: m['description'] as String,
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  /// Prevents duplicate report submissions while a request is in flight.
  Future<T?> submitWithDeduplication<T>({
    required String idempotencyKey,
    required Future<T> Function() action,
  }) async {
    if (_inFlightKeys.contains(idempotencyKey)) {
      return null;
    }
    _inFlightKeys.add(idempotencyKey);
    try {
      return await action();
    } finally {
      _inFlightKeys.remove(idempotencyKey);
    }
  }
}
