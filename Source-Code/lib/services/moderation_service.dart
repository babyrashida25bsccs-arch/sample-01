enum ModerationReason {
  spam('Spam or duplicate'),
  falseReport('False or misleading report'),
  inappropriateContent('Inappropriate photo or text'),
  harassment('Harassment or unsafe contact');

  const ModerationReason(this.label);
  final String label;
}

class ModerationFlag {
  const ModerationFlag({
    required this.id,
    required this.reportId,
    required this.reason,
    required this.createdAt,
  });

  final String id;
  final String reportId;
  final ModerationReason reason;
  final DateTime createdAt;
}

class ModerationService {
  final List<ModerationFlag> _flags = [];

  List<ModerationFlag> get flags => List.unmodifiable(_flags);

  void submitFlag({required String reportId, required ModerationReason reason}) {
    _flags.add(
      ModerationFlag(
        id: 'flag-${DateTime.now().microsecondsSinceEpoch}',
        reportId: reportId,
        reason: reason,
        createdAt: DateTime.now(),
      ),
    );
  }
}

abstract final class PrivacySanitizer {
  /// Masks email or phone numbers before any public preview.
  static String maskContact(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 'Hidden';
    if (trimmed.contains('@')) {
      final parts = trimmed.split('@');
      final name = parts.first;
      final prefix = name.length <= 2 ? name : name.substring(0, 2);
      return '$prefix***@${parts.last}';
    }
    if (trimmed.length >= 4) {
      return '****${trimmed.substring(trimmed.length - 4)}';
    }
    return '****';
  }
}
