import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/app_card.dart';

class _AlertItem {
  const _AlertItem({
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.icon,
    required this.color,
    this.isUnread = false,
  });

  final String title;
  final String body;
  final String timeAgo;
  final IconData icon;
  final Color color;
  final bool isUnread;
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.onReadAll});

  final VoidCallback? onReadAll;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _allRead = false;

  static const _items = <_AlertItem>[
    _AlertItem(
      title: 'Possible match for Max',
      body: 'A golden dog was reported found near City Park (82% match).',
      timeAgo: '15m ago',
      icon: Icons.auto_awesome_rounded,
      color: AppColors.secondary,
      isUnread: true,
    ),
    _AlertItem(
      title: 'New sighting reported',
      body: 'Someone spotted a tabby cat near Oak Street Market.',
      timeAgo: '1h ago',
      icon: Icons.location_on_rounded,
      color: AppColors.primary,
      isUnread: true,
    ),
    _AlertItem(
      title: 'Bella reunited!',
      body: 'The Beagle reported in Greenfield Colony is safely back home.',
      timeAgo: '1d ago',
      icon: Icons.check_circle_rounded,
      color: AppColors.reunited,
    ),
  ];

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
            Text('Alerts', style: textTheme.headlineSmall),
            TextButton(
              onPressed: _allRead
                  ? null
                  : () {
                      setState(() => _allRead = true);
                      widget.onReadAll?.call();
                    },
              child: const Text('Mark all read'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ..._items.map((item) {
          final unread = item.isUnread && !_allRead;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              color: unread ? colors.primaryContainer.withValues(alpha: 0.35) : null,
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: item.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(item.icon, color: item.color, size: 22),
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
                            if (unread)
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
                        Text(item.timeAgo, style: textTheme.labelSmall?.copyWith(color: colors.outline)),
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
