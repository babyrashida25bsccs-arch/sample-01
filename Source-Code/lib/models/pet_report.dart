enum ReportType { missing, found }

enum ReportStatus { active, matched, reunited }

class PetReport {
  const PetReport({
    required this.id,
    required this.type,
    required this.status,
    required this.name,
    required this.species,
    required this.breed,
    required this.color,
    required this.area,
    required this.timeAgo,
    required this.description,
    this.imageAsset,
    this.matchScore,
  });

  final String id;
  final ReportType type;
  final ReportStatus status;
  final String name;
  final String species;
  final String breed;
  final String color;
  final String area;
  final String timeAgo;
  final String description;
  final String? imageAsset;
  final int? matchScore;

  String get statusLabel {
    if (status == ReportStatus.reunited) return 'REUNITED';
    if (status == ReportStatus.matched) return 'MATCHED';
    return type == ReportType.missing ? 'MISSING' : 'FOUND';
  }
}
