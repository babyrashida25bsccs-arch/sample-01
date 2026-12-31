import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/app_text_field.dart';

class _DemoReport {
  const _DemoReport({
    required this.title,
    required this.species,
    required this.area,
    required this.color,
    required this.status,
    required this.timeAgo,
  });

  final String title;
  final String species;
  final String area;
  final String color;
  final String status; // Missing, Found, Reunited
  final String timeAgo;
}

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'All';

  static const _filters = ['All', 'Missing', 'Found', 'Reunited', 'Dog', 'Cat'];

  static const _reports = <_DemoReport>[
    _DemoReport(title: 'Max · Golden Retriever', species: 'Dog', area: 'City Park', color: 'Golden', status: 'Missing', timeAgo: '2h ago'),
    _DemoReport(title: 'Unknown Tabby Cat', species: 'Cat', area: 'Oak Street Market', color: 'Brown Tabby', status: 'Found', timeAgo: '5h ago'),
    _DemoReport(title: 'Rocky · Labrador', species: 'Dog', area: 'Central Bus Stand', color: 'Black', status: 'Missing', timeAgo: '8h ago'),
    _DemoReport(title: 'Bella · Beagle', species: 'Dog', area: 'Greenfield Colony', color: 'Tricolor', status: 'Reunited', timeAgo: '1d ago'),
    _DemoReport(title: 'Milo · Persian Cat', species: 'Cat', area: 'Lakeside Road', color: 'White', status: 'Missing', timeAgo: '1d ago'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_DemoReport> get _filtered {
    final query = _searchController.text.trim().toLowerCase();
    return _reports.where((r) {
      final matchesFilter = _selectedFilter == 'All' || r.status == _selectedFilter || r.species == _selectedFilter;
      final matchesQuery = query.isEmpty ||
          r.title.toLowerCase().contains(query) ||
          r.area.toLowerCase().contains(query) ||
          r.color.toLowerCase().contains(query);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Missing':
        return AppColors.missing;
      case 'Found':
        return AppColors.found;
      default:
        return AppColors.reunited;
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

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
            final badgeColor = _statusColor(r.status);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: const EdgeInsets.all(14),
                child: Row(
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
                          Text(r.title, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 3),
                          Text(
                            '${r.color} · ${r.area}',
                            style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            r.timeAgo,
                            style: textTheme.labelSmall?.copyWith(color: colors.outline),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(label: r.status.toUpperCase(), color: badgeColor),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
