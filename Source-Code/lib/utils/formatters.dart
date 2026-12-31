import '../models/models.dart';

abstract final class SafetyFormatters {
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String shortDate(DateTime date) {
    final month = _months[date.month - 1];
    return '$month ${date.day}, ${date.year}';
  }

  static String shortDateTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '${shortDate(date)} · $hour:$minute $period';
  }

  static String relativeTime(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final diff = reference.difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return shortDate(date);
  }

  static ({int scorePercent, InspectionVerdict verdict}) calculateScore(
    Iterable<InspectionCheckResult> results,
  ) {
    final applicable = results
        .where(
          (r) =>
              r.status == CheckStatus.pass ||
              r.status == CheckStatus.needsRepair ||
              r.status == CheckStatus.issue,
        )
        .toList();
    if (applicable.isEmpty) {
      return (scorePercent: 100, verdict: InspectionVerdict.monitor);
    }

    var earned = 0.0;
    for (final item in applicable) {
      if (item.status == CheckStatus.pass) {
        earned += 1.0;
      } else if (item.status == CheckStatus.needsRepair) {
        earned += 0.5;
      }
    }
    final score = ((earned / applicable.length) * 100).round();
    final hasCriticalIssue = applicable.any(
      (r) => r.status.isFlagged && r.severity == SafetySeverity.critical,
    );
    final hasDamaged = applicable.any((r) => r.status == CheckStatus.issue);
    final hasNeedsRepair = applicable.any(
      (r) => r.status == CheckStatus.needsRepair,
    );
    final hasHighIssue = applicable.any(
      (r) => r.status.isFlagged && r.severity == SafetySeverity.high,
    );

    final InspectionVerdict verdict;
    if (hasCriticalIssue || score < 70) {
      verdict = InspectionVerdict.actionNeeded;
    } else if (hasHighIssue || hasDamaged || hasNeedsRepair || score < 92) {
      verdict = InspectionVerdict.monitor;
    } else {
      verdict = InspectionVerdict.safe;
    }

    return (scorePercent: score, verdict: verdict);
  }
}
