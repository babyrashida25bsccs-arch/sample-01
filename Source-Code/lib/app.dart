import 'package:material_ui/material_ui.dart';

import 'routes/app_routes.dart';
import 'screens/explore_screen.dart';
import 'screens/home_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/report_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/app_bottom_nav.dart';
import 'widgets/brand_logo.dart';

class LostPawFinderApp extends StatefulWidget {
  const LostPawFinderApp({super.key, this.skipSplash = false});

  final bool skipSplash;

  @override
  State<LostPawFinderApp> createState() => _LostPawFinderAppState();
}

class _LostPawFinderAppState extends State<LostPawFinderApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  late bool _showSplash = !widget.skipSplash;
  late bool _showOnboarding = !widget.skipSplash;
  int _selectedIndex = 0;
  int _unreadAlerts = 2;

  void _navigateTo(int index) {
    if (index < 0 || index > 4) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    Widget home;
    if (_showSplash) {
      home = SplashScreen(onFinished: () => setState(() => _showSplash = false));
    } else if (_showOnboarding) {
      home = OnboardingScreen(onComplete: () => setState(() => _showOnboarding = false));
    } else {
      home = _MainShell(
        selectedIndex: _selectedIndex,
        unreadAlerts: _unreadAlerts,
        onSelected: _navigateTo,
        onReadAllAlerts: () => setState(() => _unreadAlerts = 0),
      );
    }

    return MaterialApp(
      title: 'LostPawFinder',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      onGenerateRoute: (settings) => AppRoutes.onGenerateRoute(settings, home),
      home: home,
    );
  }
}

class _MainShell extends StatelessWidget {
  const _MainShell({
    required this.selectedIndex,
    required this.unreadAlerts,
    required this.onSelected,
    required this.onReadAllAlerts,
  });

  final int selectedIndex;
  final int unreadAlerts;
  final ValueChanged<int> onSelected;
  final VoidCallback onReadAllAlerts;

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      HomeScreen(onNavigate: onSelected),
      const ExploreScreen(),
      ReportScreen(onSubmitted: () => onSelected(1)),
      NotificationsScreen(onReadAll: onReadAllAlerts),
      ProfileScreen(onNavigate: onSelected),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const BrandLockup(logoSize: 34),
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: selectedIndex,
        unreadAlerts: unreadAlerts,
        onSelected: onSelected,
      ),
    );
  }
}
