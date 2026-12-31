import 'package:material_ui/material_ui.dart';

import '../models/pet_report.dart';
import '../services/database_repository.dart';
import '../services/report_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/app_text_field.dart';
import 'report_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, DatabaseRepository? repository}) : _repository = repository;

  final DatabaseRepository? _repository;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();
  late final DatabaseRepository _repository = widget._repository ?? BackendDatabaseRepository();

  String _selectedFilter = 'All';
  bool _isLoading = false;
  String? _dbError;
  List<PetReport>? _remoteReports;

  static const _filters = ['All', 'Missing', 'Found', 'Matched', 'Reunited', 'Dog', 'Cat'];

  @override
  void initState() {
    super.initState();
    if (_repository.isConfigured) {
      _refresh();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (!_repository.isConfigured) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (mounted) setState(() => _dbError = null);
      return;
    }

    setState(() {
      _isLoading = true;
      _dbError = null;
    });
    try {
      final results = await Future.wait([
        _repository.getMissingReports(),
        _repository.getFoundReports(),
      ]);
      if (!mounted) return;
      setState(() {
        _remoteReports = [...results[0], ...results[1]];
      });
    } on DatabaseException catch (e) {
      if (mounted) setState(() => _dbError = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
        final source = _remoteReports ?? ReportStore.instance.reports;
        final items = _filterReports(source);

        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppSearchField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      onClear: () => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    onPressed: _isLoading ? null : _refresh,
                    tooltip: 'Refresh reports',
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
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
              if (_dbError != null) ...[
                const SizedBox(height: 10),
                AppCard(
                  color: colors.errorContainer.withValues(alpha: 0.6),
                  padding: const EdgeInsets.all(12),
                  child: Text(_dbError!, style: TextStyle(color: colors.onErrorContainer, fontSize: 12.5)),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${items.length} report${items.length == 1 ? '' : 's'}',
                    style: textTheme.labelLarge?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  if (_isLoading)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (_isLoading && items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (items.isEmpty)
                AppCard(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      Icon(Icons.pets_outlined, size: 42, color: colors.outline),
                      const SizedBox(height: 10),
                      Text('No reports available', style: textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Try clearing your search, switching filters, or pull down to refresh.',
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
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      padding: EdgeInsets.zero,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ReportDetailScreen(report: r, isOwner: true),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 112,
                            width: double.infinity,
                            color: badgeColor.withValues(alpha: 0.10),
                            child: Stack(
                              children: [
                                Center(
                                  child: Icon(Icons.pets_rounded, size: 48, color: badgeColor.withValues(alpha: 0.85)),
                                ),
                                Positioned(
                                  top: 10,
                                  left: 10,
                                  child: StatusBadge(label: r.statusLabel, color: badgeColor),
                                ),
                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: colors.surface.withValues(alpha: 0.9),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      r.species,
                                      style: textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${r.name} · ${r.breed}', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Text(
                                  r.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.location_on_outlined, size: 15, color: colors.outline),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        '${r.area} · ${r.color}',
                                        style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                                      ),
                                    ),
                                    Text(
                                      r.timeAgo,
                                      style: textTheme.labelSmall?.copyWith(color: colors.outline),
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
                }),
            ],
          ),
        );
      },
    );
  }
}
