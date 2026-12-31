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

  String _typeFilter = 'All'; // All, Missing, Found
  String _statusFilter = 'All'; // All, Active, Matched, Reunited
  String _areaFilter = 'All';
  String _sortBy = 'Newest'; // Newest, Name
  bool _isLoading = false;
  String? _dbError;
  List<PetReport>? _remoteReports;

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

  bool get _hasActiveFilters =>
      _searchController.text.trim().isNotEmpty ||
      _typeFilter != 'All' ||
      _statusFilter != 'All' ||
      _areaFilter != 'All' ||
      _sortBy != 'Newest';

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _typeFilter = 'All';
      _statusFilter = 'All';
      _areaFilter = 'All';
      _sortBy = 'Newest';
    });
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

  List<PetReport> _filterAndSort(List<PetReport> reports) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = reports.where((r) {
      final matchesType = _typeFilter == 'All' ||
          (_typeFilter == 'Missing' && r.type == ReportType.missing) ||
          (_typeFilter == 'Found' && r.type == ReportType.found);
      final matchesStatus = _statusFilter == 'All' ||
          (_statusFilter == 'Active' && r.status == ReportStatus.active) ||
          (_statusFilter == 'Matched' && r.status == ReportStatus.matched) ||
          (_statusFilter == 'Reunited' && r.status == ReportStatus.reunited);
      final matchesArea = _areaFilter == 'All' || r.area == _areaFilter;
      final matchesQuery = query.isEmpty ||
          r.name.toLowerCase().contains(query) ||
          r.species.toLowerCase().contains(query) ||
          r.breed.toLowerCase().contains(query) ||
          r.color.toLowerCase().contains(query) ||
          r.area.toLowerCase().contains(query) ||
          r.description.toLowerCase().contains(query);
      return matchesType && matchesStatus && matchesArea && matchesQuery;
    }).toList();

    if (_sortBy == 'Name') {
      filtered.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }
    return filtered;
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
        final areas = ['All', ...{for (final r in source) r.area}];
        final items = _filterAndSort(source);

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
                      hint: 'Search name, species, breed, colour...',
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
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ...['All', 'Missing', 'Found'].map((t) => Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: FilterChip(
                            label: Text(t),
                            selected: _typeFilter == t,
                            onSelected: (_) => setState(() => _typeFilter = t),
                          ),
                        )),
                    ...['Active', 'Matched', 'Reunited'].map((s) => Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: FilterChip(
                            label: Text(s),
                            selected: _statusFilter == s,
                            onSelected: (_) => setState(() => _statusFilter = _statusFilter == s ? 'All' : s),
                          ),
                        )),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  DropdownButton<String>(
                    value: areas.contains(_areaFilter) ? _areaFilter : 'All',
                    underline: const SizedBox.shrink(),
                    items: areas.map((a) => DropdownMenuItem(value: a, child: Text('Area: $a'))).toList(),
                    onChanged: (v) => setState(() => _areaFilter = v ?? 'All'),
                  ),
                  DropdownButton<String>(
                    value: _sortBy,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 'Newest', child: Text('Sort: Newest')),
                      DropdownMenuItem(value: 'Name', child: Text('Sort: Name (A–Z)')),
                    ],
                    onChanged: (v) => setState(() => _sortBy = v ?? 'Newest'),
                  ),
                  if (_hasActiveFilters)
                    TextButton.icon(
                      onPressed: _clearFilters,
                      icon: const Icon(Icons.clear_all_rounded, size: 18),
                      label: const Text('Clear'),
                    ),
                ],
              ),
              if (_dbError != null) ...[
                const SizedBox(height: 10),
                AppCard(
                  color: colors.errorContainer.withValues(alpha: 0.6),
                  padding: const EdgeInsets.all(12),
                  child: Text(_dbError!, style: TextStyle(color: colors.onErrorContainer, fontSize: 12.5)),
                ),
              ],
              const SizedBox(height: 10),
              Text(
                '${items.length} report${items.length == 1 ? '' : 's'}',
                style: textTheme.labelLarge?.copyWith(color: colors.onSurfaceVariant),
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
                      Icon(Icons.search_off_rounded, size: 42, color: colors.outline),
                      const SizedBox(height: 10),
                      Text('No matching reports', style: textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Try adjusting your search or clearing active filters.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                      if (_hasActiveFilters) ...[
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: _clearFilters,
                          child: const Text('Clear all filters'),
                        ),
                      ],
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
