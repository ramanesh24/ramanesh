import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/safety_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/safety_badges.dart';
import 'inspection_history_screen.dart';
import 'notifications_screen.dart';
import 'repair_request_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.onStartInspection,
    required this.onOpenHazards,
    required this.onOpenInspection,
    required this.onOpenPlaygrounds,
    required this.onOpenSettings,
  });

  final SafetyStore store;
  final VoidCallback onStartInspection;
  final VoidCallback onOpenHazards;
  final ValueChanged<InspectionRecord> onOpenInspection;
  final VoidCallback onOpenPlaygrounds;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.safetyColors;
    final score = store.averageSafetyScore;
    final openCount = store.openHazardCount;
    final priorityHazards = store.criticalOpenHazards.take(3).toList();
    final recentInspections = store.inspections.take(4).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
        children: [
          Row(
            children: [
              const PlaygroundLensLogo(size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PlaygroundLens',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      'Equipment safety & inspection hub',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Notifications',
                onPressed: () {
                  Navigator.push<void>(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => NotificationsScreen(
                        store: store,
                        onOpenReports: onOpenHazards,
                      ),
                    ),
                  );
                },
                style: IconButton.styleFrom(
                  backgroundColor: scheme.surfaceContainerLowest,
                  foregroundColor: scheme.primary,
                  side: BorderSide(color: palette.subtleBorder),
                ),
                icon: Badge.count(
                  count: store.unreadNotificationCount,
                  isLabelVisible: store.unreadNotificationCount > 0,
                  child: const Icon(Icons.notifications_outlined, size: 20),
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                tooltip: 'Manage playgrounds',
                onPressed: onOpenPlaygrounds,
                style: IconButton.styleFrom(
                  backgroundColor: scheme.surfaceContainerLowest,
                  foregroundColor: scheme.primary,
                  side: BorderSide(color: palette.subtleBorder),
                ),
                icon: const Icon(Icons.location_city_outlined, size: 20),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                tooltip: 'Settings',
                onPressed: onOpenSettings,
                style: IconButton.styleFrom(
                  backgroundColor: scheme.surfaceContainerLowest,
                  foregroundColor: scheme.primary,
                  side: BorderSide(color: palette.subtleBorder),
                ),
                icon: const Icon(Icons.tune_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  palette.heroStart,
                  palette.heroMiddle,
                  palette.heroEnd,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: palette.heroShadow,
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -28,
                  top: -34,
                  child: Container(
                    width: 132,
                    height: 132,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.09),
                    ),
                  ),
                ),
                Positioned(
                  right: 36,
                  bottom: -44,
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.07),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          SafetyScoreRing(
                            score: score,
                            size: 86,
                            strokeWidth: 8,
                            color: score >= 90
                                ? const Color(0xFF6EE7B7)
                                : score >= 70
                                ? const Color(0xFFFDE68A)
                                : const Color(0xFFFCA5A5),
                            trackColor: Colors.white.withValues(alpha: 0.22),
                            textColor: Colors.white,
                            caption: 'avg',
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'SAFETY READINESS',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.8,
                                      color: Colors.white.withValues(
                                        alpha: 0.95,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  openCount == 0
                                      ? 'All zones looking safe'
                                      : '$openCount open hazard${openCount == 1 ? '' : 's'} tracked',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'Run guided checks on swings, slides, climbers, and surfacing before kids play.',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: Colors.white.withValues(
                                          alpha: 0.9,
                                        ),
                                        height: 1.38,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: onStartInspection,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: palette.heroMiddle,
                            elevation: 0,
                          ),
                          icon: const Icon(Icons.fact_check_outlined),
                          label: const Text('Start Equipment Inspection'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Safety dashboard',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${store.playgrounds.length} site${store.playgrounds.length == 1 ? '' : 's'}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  label: 'Total Inspections',
                  value: '${store.totalInspectionCount}',
                  subtitle: 'Reports logged',
                  icon: Icons.fact_check_outlined,
                  accent: scheme.primary,
                  onTap: onStartInspection,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricTile(
                  label: 'Damaged Equipment',
                  value: '${store.damagedEquipmentCount}',
                  subtitle: 'Affected zones',
                  icon: Icons.construction_rounded,
                  accent: store.damagedEquipmentCount > 0
                      ? palette.high
                      : palette.safe,
                  onTap: onOpenHazards,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  label: 'Pending Repairs',
                  value: '${store.pendingRepairCount}',
                  subtitle: 'Awaiting action',
                  icon: Icons.pending_actions_rounded,
                  accent: store.pendingRepairCount > 0
                      ? palette.critical
                      : palette.safe,
                  onTap: onOpenHazards,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricTile(
                  label: 'Completed Repairs',
                  value: '${store.completedRepairCount}',
                  subtitle: 'Fixed & verified',
                  icon: Icons.task_alt_rounded,
                  accent: palette.safe,
                  onTap: onOpenHazards,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.handyman_outlined,
                        size: 18,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Repair progress',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: palette.safeContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${(store.repairCompletionRate * 100).round()}% done',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: palette.safe,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: store.repairCompletionRate,
                      minHeight: 8,
                      color: palette.safe,
                      backgroundColor: scheme.primaryContainer.withValues(
                        alpha: 0.65,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${store.completedRepairCount} completed · ${store.pendingRepairCount} pending across ${store.playgrounds.length} playground${store.playgrounds.length == 1 ? '' : 's'}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          final ticket = await Navigator.push<HazardReport>(
                            context,
                            MaterialPageRoute<HazardReport>(
                              builder: (_) => RepairRequestScreen(store: store),
                            ),
                          );
                          if (ticket != null && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Submitted repair request for "${ticket.equipmentName}".',
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.handyman_outlined, size: 16),
                        label: const Text('Repair Request'),
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Needs attention',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                onPressed: onOpenHazards,
                child: const Text('View all'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (priorityHazards.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.verified_rounded, color: palette.safe, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'No Critical or High hazards open',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            'Keep running routine visual scans before play.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...priorityHazards.map(
              (hazard) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onOpenHazards,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: hazard.severity == SafetySeverity.critical
                                  ? palette.criticalContainer
                                  : palette.highContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              hazard.category.icon,
                              size: 20,
                              color: hazard.severity == SafetySeverity.critical
                                  ? palette.critical
                                  : palette.high,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    SeverityBadge(
                                      severity: hazard.severity,
                                      compact: true,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        SafetyFormatters.relativeTime(
                                          hazard.reportedAt,
                                        ),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  hazard.title,
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${hazard.playgroundName} · ${hazard.category.label}',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: scheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Recent inspections',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push<void>(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => InspectionHistoryScreen(
                        store: store,
                        onOpenInspection: onOpenInspection,
                        onStartInspection: onStartInspection,
                      ),
                    ),
                  );
                },
                child: const Text('View history'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (recentInspections.isEmpty)
            EmptyStateCard(
              icon: Icons.fact_check_outlined,
              title: 'No inspections logged yet',
              message:
                  'Complete your first playground equipment check to start tracking safety scores.',
              actionLabel: 'Start Inspection',
              onAction: onStartInspection,
            )
          else
            ...recentInspections.map(
              (record) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onOpenInspection(record),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          SafetyScoreRing(
                            score: record.scorePercent,
                            size: 56,
                            strokeWidth: 5.5,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  record.playgroundName,
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${SafetyFormatters.shortDate(record.timestamp)} · ${record.passCount} pass, ${record.issueCount} issue${record.issueCount == 1 ? '' : 's'}',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                                const SizedBox(height: 6),
                                VerdictBadge(verdict: record.verdict),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: scheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
