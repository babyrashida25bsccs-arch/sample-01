import '../models/notification_models.dart';
import '../models/pet_report.dart';
import 'location_service.dart';

class NearbyAlertService {
  NearbyAlertService({this.radiusKm = 5.0});

  double radiusKm;
  bool alertsEnabled = true;
  final Set<String> _notifiedReportIds = <String>{};

  /// Returns newly discovered reports within [radiusKm] without repeating prior alerts.
  List<AppNotification> evaluateNearbyReports({
    required String userId,
    required GeoPoint userLocation,
    required List<({PetReport report, GeoPoint location})> candidates,
  }) {
    if (!alertsEnabled) return const [];

    final alerts = <AppNotification>[];
    for (final entry in candidates) {
      final report = entry.report;
      if (report.status == ReportStatus.reunited) continue;
      if (_notifiedReportIds.contains(report.id)) continue;

      final distanceKm = haversineDistanceKm(userLocation, entry.location);
      if (distanceKm <= radiusKm) {
        _notifiedReportIds.add(report.id);
        final kindLabel = report.type == ReportType.missing ? 'Missing' : 'Found';
        alerts.add(
          AppNotification(
            id: 'alert-${report.id}',
            userId: userId,
            type: NotificationType.sightingAdded,
            title: '$kindLabel ${report.species} near ${report.area}',
            body: '${report.name} (${report.breed}) reported within ${distanceKm.toStringAsFixed(1)} km.',
            relatedReportId: report.id,
            createdAt: DateTime.now(),
          ),
        );
      }
    }
    return alerts;
  }

  void clearHistory() => _notifiedReportIds.clear();
}
