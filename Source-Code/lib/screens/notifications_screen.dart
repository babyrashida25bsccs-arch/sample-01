import 'package:material_ui/material_ui.dart';

import '../models/notification_models.dart';
import '../services/report_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import 'report_detail_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.onReadAll});

  final VoidCallback? onReadAll;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<AppNotification> _notifications = [
    AppNotification(
      id: 'notif-1',
      userId: 'current-user',
      type: NotificationType.matchFound,
      title: 'Possible match for Max (82%)',
      body: 'A golden dog was reported found near Park Avenue.',
      relatedReportId: 'rep-01',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
    ),
    AppNotification(
      id: 'notif-2',
      userId: 'current-user',
      type: NotificationType.sightingAdded,
      title: 'Nearby Found Cat · Oak Street Market',
      body: 'A brown tabby cat was reported within 1.4 km of your area.',
      relatedReportId: 'rep-02',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    AppNotification(
      id: 'notif-3',
      userId: 'current-user',
      type: NotificationType.statusChanged,
      title: 'Bella reunited!',
      body: 'The Beagle reported in Greenfield Colony is safely back home.',
      relatedReportId: 'rep-06',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  int get _unreadCount => _notifications.where((n) => !n.isRead).length;

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  IconData _iconFor(NotificationType type) {
    switch (type) {
      case NotificationType.matchFound:
        return Icons.auto_awesome_rounded;
      case NotificationType.sightingAdded:
        return Icons.location_on_rounded;
      case NotificationType.statusChanged:
        return Icons.check_circle_rounded;
      case NotificationType.messageReceived:
        return Icons.chat_bubble_rounded;
    }
  }

  Color _colorFor(NotificationType type) {
    switch (type) {
      case NotificationType.matchFound:
        return AppColors.secondary;
      case NotificationType.sightingAdded:
        return AppColors.primary;
      case NotificationType.statusChanged:
        return AppColors.reunited;
      case NotificationType.messageReceived:
        return AppColors.tertiary;
    }
  }

  void _markAllRead() {
    setState(() {
      for (var i = 0; i < _notifications.length; i++) {
        final n = _notifications[i];
        if (!n.isRead) {
          _notifications[i] = AppNotification(
            id: n.id,
            userId: n.userId,
            type: n.type,
            title: n.title,
            body: n.body,
            relatedReportId: n.relatedReportId,
            isRead: true,
            createdAt: n.createdAt,
          );
        }
      }
    });
    widget.onReadAll?.call();
  }

  void _openNotification(int index) {
    final n = _notifications[index];
    if (!n.isRead) {
      setState(() {
        _notifications[index] = AppNotification(
          id: n.id,
          userId: n.userId,
          type: n.type,
          title: n.title,
          body: n.body,
          relatedReportId: n.relatedReportId,
          isRead: true,
          createdAt: n.createdAt,
        );
      });
      if (_unreadCount == 0) {
        widget.onReadAll?.call();
      }
    }

    final reportId = n.relatedReportId;
    if (reportId == null) return;
    final matches = ReportStore.instance.reports.where((r) => r.id == reportId);
    if (matches.isEmpty) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReportDetailScreen(report: matches.first),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text('Alerts', style: textTheme.headlineSmall),
                if (_unreadCount > 0) ...[
                  const SizedBox(width: 8),
                  StatusBadge(label: '$_unreadCount NEW', color: colors.primary),
                ],
              ],
            ),
            TextButton(
              onPressed: _unreadCount == 0 ? null : _markAllRead,
              child: const Text('Mark all read'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...List.generate(_notifications.length, (index) {
          final item = _notifications[index];
          final color = _colorFor(item.type);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              onTap: () => _openNotification(index),
              color: !item.isRead ? colors.primaryContainer.withValues(alpha: 0.35) : null,
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(_iconFor(item.type), color: color, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(item.title, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                            ),
                            if (!item.isRead)
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(item.body, style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                        const SizedBox(height: 6),
                        Text(
                          _formatTime(item.createdAt),
                          style: textTheme.labelSmall?.copyWith(color: colors.outline),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
