import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/app_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onNavigate,
  });

  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(
          'Help bring pets home',
          style: textTheme.headlineSmall?.copyWith(color: colors.onSurface),
        ),
        const SizedBox(height: 4),
        Text(
          'Check nearby alerts or file a lost or found report in seconds.',
          style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _QuickActionCard(
                title: 'Report Missing',
                subtitle: 'Alert neighbors',
                icon: Icons.campaign_rounded,
                color: AppColors.missing,
                onTap: () => onNavigate(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickActionCard(
                title: 'Report Found',
                subtitle: 'Match an owner',
                icon: Icons.pets_rounded,
                color: AppColors.found,
                onTap: () => onNavigate(2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AppCard(
          color: colors.primaryContainer.withValues(alpha: 0.45),
          onTap: () => onNavigate(3),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('2 Possible Matches Found', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                      'Tap to review match suggestions in Alerts.',
                      style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Recent Reports', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            TextButton(
              onPressed: () => onNavigate(1),
              child: const Text('Explore all'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _SummaryReportTile(
          name: 'Max · Golden Retriever',
          area: 'Near City Park',
          timeAgo: '2h ago',
          statusLabel: 'MISSING',
          statusColor: AppColors.missing,
          onTap: () => onNavigate(1),
        ),
        const SizedBox(height: 10),
        _SummaryReportTile(
          name: 'Found Tabby Cat',
          area: 'Oak Street Market',
          timeAgo: '5h ago',
          statusLabel: 'FOUND',
          statusColor: AppColors.found,
          onTap: () => onNavigate(1),
        ),
        const SizedBox(height: 10),
        _SummaryReportTile(
          name: 'Bella · Beagle',
          area: 'Greenfield Colony',
          timeAgo: '1d ago',
          statusLabel: 'REUNITED',
          statusColor: AppColors.reunited,
          onTap: () => onNavigate(1),
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 12),
          Text(title, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _SummaryReportTile extends StatelessWidget {
  const _SummaryReportTile({
    required this.name,
    required this.area,
    required this.timeAgo,
    required this.statusLabel,
    required this.statusColor,
    required this.onTap,
  });

  final String name;
  final String area;
  final String timeAgo;
  final String statusLabel;
  final Color statusColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.pets_rounded, color: statusColor, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(
                  '$area · $timeAgo',
                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          StatusBadge(label: statusLabel, color: statusColor),
        ],
      ),
    );
  }
}
