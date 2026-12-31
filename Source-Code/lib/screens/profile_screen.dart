import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import 'auth_screens.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.onNavigate,
    AuthService? authService,
  }) : _authService = authService;

  final ValueChanged<int> onNavigate;
  final AuthService? _authService;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final AuthService _authService = widget._authService ?? BackendAuthService();

  Future<void> _openLogin() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(authService: _authService),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openRegister() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RegisterScreen(authService: _authService),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _logout() async {
    await _authService.signOut();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Signed out.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final user = _authService.currentUser;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        AppCard(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: colors.primaryContainer,
                child: Icon(Icons.person_rounded, size: 32, color: colors.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? 'Not signed in',
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user?.email ?? 'Sign in to sync your reports and alerts.',
                      style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (user == null)
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'Sign In',
                  icon: Icons.login_rounded,
                  onPressed: _openLogin,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SecondaryButton(
                  label: 'Register',
                  icon: Icons.person_add_outlined,
                  onPressed: _openRegister,
                ),
              ),
            ],
          )
        else
          SecondaryButton(
            label: 'Log Out',
            icon: Icons.logout_rounded,
            onPressed: _logout,
          ),
        const SizedBox(height: 16),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _ProfileTile(
                icon: Icons.assignment_outlined,
                title: 'My Reports',
                subtitle: 'Manage your missing & found listings',
                onTap: () => widget.onNavigate(1),
              ),
              const Divider(height: 1),
              _ProfileTile(
                icon: Icons.notifications_outlined,
                title: 'Alert Preferences',
                subtitle: 'Match & nearby sighting notifications',
                onTap: () => widget.onNavigate(3),
              ),
              const Divider(height: 1),
              _ProfileTile(
                icon: Icons.shield_outlined,
                title: 'Safety & Privacy',
                subtitle: 'Neighborhood-only public locations',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Exact contact details stay private until you choose to share.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
