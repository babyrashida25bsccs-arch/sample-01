import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/pet_report.dart';
import '../services/moderation_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';

class ReportDetailScreen extends StatefulWidget {
  const ReportDetailScreen({
    super.key,
    required this.report,
    this.isOwner = false,
  });

  final PetReport report;
  final bool isOwner;

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  final _moderationService = ModerationService();
  late ReportStatus _status = widget.report.status;
  late String _description = widget.report.description;
  late String _area = widget.report.area;

  Color get _statusColor {
    if (_status == ReportStatus.reunited) return AppColors.reunited;
    if (_status == ReportStatus.matched) return AppColors.secondary;
    return widget.report.type == ReportType.missing ? AppColors.missing : AppColors.found;
  }

  String get _statusLabel {
    if (_status == ReportStatus.reunited) return 'REUNITED';
    if (_status == ReportStatus.matched) return 'MATCHED';
    return widget.report.type == ReportType.missing ? 'MISSING' : 'FOUND';
  }

  Future<void> _shareReport() async {
    final r = widget.report;
    final text = 'LostPawFinder [$_statusLabel]: ${r.name} (${r.species} · ${r.breed}, ${r.color}) '
        'near $_area. $_description (Report ID: ${r.id})';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Report summary copied to clipboard for sharing.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showContactSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Contact Reporter', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              'To protect privacy, exact personal details are only shared when you submit a sighting or message.',
              style: Theme.of(ctx).textTheme.bodySmall?.copyWith(color: Theme.of(ctx).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Log a Sighting Tip',
              icon: Icons.visibility_outlined,
              onPressed: () {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sighting tip recorded for this report.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            SecondaryButton(
              label: 'Copy Report Reference ID',
              icon: Icons.copy_rounded,
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: widget.report.id));
                if (!ctx.mounted) return;
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Copied ID: ${widget.report.id}'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editReport() async {
    final areaCtrl = TextEditingController(text: _area);
    final descCtrl = TextEditingController(text: _description);
    var selectedStatus = _status;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 4, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Edit Report', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: ReportStatus.values.map((s) {
                  return ChoiceChip(
                    label: Text(s.name.toUpperCase()),
                    selected: selectedStatus == s,
                    onSelected: (_) => setModalState(() => selectedStatus = s),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: areaCtrl,
                decoration: const InputDecoration(labelText: 'Approximate Location'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Save Updates',
                icon: Icons.check_rounded,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
            ],
          ),
        ),
      ),
    );

    if (saved == true && mounted) {
      setState(() {
        _status = selectedStatus;
        if (areaCtrl.text.trim().isNotEmpty) _area = areaCtrl.text.trim();
        if (descCtrl.text.trim().isNotEmpty) _description = descCtrl.text.trim();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report updated.'), behavior: SnackBarBehavior.floating),
      );
    }

    areaCtrl.dispose();
    descCtrl.dispose();
  }

  Future<void> _flagReport() async {
    final reason = await showDialog<ModerationReason>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Report Inappropriate Content'),
        children: ModerationReason.values
            .map(
              (r) => SimpleDialogOption(
                onPressed: () => Navigator.of(ctx).pop(r),
                child: Text(r.label),
              ),
            )
            .toList(),
      ),
    );
    if (reason == null || !mounted) return;
    _moderationService.submitFlag(reportId: widget.report.id, reason: reason);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Report flagged for moderation review. Thank you.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.report;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(r.name),
        actions: [
          IconButton(
            onPressed: _shareReport,
            tooltip: 'Share report',
            icon: const Icon(Icons.share_outlined),
          ),
          if (widget.isOwner)
            IconButton(
              onPressed: _editReport,
              tooltip: 'Edit report',
              icon: const Icon(Icons.edit_outlined),
            ),
          IconButton(
            onPressed: _flagReport,
            tooltip: 'Report inappropriate content',
            icon: const Icon(Icons.flag_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: _statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(Icons.pets_rounded, size: 72, color: _statusColor.withValues(alpha: 0.85)),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: StatusBadge(label: _statusLabel, color: _statusColor),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('${r.name} · ${r.breed}', style: textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              '${r.species} · ${r.color} · ${r.timeAgo}',
              style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Approximate Location', style: textTheme.labelLarge),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, color: colors.primary, size: 20),
                      const SizedBox(width: 6),
                      Expanded(child: Text(_area, style: textTheme.bodyLarge)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text('Description & Characteristics', style: textTheme.labelLarge),
                  const SizedBox(height: 6),
                  Text(_description, style: textTheme.bodyMedium?.copyWith(height: 1.45)),
                  const SizedBox(height: 14),
                  Text(
                    'Report ID: ${r.id}',
                    style: textTheme.labelSmall?.copyWith(color: colors.outline),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: 'Contact / Log Sighting',
              icon: Icons.chat_bubble_outline_rounded,
              onPressed: _showContactSheet,
            ),
            const SizedBox(height: 10),
            SecondaryButton(
              label: 'Share Report',
              icon: Icons.share_outlined,
              onPressed: _shareReport,
            ),
          ],
        ),
      ),
    );
  }
}
