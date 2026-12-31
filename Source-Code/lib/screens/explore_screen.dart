import 'package:material_ui/material_ui.dart';

import '../models/pet_report.dart';
import '../services/report_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/app_text_field.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'All';

  static const _filters = ['All', 'Missing', 'Found', 'Matched', 'Reunited', 'Dog', 'Cat'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PetReport> _filterReports(List<PetReport> reports) {
    final query = _searchController.text.trim().toLowerCase();
    return reports.where((r) {
      final matchesFilter = _selectedFilter == 'All' ||
          (_selectedFilter == 'Missing' && r.type == ReportType.missing && r.status != ReportStatus.reunited) ||
          (_selectedFilter == 'Found' && r.type == ReportType.found) ||
          (_selectedFilter == 'Matched' && r.status == ReportStatus.matched) ||
          (_selectedFilter == 'Reunited' && r.status == ReportStatus.reunited) ||
          r.species == _selectedFilter;
      final matchesQuery = query.isEmpty ||
          r.name.toLowerCase().contains(query) ||
          r.breed.toLowerCase().contains(query) ||
          r.area.toLowerCase().contains(query) ||
          r.color.toLowerCase().contains(query) ||
          r.description.toLowerCase().contains(query);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  Color _statusColor(PetReport r) {
    if (r.status == ReportStatus.reunited) return AppColors.reunited;
    if (r.status == ReportStatus.matched) return AppColors.secondary;
    return r.type == ReportType.missing ? AppColors.missing : AppColors.found;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: ReportStore.instance,
      builder: (context, _) {
        final items = _filterReports(ReportStore.instance.reports);

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            AppSearchField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              onClear: () => setState(() {}),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filters.map((filter) {
                  final selected = _selectedFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(filter),
                      selected: selected,
                      onSelected: (_) => setState(() => _selectedFilter = filter),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              '${items.length} report${items.length == 1 ? '' : 's'}',
              style: textTheme.labelLarge?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 10),
            if (items.isEmpty)
              AppCard(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    Icon(Icons.search_off_rounded, size: 42, color: colors.outline),
                    const SizedBox(height: 10),
                    Text('No matching reports', style: textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Try clearing your search or choosing another filter.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              )
            else
              ...items.map((r) {
                final badgeColor = _statusColor(r);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: badgeColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(Icons.pets_rounded, color: badgeColor, size: 28),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${r.name} · ${r.breed}', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 3),
                              Text(
                                '${r.species} · ${r.color} · ${r.area}',
                                style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                r.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${r.timeAgo} · ID: ${r.id}',
                                style: textTheme.labelSmall?.copyWith(color: colors.outline),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        StatusBadge(label: r.statusLabel, color: badgeColor),
                      ],
                    ),
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}
