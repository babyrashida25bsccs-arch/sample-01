import 'package:material_ui/material_ui.dart';

import 'screens/onboarding_screen.dart';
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
        onSelected: (index) => setState(() => _selectedIndex = index),
      );
    }

    return MaterialApp(
      title: 'LostPawFinder',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: home,
    );
  }
}

class _MainShell extends StatelessWidget {
  const _MainShell({required this.selectedIndex, required this.onSelected});

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _titles = ['Home', 'Explore', 'Report', 'Alerts', 'Profile'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const BrandLockup(logoSize: 34),
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: _titles
            .map(
              (title) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    '$title screen coming next',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
            )
            .toList(),
      ),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: selectedIndex,
        onSelected: onSelected,
      ),
    );
  }
}
