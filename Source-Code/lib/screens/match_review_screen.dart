import 'package:material_ui/material_ui.dart';

import '../services/matching_service.dart';
import '../services/report_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';

class MatchReviewScreen extends StatefulWidget {
  const MatchReviewScreen({super.key});

  @override
  State<MatchReviewScreen> createState() => _MatchReviewScreenState();
}

class _MatchReviewScreenState extends State<MatchReviewScreen> {
  final _matchingService = MatchingService();
  final Set<String> _dismissedKeys = <String>{};
  final Set<String> _verifiedKeys = <String>{};

  String _pairKey(PetMatchCandidate c) => '${c.missingReport.id}__${c.foundReport.id}';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    final matches = _matchingService
        .findMatches(ReportStore.instance.reports)
        .where((c) => !_dismissedKeys.contains(_pairKey(c)))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Review Suggested Matches')),
      body: SafeArea(
        child: matches.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'No pending match suggestions right now.',
                    style: textTheme.titleMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: matches.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final match = matches[index];
                  final key = _pairKey(match);
                  final isVerified = _verifiedKeys.contains(key);

                  return AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            StatusBadge(
                              label: '${match.confidencePercent}% MATCH',
                              color: AppColors.secondary,
                              icon: Icons.auto_awesome_rounded,
                            ),
                            if (isVerified)
                              const StatusBadge(
                                label: 'HUMAN VERIFIED',
                                color: AppColors.reunited,
                                icon: Icons.verified_rounded,
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _SideCard(
                                label: 'MISSING',
                                color: AppColors.missing,
                                title: match.missingReport.name,
                                subtitle: '${match.missingReport.breed}\n${match.missingReport.area}',
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Icon(Icons.compare_arrows_rounded),
                            ),
                            Expanded(
                              child: _SideCard(
                                label: 'FOUND',
                                color: AppColors.found,
                                title: match.foundReport.name,
                                subtitle: '${match.foundReport.breed}\n${match.foundReport.area}',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: match.matchedTraits
                              .map((t) => Chip(label: Text(t, style: const TextStyle(fontSize: 11.5))))
                              .toList(),
                        ),
                        const SizedBox(height: 12),
                        if (!isVerified)
                          Row(
                            children: [
                              Expanded(
                                child: PrimaryButton(
                                  label: 'Verify Match',
                                  icon: Icons.check_rounded,
                                  onPressed: () {
                                    setState(() => _verifiedKeys.add(key));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Match verified. Contact the reporter to confirm reunion.'),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: SecondaryButton(
                                  label: 'Dismiss',
                                  onPressed: () => setState(() => _dismissedKeys.add(key)),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _SideCard extends StatelessWidget {
  const _SideCard({
    required this.label,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final String label;
  final Color color;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: color, fontSize: 10.5, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(title, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(subtitle, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}
