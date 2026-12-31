import 'package:material_ui/material_ui.dart';

import '../core/seed_data.dart';
import '../models/notification_models.dart';
import '../models/pet_report.dart';

class StatusHistoryEntry {
  const StatusHistoryEntry({
    required this.reportId,
    required this.previousStatus,
    required this.newStatus,
    required this.changedBy,
    required this.changedAt,
  });

  final String reportId;
  final ReportStatus previousStatus;
  final ReportStatus newStatus;
  final String changedBy;
  final DateTime changedAt;
}

/// Shared application store holding submitted/seeded reports, status history, and status alerts.
class ReportStore extends ChangeNotifier {
  ReportStore._internal() : _reports = List<PetReport>.from(SeedData.reports);

  static final ReportStore instance = ReportStore._internal();

  final List<PetReport> _reports;
  final List<StatusHistoryEntry> _history = [];
  final List<AppNotification> _statusAlerts = [];

  List<PetReport> get reports => List.unmodifiable(_reports);
  List<StatusHistoryEntry> historyFor(String reportId) =>
      _history.where((h) => h.reportId == reportId).toList(growable: false);
  List<AppNotification> get statusAlerts => List.unmodifiable(_statusAlerts);

  String generateId() => 'rep-${DateTime.now().microsecondsSinceEpoch}';

  void addReport(PetReport report) {
    _reports.insert(0, report);
    notifyListeners();
  }

  /// Updates report status only if [actorId] matches [ownerId], recording history and notifying users.
  void updateReportStatus({
    required String reportId,
    required ReportStatus newStatus,
    required String actorId,
    required String ownerId,
  }) {
    if (actorId != ownerId) {
      throw StateError('Only the report owner is authorized to update this status.');
    }

    final index = _reports.indexWhere((r) => r.id == reportId);
    if (index == -1) return;

    final current = _reports[index];
    if (current.status == newStatus) return;

    _reports[index] = PetReport(
      id: current.id,
      type: current.type,
      status: newStatus,
      name: current.name,
      species: current.species,
      breed: current.breed,
      color: current.color,
      area: current.area,
      timeAgo: current.timeAgo,
      description: current.description,
      imageAsset: current.imageAsset,
      matchScore: current.matchScore,
    );

    _history.add(
      StatusHistoryEntry(
        reportId: reportId,
        previousStatus: current.status,
        newStatus: newStatus,
        changedBy: actorId,
        changedAt: DateTime.now(),
      ),
    );

    if (newStatus == ReportStatus.matched || newStatus == ReportStatus.reunited) {
      _statusAlerts.insert(
        0,
        AppNotification(
          id: 'status-${DateTime.now().microsecondsSinceEpoch}',
          userId: ownerId,
          type: NotificationType.statusChanged,
          title: '${current.name} marked ${newStatus.name.toUpperCase()}',
          body: 'Report ${current.id} (${current.area}) status updated to ${newStatus.name}.',
          relatedReportId: reportId,
          createdAt: DateTime.now(),
        ),
      );
    }

    notifyListeners();
  }
}
