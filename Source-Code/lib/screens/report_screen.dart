import 'package:material_ui/material_ui.dart';

import '../models/pet_report.dart';
import '../services/report_store.dart';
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
  final _colorController = TextEditingController();
  final _areaController = TextEditingController();
  final _detailsController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _ownerContactController = TextEditingController();

  ReportType _reportType = ReportType.missing;
  String _species = 'Dog';
  DateTime _lastSeenDate = DateTime.now();
  bool _photoSelected = false;

  @override
  void dispose() {
    _petNameController.dispose();
    _breedController.dispose();
    _colorController.dispose();
    _areaController.dispose();
    _detailsController.dispose();
    _ownerNameController.dispose();
    _ownerContactController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _lastSeenDate,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
    );
    if (picked != null && mounted) {
      setState(() => _lastSeenDate = picked);
    }
  }

  void _togglePhotoSlot() {
    setState(() => _photoSelected = !_photoSelected);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _photoSelected
              ? 'Photo placeholder attached (connect image_picker to pick from camera/gallery).'
              : 'Photo placeholder removed.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final store = ReportStore.instance;
    final id = store.generateId();
    final isMissing = _reportType == ReportType.missing;
    final petName = _petNameController.text.trim().isEmpty
        ? 'Unknown $_species'
        : _petNameController.text.trim();
    final dateLabel = '${_lastSeenDate.day}/${_lastSeenDate.month}/${_lastSeenDate.year}';

    final report = PetReport(
      id: id,
      type: _reportType,
      status: ReportStatus.active,
      name: petName,
      species: _species,
      breed: _breedController.text.trim(),
      color: _colorController.text.trim(),
      area: _areaController.text.trim(),
      timeAgo: 'Just now ($dateLabel)',
      description:
          '${_detailsController.text.trim()} · Owner: ${_ownerNameController.text.trim()} (${_ownerContactController.text.trim()})',
    );

    store.addReport(report);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${isMissing ? 'Missing' : 'Found'} report saved (ID: $id).'),
        behavior: SnackBarBehavior.floating,
      ),
    );

    _formKey.currentState?.reset();
    _petNameController.clear();
    _breedController.clear();
    _colorController.clear();
    _areaController.clear();
    _detailsController.clear();
    _ownerNameController.clear();
    _ownerContactController.clear();
    setState(() {
      _species = 'Dog';
      _lastSeenDate = DateTime.now();
      _photoSelected = false;
    });

    widget.onSubmitted?.call();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final isMissing = _reportType == ReportType.missing;
    final dateLabel = '${_lastSeenDate.day}/${_lastSeenDate.month}/${_lastSeenDate.year}';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Create a Report', style: textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              'Provide clear details so LostPawFinder can match missing and found reports.',
              style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            SegmentedButton<ReportType>(
              segments: const [
                ButtonSegment(
                  value: ReportType.missing,
                  label: Text('Missing Pet'),
                  icon: Icon(Icons.campaign_outlined),
                ),
                ButtonSegment(
                  value: ReportType.found,
                  label: Text('Found Pet'),
                  icon: Icon(Icons.pets_outlined),
                ),
              ],
              selected: {_reportType},
              onSelectionChanged: (values) => setState(() => _reportType = values.first),
            ),
            const SizedBox(height: 16),
            AppCard(
              onTap: _togglePhotoSlot,
              color: _photoSelected ? colors.primaryContainer.withValues(alpha: 0.45) : null,
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      _photoSelected ? Icons.check_circle_rounded : Icons.add_a_photo_outlined,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _photoSelected ? 'Pet Photo Attached' : 'Add Pet Photograph',
                          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          _photoSelected
                              ? 'Tap to remove placeholder photo'
                              : 'Tap to attach a clear photo of the pet',
                          style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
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
                    label: isMissing ? 'Pet Name *' : 'Pet Name (optional)',
                    hint: 'e.g., Max',
                    controller: _petNameController,
                    prefixIcon: Icons.badge_outlined,
                    validator: isMissing
                        ? (v) => (v == null || v.trim().isEmpty) ? 'Please enter the pet name' : null
                        : null,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: 'Breed *',
                    hint: 'e.g., Golden Retriever',
                    controller: _breedController,
                    prefixIcon: Icons.pets_outlined,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter the breed' : null,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: 'Colour *',
                    hint: 'e.g., Golden, Black & White',
                    controller: _colorController,
                    prefixIcon: Icons.color_lens_outlined,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter the colour' : null,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: isMissing ? 'Last-Seen Location *' : 'Found Location *',
                    hint: 'e.g., City Park entrance',
                    controller: _areaController,
                    prefixIcon: Icons.location_on_outlined,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a location' : null,
                  ),
                  const SizedBox(height: 14),
                  Text(isMissing ? 'Last-Seen Date *' : 'Found Date *', style: textTheme.labelLarge),
                  const SizedBox(height: 6),
                  OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: Text(dateLabel),
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: 'Description & Distinguishing Marks *',
                    hint: 'Collar color, tag, temperament, or other helpful details',
                    controller: _detailsController,
                    maxLines: 3,
                    validator: (v) => (v == null || v.trim().length < 6)
                        ? 'Please add a short description'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: 'Owner Name *',
                    hint: 'Your name',
                    controller: _ownerNameController,
                    prefixIcon: Icons.person_outline_rounded,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter owner name' : null,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: 'Owner Contact (Phone or Email) *',
                    hint: 'e.g., +91 98765 43210 or you@example.com',
                    controller: _ownerContactController,
                    prefixIcon: Icons.contact_phone_outlined,
                    validator: (v) => (v == null || v.trim().length < 5)
                        ? 'Please enter valid contact info'
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: isMissing ? 'Submit Missing Report' : 'Submit Found Report',
              icon: Icons.send_rounded,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
