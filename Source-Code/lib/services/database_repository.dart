import '../models/notification_models.dart';
import '../models/pet_report.dart';

abstract final class DbCollections {
  static const users = 'users';
  static const missingPets = 'missing_pets';
  static const foundPets = 'found_pets';
  static const notifications = 'notifications';
  static const messages = 'messages';
}

class DatabaseException implements Exception {
  const DatabaseException(this.message, {this.code});
  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Secure CRUD contract for the configured backend database (Firestore, Supabase, or REST API).
abstract class DatabaseRepository {
  bool get isConfigured;

  Future<List<PetReport>> getMissingReports();
  Future<List<PetReport>> getFoundReports();
  Future<void> createReport(PetReport report);
  Future<void> updateReport(PetReport report);
  Future<void> deleteReport({required String reportId, required ReportType type});

  Future<List<AppNotification>> getNotifications(String userId);
  Future<void> markNotificationRead(String notificationId);

  Future<List<ChatMessage>> getMessages(String threadId);
  Future<void> sendMessage(ChatMessage message);
}

/// Default backend adapter that fails safely until real database credentials are configured.
class BackendDatabaseRepository implements DatabaseRepository {
  @override
  bool get isConfigured => false;

  Never _unconfigured() {
    throw const DatabaseException(
      'Database backend is not configured yet. Connect Firebase Firestore, Supabase, or your REST API.',
      code: 'database-not-configured',
    );
  }

  @override
  Future<List<PetReport>> getMissingReports() async => _unconfigured();

  @override
  Future<List<PetReport>> getFoundReports() async => _unconfigured();

  @override
  Future<void> createReport(PetReport report) async => _unconfigured();

  @override
  Future<void> updateReport(PetReport report) async => _unconfigured();

  @override
  Future<void> deleteReport({required String reportId, required ReportType type}) async => _unconfigured();

  @override
  Future<List<AppNotification>> getNotifications(String userId) async => _unconfigured();

  @override
  Future<void> markNotificationRead(String notificationId) async => _unconfigured();

  @override
  Future<List<ChatMessage>> getMessages(String threadId) async => _unconfigured();

  @override
  Future<void> sendMessage(ChatMessage message) async => _unconfigured();
}
