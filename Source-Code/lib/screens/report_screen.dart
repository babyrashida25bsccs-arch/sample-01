import 'package:material_ui/material_ui.dart';

import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/app_text_field.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key, this.onSubmitted});

  final VoidCallback? onSubmitted;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _petNameController = TextEditingController();
  final _breedController = TextEditingController();
  final _areaController = TextEditingController();
  final _detailsController = TextEditingController();
  String _reportType = 'Missing';
  String _species = 'Dog';

  @override
  void dispose() {
    _petNameController.dispose();
    _breedController.dispose();
    _areaController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$_reportType pet report submitted for ${_areaController.text.trim()}.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    _formKey.currentState?.reset();
    _petNameController.clear();
    _breedController.clear();
    _areaController.clear();
    _detailsController.clear();
    widget.onSubmitted?.call();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Create a Report', style: textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              'Provide clear details so LostPawFinder can match missing and found reports.',
              style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Missing', label: Text('Missing Pet'), icon: Icon(Icons.campaign_outlined)),
                ButtonSegment(value: 'Found', label: Text('Found Pet'), icon: Icon(Icons.pets_outlined)),
              ],
              selected: {_reportType},
              onSelectionChanged: (values) => setState(() => _reportType = values.first),
            ),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Species', style: textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['Dog', 'Cat', 'Bird', 'Other'].map((s) {
                      return ChoiceChip(
                        label: Text(s),
                        selected: _species == s,
                        onSelected: (_) => setState(() => _species = s),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: _reportType == 'Missing' ? 'Pet Name' : 'Pet Name (optional)',
                    hint: 'e.g., Max',
                    controller: _petNameController,
                    prefixIcon: Icons.badge_outlined,
                    validator: _reportType == 'Missing'
                        ? (v) => (v == null || v.trim().isEmpty) ? 'Please enter the pet name' : null
                        : null,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: 'Breed & Color',
                    hint: 'e.g., Golden Retriever, golden coat',
                    controller: _breedController,
                    prefixIcon: Icons.color_lens_outlined,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter breed or color' : null,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: _reportType == 'Missing' ? 'Last Seen Area' : 'Found Location',
                    hint: 'e.g., City Park entrance',
                    controller: _areaController,
                    prefixIcon: Icons.location_on_outlined,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a location' : null,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: 'Distinguishing Marks & Notes',
                    hint: 'Collar color, tag, temperament, or other helpful details',
                    controller: _detailsController,
                    maxLines: 3,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Submit $_reportType Report',
              icon: Icons.send_rounded,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
