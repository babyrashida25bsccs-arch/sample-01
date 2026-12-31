import 'package:material_ui/material_ui.dart';

import '../models/pet_report.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';
import 'app_card.dart';

class MapPreviewCard extends StatelessWidget {
  const MapPreviewCard({
    super.key,
    required this.reports,
    this.userLocation = const GeoPoint(latitude: 11.0168, longitude: 76.9558, label: 'Your Area'),
    this.onUseCurrentLocation,
  });

  final List<PetReport> reports;
  final GeoPoint userLocation;
  final VoidCallback? onUseCurrentLocation;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: colors.primaryContainer.withValues(alpha: 0.35),
            ),
            child: Stack(
              children: [
                Center(
                  child: Icon(Icons.map_outlined, size: 56, color: colors.primary.withValues(alpha: 0.45)),
                ),
                Positioned(
                  top: 10,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: colors.surface.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.my_location_rounded, size: 14, color: colors.primary),
                        const SizedBox(width: 4),
                        Text(userLocation.label, style: textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
                ...reports.take(4).toList().asMap().entries.map((entry) {
                  final i = entry.key;
                  final r = entry.value;
                  final isMissing = r.type == ReportType.missing;
                  final pinColor = isMissing ? AppColors.missing : AppColors.found;
                  return Positioned(
                    left: 36.0 + (i * 68.0),
                    top: 48.0 + ((i % 2) * 32.0),
                    child: Column(
                      children: [
                        Icon(Icons.location_on_rounded, color: pinColor, size: 28),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(r.name, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Approximate locations · ${reports.length} pins',
                  style: textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
                ),
                if (onUseCurrentLocation != null)
                  TextButton.icon(
                    onPressed: onUseCurrentLocation,
                    icon: const Icon(Icons.gps_fixed_rounded, size: 16),
                    label: const Text('Use GPS'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
