import 'package:material_ui/material_ui.dart';

import '../core/seed_data.dart';
import '../models/pet_report.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/app_text_field.dart';
import 'auth_screens.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.onNavigate,
    AuthService? authService,
    ProfileService? profileService,
  })  : _authService = authService,
        _profileService = profileService;

  final ValueChanged<int> onNavigate;
  final AuthService? _authService;
  final ProfileService? _profileService;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final AuthService _authService = widget._authService ?? BackendAuthService();
  late final ProfileService _profileService = widget._profileService ?? ProfileService();

  UserProfileData _profile = const UserProfileData(name: 'Community Member', email: '');
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final loaded = await _profileService.load();
      if (mounted) {
        setState(() {
          _profile = loaded;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveProfile(UserProfileData updated, {String? message}) async {
    setState(() => _profile = updated);
    await _profileService.save(updated);
    if (!mounted || message == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _editProfile() async {
    final nameCtrl = TextEditingController(text: _profile.name);
    final emailCtrl = TextEditingController(text: _profile.email);
    final phoneCtrl = TextEditingController(text: _profile.phone);
    final areaCtrl = TextEditingController(text: _profile.area);

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Edit Profile', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 14),
              AppTextField(label: 'Full Name', controller: nameCtrl, prefixIcon: Icons.person_outline_rounded),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Email Address',
                controller: emailCtrl,
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Phone (optional)',
                controller: phoneCtrl,
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              AppTextField(label: 'Neighborhood / Area', controller: areaCtrl, prefixIcon: Icons.location_on_outlined),
              const SizedBox(height: 18),
              PrimaryButton(
                label: 'Save Changes',
                icon: Icons.check_rounded,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
            ],
          ),
        ),
      ),
    );

    if (saved == true) {
      await _saveProfile(
        _profile.copyWith(
          name: nameCtrl.text.trim().isEmpty ? 'Community Member' : nameCtrl.text.trim(),
          email: emailCtrl.text.trim(),
          phone: phoneCtrl.text.trim(),
          area: areaCtrl.text.trim(),
        ),
        message: 'Profile updated.',
      );
    }

    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    areaCtrl.dispose();
  }

  Future<void> _updatePhoto() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Photo upload is ready to connect with image_picker / cloud storage.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _openLogin() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LoginScreen(authService: _authService)),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openRegister() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => RegisterScreen(authService: _authService)),
    );
    if (mounted) setState(() {});
  }

  Future<void> _logout() async {
    await _authService.signOut();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Signed out.'), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _confirmDeleteAccount() async {
    final confirmCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account Data?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('This removes your saved profile and settings from this device. Type DELETE to confirm.'),
            const SizedBox(height: 12),
            TextField(
              controller: confirmCtrl,
              decoration: const InputDecoration(hintText: 'Type DELETE'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.of(ctx).pop(confirmCtrl.text.trim().toUpperCase() == 'DELETE'),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    confirmCtrl.dispose();

    if (confirmed == true) {
      await _profileService.deleteProfile();
      await _authService.signOut();
      if (!mounted) return;
      setState(() => _profile = const UserProfileData(name: 'Community Member', email: ''));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Local profile data deleted.'), behavior: SnackBarBehavior.floating),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final user = _authService.currentUser;
    final missingReports = SeedData.reports.where((r) => r.type == ReportType.missing).take(2).toList();
    final foundReports = SeedData.reports.where((r) => r.type == ReportType.found).take(2).toList();

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        AppCard(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              GestureDetector(
                onTap: _updatePhoto,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: colors.primaryContainer,
                      child: Icon(Icons.person_rounded, size: 34, color: colors.primary),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.surface, width: 2),
                        ),
                        child: const Icon(Icons.camera_alt_rounded, size: 12, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? _profile.name,
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      (user?.email ?? _profile.email).isNotEmpty
                          ? (user?.email ?? _profile.email)
                          : 'No email added yet',
                      style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    if (_profile.area.isNotEmpty)
                      Text(
                        _profile.area,
                        style: textTheme.labelSmall?.copyWith(color: colors.outline),
                      ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit profile',
                onPressed: _editProfile,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (user == null)
          Row(
            children: [
              Expanded(
                child: PrimaryButton(label: 'Sign In', icon: Icons.login_rounded, onPressed: _openLogin),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SecondaryButton(label: 'Register', icon: Icons.person_add_outlined, onPressed: _openRegister),
              ),
            ],
          )
        else
          SecondaryButton(label: 'Log Out', icon: Icons.logout_rounded, onPressed: _logout),
        const SizedBox(height: 20),
        Text('Submitted Reports', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        ...missingReports.map(
          (r) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              onTap: () => widget.onNavigate(1),
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.campaign_outlined, color: AppColors.missing),
                  const SizedBox(width: 10),
                  Expanded(child: Text('${r.name} · ${r.area}', style: const TextStyle(fontWeight: FontWeight.w600))),
                  StatusBadge(label: r.statusLabel, color: r.status == ReportStatus.reunited ? AppColors.reunited : AppColors.missing),
                ],
              ),
            ),
          ),
        ),
        ...foundReports.map(
          (r) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              onTap: () => widget.onNavigate(1),
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.pets_outlined, color: AppColors.found),
                  const SizedBox(width: 10),
                  Expanded(child: Text('${r.name} · ${r.area}', style: const TextStyle(fontWeight: FontWeight.w600))),
                  StatusBadge(label: r.statusLabel, color: r.status == ReportStatus.matched ? AppColors.secondary : AppColors.found),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('App Settings', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Match Alerts'),
                subtitle: const Text('Notify when missing & found reports match'),
                value: _profile.matchAlerts,
                onChanged: (v) => _saveProfile(_profile.copyWith(matchAlerts: v)),
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Nearby Sighting Alerts'),
                subtitle: const Text('Updates when pets are spotted in your area'),
                value: _profile.sightingAlerts,
                onChanged: (v) => _saveProfile(_profile.copyWith(sightingAlerts: v)),
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Hide Exact Location'),
                subtitle: const Text('Show only neighborhood publicly'),
                value: _profile.hideExactLocation,
                onChanged: (v) => _saveProfile(_profile.copyWith(hideExactLocation: v)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: colors.error),
          onPressed: _confirmDeleteAccount,
          icon: const Icon(Icons.delete_outline_rounded),
          label: const Text('Delete Account Data'),
        ),
      ],
    );
  }
}
