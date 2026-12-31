import 'package:material_ui/material_ui.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const explore = '/explore';
  static const report = '/report';
  static const notifications = '/notifications';
  static const profile = '/profile';

  /// Safe fallback route generator to prevent broken routes.
  static Route<dynamic> onGenerateRoute(RouteSettings settings, Widget homeWidget) {
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (context, animation, secondaryAnimation) => homeWidget,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final fade = CurvedAnimation(parent: animation, curve: Curves.easeOut);
        return FadeTransition(opacity: fade, child: child);
      },
    );
  }
}
