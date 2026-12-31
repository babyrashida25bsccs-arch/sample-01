enum NotificationType { matchFound, sightingAdded, statusChanged, messageReceived }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.relatedReportId,
    this.isRead = false,
  });

  final String id;
  final String userId;
  final NotificationType type;
  final String title;
  final String body;
  final String? relatedReportId;
  final bool isRead;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'type': type.name,
        'title': title,
        'body': body,
        'relatedReportId': relatedReportId,
        'isRead': isRead,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'] as String,
        userId: json['userId'] as String,
        type: NotificationType.values.firstWhere(
          (t) => t.name == json['type'],
          orElse: () => NotificationType.statusChanged,
        ),
        title: json['title'] as String,
        body: json['body'] as String,
        relatedReportId: json['relatedReportId'] as String?,
        isRead: (json['isRead'] as bool?) ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.threadId,
    required this.senderId,
    required this.recipientId,
    required this.body,
    required this.sentAt,
    this.isRead = false,
  });

  final String id;
  final String threadId;
  final String senderId;
  final String recipientId;
  final String body;
  final DateTime sentAt;
  final bool isRead;

  Map<String, dynamic> toJson() => {
        'id': id,
        'threadId': threadId,
        'senderId': senderId,
        'recipientId': recipientId,
        'body': body,
        'sentAt': sentAt.toIso8601String(),
        'isRead': isRead,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] as String,
        threadId: json['threadId'] as String,
        senderId: json['senderId'] as String,
        recipientId: json['recipientId'] as String,
        body: json['body'] as String,
        sentAt: DateTime.parse(json['sentAt'] as String),
        isRead: (json['isRead'] as bool?) ?? false,
      );
}
