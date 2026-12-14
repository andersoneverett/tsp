import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 64,
    this.strokeWidth = 6.5,
    this.color,
    this.label,
    this.semanticLabel,
  });

  final double progress;
  final double size;
  final double strokeWidth;
  final Color? color;
  final String? label;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeColor = color ?? theme.colorScheme.primary;
    final clamped = progress.clamp(0.0, 1.0);
    final pctText = label ?? '${(clamped * 100).round()}%';
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final effectiveSize = size * textScale.clamp(1.0, 1.35);

    return Semantics(
      label: semanticLabel ?? 'Progress',
      value: pctText,
      child: ExcludeSemantics(
        child: SizedBox(
          width: effectiveSize,
          height: effectiveSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(effectiveSize, effectiveSize),
                painter: _RingPainter(
                  progress: clamped,
                  strokeWidth: strokeWidth,
                  activeColor: activeColor,
                  trackColor: AppColors.lightText.withAlpha(55),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(strokeWidth + 4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    pctText,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontSize: size * 0.22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.activeColor,
    required this.trackColor,
  });

  final double progress;
  final double strokeWidth;
  final Color activeColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final activePaint = Paint()
      ..color = activeColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}
