import 'package:material_ui/material_ui.dart';

import '../core/seed_data.dart';
import '../models/pet_report.dart';

/// Shared application store holding submitted and seeded pet reports.
class ReportStore extends ChangeNotifier {
  ReportStore._internal() : _reports = List<PetReport>.from(SeedData.reports);

  static final ReportStore instance = ReportStore._internal();

  final List<PetReport> _reports;

  List<PetReport> get reports => List.unmodifiable(_reports);

  String generateId() => 'rep-${DateTime.now().microsecondsSinceEpoch}';

  void addReport(PetReport report) {
    _reports.insert(0, report);
    notifyListeners();
  }
}
