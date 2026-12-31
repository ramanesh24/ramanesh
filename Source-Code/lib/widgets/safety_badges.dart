import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';

class PlaygroundLensLogo extends StatelessWidget {
  const PlaygroundLensLogo({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.safetyColors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [palette.heroMiddle, palette.heroEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: [
          BoxShadow(
            color: palette.heroShadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CustomPaint(painter: _LensShieldPainter()),
    );
  }
}

class _LensShieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final shieldPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.94)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.068
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final shield = Path()
      ..moveTo(w * 0.5, h * 0.17)
      ..lineTo(w * 0.77, h * 0.27)
      ..lineTo(w * 0.77, h * 0.5)
      ..quadraticBezierTo(w * 0.77, h * 0.73, w * 0.5, h * 0.84)
      ..quadraticBezierTo(w * 0.23, h * 0.73, w * 0.23, h * 0.5)
      ..lineTo(w * 0.23, h * 0.27)
      ..close();
    canvas.drawPath(shield, shieldPaint);

    final lensPaint = Paint()
      ..color = const Color(0xFFFDE68A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.068
      ..strokeCap = StrokeCap.round;

    final center = Offset(w * 0.47, h * 0.48);
    canvas.drawCircle(center, w * 0.125, lensPaint);
    canvas.drawLine(
      Offset(center.dx + w * 0.09, center.dy + h * 0.09),
      Offset(w * 0.63, h * 0.64),
      lensPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SeverityBadge extends StatelessWidget {
  const SeverityBadge({super.key, required this.severity, this.compact = false});

  final SafetySeverity severity;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.safetyColors;
    final (fg, bg, icon) = switch (severity) {
      SafetySeverity.critical => (
        palette.critical,
        palette.criticalContainer,
        Icons.error_rounded,
      ),
      SafetySeverity.high => (
        palette.high,
        palette.highContainer,
        Icons.warning_rounded,
      ),
      SafetySeverity.medium => (
        palette.medium,
        palette.mediumContainer,
        Icons.info_rounded,
      ),
      SafetySeverity.low => (
        palette.safe,
        palette.safeContainer,
        Icons.check_circle_outline_rounded,
      ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 13 : 14, color: fg),
          const SizedBox(width: 4),
          Text(
            severity.label,
            style: TextStyle(
              color: fg,
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

class VerdictBadge extends StatelessWidget {
  const VerdictBadge({super.key, required this.verdict});

  final InspectionVerdict verdict;

  @override
  Widget build(BuildContext context) {
    final palette = context.safetyColors;
    final (fg, bg, icon) = switch (verdict) {
      InspectionVerdict.safe => (
        palette.safe,
        palette.safeContainer,
        Icons.verified_rounded,
      ),
      InspectionVerdict.monitor => (
        palette.medium,
        palette.mediumContainer,
        Icons.visibility_rounded,
      ),
      InspectionVerdict.actionNeeded => (
        palette.critical,
        palette.criticalContainer,
        Icons.report_problem_rounded,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 5),
          Text(
            verdict.label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class SafetyScoreRing extends StatelessWidget {
  const SafetyScoreRing({
    super.key,
    required this.score,
    this.size = 92,
    this.strokeWidth = 9,
    this.color,
    this.trackColor,
    this.textColor,
    this.caption,
  });

  final int score;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Color? trackColor;
  final Color? textColor;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final clamped = score.clamp(0, 100);
    final palette = context.safetyColors;
    final effectiveColor =
        color ??
        (clamped >= 90
            ? palette.safe
            : clamped >= 70
            ? palette.medium
            : palette.critical);
    final effectiveTrack =
        trackColor ?? effectiveColor.withValues(alpha: 0.18);
    final effectiveText = textColor ?? Theme.of(context).colorScheme.onSurface;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _ScoreRingPainter(
              progress: clamped / 100,
              strokeWidth: strokeWidth,
              color: effectiveColor,
              trackColor: effectiveTrack,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$clamped%',
                style: TextStyle(
                  fontSize: size * 0.24,
                  fontWeight: FontWeight.w800,
                  color: effectiveText,
                  height: 1.0,
                ),
              ),
              if (caption != null) ...[
                const SizedBox(height: 2),
                Text(
                  caption!,
                  style: TextStyle(
                    fontSize: size * 0.115,
                    fontWeight: FontWeight.w600,
                    color: effectiveText.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  const _ScoreRingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.color,
    required this.trackColor,
  });

  final double progress;
  final double strokeWidth;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScoreRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor;
}

class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.accent,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = accent ?? scheme.primary;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: tint),
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.55),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 30, color: scheme.primary),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
