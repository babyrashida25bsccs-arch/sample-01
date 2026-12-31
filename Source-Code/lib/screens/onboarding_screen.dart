import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/app_buttons.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.icon,
    required this.accentIcon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final IconData accentIcon;
  final Color color;
  final String title;
  final String subtitle;
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  static const _slides = <_OnboardingSlide>[
    _OnboardingSlide(
      icon: Icons.pets_rounded,
      accentIcon: Icons.campaign_rounded,
      color: AppColors.primary,
      title: 'Report Missing Pets Fast',
      subtitle: 'Share key details, last-seen location, and markings in seconds so nearby neighbors can help.',
    ),
    _OnboardingSlide(
      icon: Icons.travel_explore_rounded,
      accentIcon: Icons.auto_awesome_rounded,
      color: AppColors.secondary,
      title: 'Smart Lost & Found Matching',
      subtitle: 'We automatically compare species, color, breed, size, and area to highlight likely matches.',
    ),
    _OnboardingSlide(
      icon: Icons.volunteer_activism_rounded,
      accentIcon: Icons.notifications_active_rounded,
      color: AppColors.reunited,
      title: 'Reunite Families Safely',
      subtitle: 'Log sighting tips, receive instant alerts, and celebrate every pet brought back home.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final isLast = _currentPage == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final illustrationSize = (constraints.maxWidth * 0.56).clamp(160.0, 240.0);

            return Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: TextButton(
                      onPressed: widget.onComplete,
                      child: const Text('Skip'),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _slides.length,
                    onPageChanged: (index) => setState(() => _currentPage = index),
                    itemBuilder: (context, index) {
                      final slide = _slides[index];
                      return SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: (constraints.maxHeight - 180).clamp(240.0, 640.0),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _PetIllustration(
                                size: illustrationSize,
                                icon: slide.icon,
                                accentIcon: slide.accentIcon,
                                color: slide.color,
                              ),
                              const SizedBox(height: 36),
                              Text(
                                slide.title,
                                textAlign: TextAlign.center,
                                style: textTheme.headlineSmall?.copyWith(color: colors.onSurface),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                slide.subtitle,
                                textAlign: TextAlign.center,
                                style: textTheme.bodyLarge?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_slides.length, (i) {
                          final active = i == _currentPage;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: active ? 26 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: active ? colors.primary : colors.outlineVariant,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        label: isLast ? 'Get Started' : 'Next',
                        icon: isLast ? Icons.arrow_forward_rounded : null,
                        onPressed: _next,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PetIllustration extends StatelessWidget {
  const _PetIllustration({
    required this.size,
    required this.icon,
    required this.accentIcon,
    required this.color,
  });

  final double size;
  final IconData icon;
  final IconData accentIcon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.12),
            ),
          ),
          Container(
            width: size * 0.72,
            height: size * 0.72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.18),
            ),
            child: Icon(icon, size: size * 0.36, color: color),
          ),
          Positioned(
            top: size * 0.08,
            right: size * 0.08,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(accentIcon, size: size * 0.13, color: color),
            ),
          ),
        ],
      ),
    );
  }
}
