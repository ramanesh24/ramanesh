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

    // 1. Protective safety shield outline (child safety symbol)
    final shieldPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.96)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.062
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final shield = Path()
      ..moveTo(w * 0.50, h * 0.14)
      ..lineTo(w * 0.80, h * 0.25)
      ..lineTo(w * 0.80, h * 0.50)
      ..quadraticBezierTo(w * 0.80, h * 0.74, w * 0.50, h * 0.86)
      ..quadraticBezierTo(w * 0.20, h * 0.74, w * 0.20, h * 0.50)
      ..lineTo(w * 0.20, h * 0.25)
      ..close();
    canvas.drawPath(shield, shieldPaint);

    // 2. Playground slide & swing frame motif inside the shield
    final equipmentPaint = Paint()
      ..color = const Color(0xFFBAE6FD)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.052
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Swing crossbar + angled left support + suspended swing
    canvas.drawLine(
      Offset(w * 0.30, h * 0.35),
      Offset(w * 0.61, h * 0.35),
      equipmentPaint,
    );
    canvas.drawLine(
      Offset(w * 0.33, h * 0.35),
      Offset(w * 0.29, h * 0.61),
      equipmentPaint,
    );
    // Tiny swing rope & seat
    canvas.drawLine(
      Offset(w * 0.43, h * 0.35),
      Offset(w * 0.43, h * 0.52),
      equipmentPaint..strokeWidth = w * 0.036,
    );
    canvas.drawLine(
      Offset(w * 0.38, h * 0.53),
      Offset(w * 0.48, h * 0.53),
      equipmentPaint..strokeWidth = w * 0.048,
    );

    // Curved slide silhouette arcing down-right
    final slidePath = Path()
      ..moveTo(w * 0.55, h * 0.35)
      ..quadraticBezierTo(w * 0.58, h * 0.50, w * 0.71, h * 0.54);
    canvas.drawPath(
      slidePath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.92)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.050
        ..strokeCap = StrokeCap.round,
    );

    // 3. Inspection magnifying lens overlapping lower-center with soft blue backing
    final lensCenter = Offset(w * 0.55, h * 0.58);
    final lensRadius = w * 0.14;

    canvas.drawCircle(
      lensCenter,
      lensRadius,
      Paint()
        ..color = const Color(0xFF1D4ED8)
        ..style = PaintingStyle.fill,
    );

    final lensPaint = Paint()
      ..color = const Color(0xFFFBBF24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.060
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(lensCenter, lensRadius, lensPaint);
    canvas.drawLine(
      Offset(lensCenter.dx + w * 0.10, lensCenter.dy + h * 0.10),
      Offset(w * 0.73, h * 0.76),
      lensPaint,
    );

    // 4. Safety checkmark inside the magnifying lens
    final check = Path()
      ..moveTo(lensCenter.dx - w * 0.055, lensCenter.dy + h * 0.005)
      ..lineTo(lensCenter.dx - w * 0.012, lensCenter.dy + h * 0.048)
      ..lineTo(lensCenter.dx + w * 0.062, lensCenter.dy - h * 0.040);
    canvas.drawPath(
      check,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.046
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SeverityBadge extends StatelessWidget {
  const SeverityBadge({
    super.key,
    required this.severity,
    this.compact = false,
    this.labelOverride,
  });

  final SafetySeverity severity;
  final bool compact;
  final String? labelOverride;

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
            labelOverride ?? severity.label,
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

class ConditionStatusBadge extends StatelessWidget {
  const ConditionStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final CheckStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.safetyColors;
    final (fg, bg, icon) = switch (status) {
      CheckStatus.pass => (
        palette.safe,
        palette.safeContainer,
        Icons.check_circle_rounded,
      ),
      CheckStatus.needsRepair => (
        palette.medium,
        palette.mediumContainer,
        Icons.build_circle_rounded,
      ),
      CheckStatus.issue => (
        palette.critical,
        palette.criticalContainer,
        Icons.error_rounded,
      ),
      CheckStatus.na => (
        scheme.onSurfaceVariant,
        scheme.surfaceContainerHighest,
        Icons.remove_circle_outline_rounded,
      ),
      CheckStatus.pending => (
        scheme.onSurfaceVariant,
        scheme.surfaceContainerHighest,
        Icons.radio_button_unchecked_rounded,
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
            status.label,
            style: TextStyle(
              color: fg,
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class RepairStatusBadge extends StatelessWidget {
  const RepairStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final HazardStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.safetyColors;
    final (fg, bg, icon) = switch (status) {
      HazardStatus.open => (
        palette.medium,
        palette.mediumContainer,
        Icons.schedule_rounded,
      ),
      HazardStatus.inProgress => (
        scheme.primary,
        scheme.primaryContainer,
        Icons.autorenew_rounded,
      ),
      HazardStatus.resolved => (
        palette.safe,
        palette.safeContainer,
        Icons.check_circle_rounded,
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
            status.label,
            style: TextStyle(
              color: fg,
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w700,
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
    this.subtitle,
    this.accent,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? subtitle;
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
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: tint.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, size: 19, color: tint),
                  ),
                  const Spacer(),
                  if (onTap != null)
                    Icon(
                      Icons.arrow_outward_rounded,
                      size: 16,
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.65),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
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
