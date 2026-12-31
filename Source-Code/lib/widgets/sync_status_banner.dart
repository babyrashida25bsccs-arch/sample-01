import 'package:material_ui/material_ui.dart';

import '../services/offline_sync_service.dart';
import 'app_card.dart';

class SyncStatusBanner extends StatelessWidget {
  const SyncStatusBanner({
    super.key,
    required this.status,
    this.errorMessage,
    this.onRetry,
  });

  final SyncStatus status;
  final String? errorMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (status == SyncStatus.synced) return const SizedBox.shrink();

    final colors = Theme.of(context).colorScheme;
    final isError = status == SyncStatus.error;
    final isSyncing = status == SyncStatus.syncing;

    final icon = isSyncing
        ? Icons.sync_rounded
        : (isError ? Icons.cloud_off_rounded : Icons.wifi_off_rounded);
    final label = isSyncing
        ? 'Syncing latest reports...'
        : (errorMessage ?? 'Offline mode · Showing cached reports');

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        color: isError
            ? colors.errorContainer.withValues(alpha: 0.65)
            : colors.surfaceContainerHighest,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 18, color: isError ? colors.error : colors.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  color: isError ? colors.onErrorContainer : colors.onSurfaceVariant,
                ),
              ),
            ),
            if (!isSyncing && onRetry != null)
              TextButton(
                onPressed: onRetry,
                child: const Text('Retry'),
              ),
          ],
        ),
      ),
    );
  }
}
