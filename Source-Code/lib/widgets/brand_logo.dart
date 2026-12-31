import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Vector brand emblem combining a location pin and paw print.
class LostPawFinderLogo extends StatelessWidget {
  const LostPawFinderLogo({
    super.key,
    this.size = 72,
    this.backgroundColor,
    this.foregroundColor = Colors.white,
  });

  final double size;
  final Color? backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [bg, Color.lerp(bg, AppColors.secondary, 0.28)!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: bg.withValues(alpha: 0.28),
            blurRadius: size * 0.24,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: Center(
        child: CustomPaint(
          size: Size.square(size * 0.62),
          painter: _PawPinPainter(color: foregroundColor),
        ),
      ),
    );
  }
}

class _PawPinPainter extends CustomPainter {
  const _PawPinPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Main heart-shaped palm pad
    final padRect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.62),
      width: w * 0.48,
      height: h * 0.36,
    );
    canvas.drawOval(padRect, paint);

    // 4 toe pads
    final toes = <Offset>[
      Offset(w * 0.24, h * 0.37),
      Offset(w * 0.40, h * 0.23),
      Offset(w * 0.60, h * 0.23),
      Offset(w * 0.76, h * 0.37),
    ];
    for (final t in toes) {
      canvas.drawOval(
        Rect.fromCenter(center: t, width: w * 0.17, height: h * 0.22),
        paint,
      );
    }

    // Small coral-white location ring dot at bottom tip
    final accent = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.06;
    canvas.drawCircle(Offset(w * 0.5, h * 0.62), w * 0.42, accent);
  }

  @override
  bool shouldRepaint(covariant _PawPinPainter oldDelegate) => oldDelegate.color != color;
}

/// Logo paired with the LostPawFinder wordmark and optional tagline.
class BrandLockup extends StatelessWidget {
  const BrandLockup({
    super.key,
    this.logoSize = 48,
    this.showTagline = false,
    this.centered = false,
  });

  final double logoSize;
  final bool showTagline;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    final wordmark = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: textTheme.headlineSmall?.copyWith(color: colors.onSurface),
            children: [
              const TextSpan(text: 'Lost'),
              TextSpan(text: 'Paw', style: TextStyle(color: colors.primary)),
              const TextSpan(text: 'Finder'),
            ],
          ),
        ),
        if (showTagline) ...[
          const SizedBox(height: 4),
          Text(
            'Bringing missing pets back home',
            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ],
    );

    if (centered) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LostPawFinderLogo(size: logoSize),
          const SizedBox(height: 16),
          wordmark,
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LostPawFinderLogo(size: logoSize),
        const SizedBox(width: 12),
        wordmark,
      ],
    );
  }
}
