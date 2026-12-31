import 'package:material_ui/material_ui.dart';

import '../models/safety_models.dart';
import '../services/safety_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/safety_badges.dart';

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
              IconButton(
                tooltip: 'Manage playgrounds',
                onPressed: onOpenPlaygrounds,
                icon: const Icon(Icons.location_city_outlined),
              ),
              IconButton(
                tooltip: 'Settings',
                onPressed: onOpenSettings,
                icon: const Icon(Icons.tune_rounded),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  scheme.primary,
                  Color.lerp(scheme.primary, const Color(0xFF115E59), 0.55)!,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    SafetyScoreRing(
                      score: score,
                      size: 86,
                      strokeWidth: 8,
                      color: score >= 90
                          ? const Color(0xFF86EFAC)
                          : score >= 70
                          ? const Color(0xFFFDE68A)
                          : const Color(0xFFFCA5A5),
                      trackColor: Colors.white.withValues(alpha: 0.2),
                      textColor: Colors.white,
                      caption: 'avg',
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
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
                          const SizedBox(height: 6),
                          Text(
                            'Run guided checks on swings, slides, climbers, and surfacing before kids play.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.88),
                                  height: 1.35,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onStartInspection,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: scheme.primary,
                    ),
                    icon: const Icon(Icons.fact_check_outlined),
                    label: const Text('Start Equipment Inspection'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  label: 'Playgrounds',
                  value: '${store.playgrounds.length}',
                  icon: Icons.park_outlined,
                  accent: scheme.primary,
                  onTap: onOpenPlaygrounds,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MetricTile(
                  label: 'Open Hazards',
                  value: '$openCount',
                  icon: Icons.report_problem_outlined,
                  accent: openCount > 0 ? palette.critical : palette.safe,
                  onTap: onOpenHazards,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MetricTile(
                  label: 'Inspections',
                  value: '${store.inspections.length}',
                  icon: Icons.assignment_turned_in_outlined,
                  accent: const Color(0xFF0369A1),
                ),
              ),
            ],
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
              Text(
                '${store.inspections.length} total',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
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
