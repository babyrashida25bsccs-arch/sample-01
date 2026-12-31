import 'package:material_ui/material_ui.dart';

import '../core/seed_data.dart';
import '../models/pet_report.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/app_text_field.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onNavigate,
  });

  final ValueChanged<int> onNavigate;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    final allReports = SeedData.reports;
    final query = _searchController.text.trim().toLowerCase();
    final filtered = query.isEmpty
        ? allReports
        : allReports
            .where((r) =>
                r.name.toLowerCase().contains(query) ||
                r.breed.toLowerCase().contains(query) ||
                r.area.toLowerCase().contains(query) ||
                r.species.toLowerCase().contains(query))
            .toList();

    final missingPets = filtered.where((r) => r.type == ReportType.missing && r.status != ReportStatus.reunited).toList();
    final foundPets = filtered.where((r) => r.type == ReportType.found).toList();
    final missingCount = allReports.where((r) => r.type == ReportType.missing && r.status != ReportStatus.reunited).length;
    final foundCount = allReports.where((r) => r.type == ReportType.found).length;
    final reunitedCount = allReports.where((r) => r.status == ReportStatus.reunited).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Text(
          'Help bring pets home',
          style: textTheme.headlineSmall?.copyWith(color: colors.onSurface),
        ),
        const SizedBox(height: 4),
        Text(
          'Community dashboard for missing & found pets near you.',
          style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 14),
        AppSearchField(
          hint: 'Search pet name, breed, or area...',
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          onClear: () => setState(() {}),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: _StatChip(label: 'Missing', value: '$missingCount', color: AppColors.missing)),
            const SizedBox(width: 10),
            Expanded(child: _StatChip(label: 'Found', value: '$foundCount', color: AppColors.found)),
            const SizedBox(width: 10),
            Expanded(child: _StatChip(label: 'Reunited', value: '$reunitedCount', color: AppColors.reunited)),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _QuickActionCard(
                title: 'Report Missing',
                subtitle: 'Alert neighbors',
                icon: Icons.campaign_rounded,
                color: AppColors.missing,
                onTap: () => widget.onNavigate(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickActionCard(
                title: 'Report Found',
                subtitle: 'Match an owner',
                icon: Icons.pets_rounded,
                color: AppColors.found,
                onTap: () => widget.onNavigate(2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AppCard(
          color: colors.primaryContainer.withValues(alpha: 0.45),
          onTap: () => widget.onNavigate(3),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Community Alert · 82% Match', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                      'Max (City Park) closely matches a found golden dog on Park Avenue.',
                      style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
        if (missingPets.isNotEmpty) ...[
          const SizedBox(height: 20),
          _SectionRow(title: 'Missing Pets', onSeeAll: () => widget.onNavigate(1)),
          const SizedBox(height: 10),
          SizedBox(
            height: 204,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: missingPets.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) => _PetShowcaseCard(
                report: missingPets[index],
                onTap: () => widget.onNavigate(1),
              ),
            ),
          ),
        ],
        if (foundPets.isNotEmpty) ...[
          const SizedBox(height: 20),
          _SectionRow(title: 'Found Pets', onSeeAll: () => widget.onNavigate(1)),
          const SizedBox(height: 10),
          SizedBox(
            height: 204,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: foundPets.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) => _PetShowcaseCard(
                report: foundPets[index],
                onTap: () => widget.onNavigate(1),
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        _SectionRow(title: 'Recently Submitted', onSeeAll: () => widget.onNavigate(1)),
        const SizedBox(height: 10),
        ...filtered.take(4).map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _RecentReportTile(report: r, onTap: () => widget.onNavigate(1)),
              ),
            ),
        const SizedBox(height: 14),
        Text('Helpful Tips', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        ...SeedData.safetyTips.map(
          (tip) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb_outline_rounded, color: colors.secondary, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tip['title']!, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(tip['body']!, style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

Color _colorForReport(PetReport report) {
  if (report.status == ReportStatus.reunited) return AppColors.reunited;
  if (report.status == ReportStatus.matched) return AppColors.secondary;
  return report.type == ReportType.missing ? AppColors.missing : AppColors.found;
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        children: [
          Text(value, style: textTheme.titleLarge?.copyWith(color: color, fontWeight: FontWeight.w800)),
          Text(label, style: textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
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
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                Text(subtitle, style: textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionRow extends StatelessWidget {
  const _SectionRow({required this.title, required this.onSeeAll});

  final String title;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        TextButton(onPressed: onSeeAll, child: const Text('See all')),
      ],
    );
  }
}

class _PetShowcaseCard extends StatelessWidget {
  const _PetShowcaseCard({required this.report, required this.onTap});

  final PetReport report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = _colorForReport(report);
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return SizedBox(
      width: 168,
      child: AppCard(
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 104,
              width: double.infinity,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(Icons.pets_rounded, size: 46, color: color.withValues(alpha: 0.85)),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: StatusBadge(label: report.statusLabel, color: color),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    report.breed,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 13, color: colors.outline),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          report.area,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(color: colors.outline),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentReportTile extends StatelessWidget {
  const _RecentReportTile({required this.report, required this.onTap});

  final PetReport report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = _colorForReport(report);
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
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.pets_rounded, color: color, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${report.name} · ${report.breed}', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(
                  '${report.area} · ${report.timeAgo}',
                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          StatusBadge(label: report.statusLabel, color: color),
        ],
      ),
    );
  }
}
