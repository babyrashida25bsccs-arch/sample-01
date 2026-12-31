import '../models/pet_report.dart';

class PetMatchCandidate {
  const PetMatchCandidate({
    required this.missingReport,
    required this.foundReport,
    required this.confidenceScore,
    required this.matchedTraits,
  });

  final PetReport missingReport;
  final PetReport foundReport;
  final double confidenceScore;
  final List<String> matchedTraits;

  int get confidencePercent => (confidenceScore * 100).round();
}

class MatchingService {
  /// Compares missing and found reports by species, colour, breed, area, and visible characteristics.
  /// Never automatically confirms a reunion; returns suggestions for human verification.
  List<PetMatchCandidate> findMatches(List<PetReport> reports) {
    final missing = reports.where((r) => r.type == ReportType.missing && r.status != ReportStatus.reunited).toList();
    final found = reports.where((r) => r.type == ReportType.found && r.status != ReportStatus.reunited).toList();

    final candidates = <PetMatchCandidate>[];
    for (final m in missing) {
      for (final f in found) {
        if (m.species.toLowerCase() != f.species.toLowerCase()) continue;

        double score = 0.0;
        final traits = <String>['Same species (${m.species})'];

        if (_tokenOverlap(m.color, f.color)) {
          score += 0.30;
          traits.add('Matching colour (${f.color})');
        }
        if (_tokenOverlap(m.breed, f.breed)) {
          score += 0.25;
          traits.add('Similar breed');
        }
        if (_tokenOverlap(m.area, f.area)) {
          score += 0.25;
          traits.add('Nearby area');
        }
        if (_tokenOverlap(m.description, f.description)) {
          score += 0.20;
          traits.add('Shared characteristics');
        }

        if (score >= 0.45) {
          candidates.add(
            PetMatchCandidate(
              missingReport: m,
              foundReport: f,
              confidenceScore: score.clamp(0.0, 1.0),
              matchedTraits: traits,
            ),
          );
        }
      }
    }

    candidates.sort((a, b) => b.confidenceScore.compareTo(a.confidenceScore));
    return candidates;
  }

  bool _tokenOverlap(String a, String b) {
    final tokensA = a.toLowerCase().split(RegExp(r'[\s,·]+')).where((t) => t.length > 2).toSet();
    final tokensB = b.toLowerCase().split(RegExp(r'[\s,·]+')).where((t) => t.length > 2).toSet();
    return tokensA.intersection(tokensB).isNotEmpty;
  }
}
