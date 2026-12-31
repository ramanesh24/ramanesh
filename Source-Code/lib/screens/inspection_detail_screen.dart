import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/safety_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/photo_attachment_tile.dart';
import '../widgets/report_dialog.dart';
import '../widgets/safety_badges.dart';

class InspectionDetailScreen extends StatelessWidget {
  const InspectionDetailScreen({
    super.key,
    required this.store,
    required this.record,
  });

  final SafetyStore store;
  final InspectionRecord record;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.safetyColors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inspection Report'),
        actions: [
          IconButton(
            tooltip: 'Share report',
            onPressed: () => showSafetyReportDialog(
              context,
              title: 'Inspection Report',
              reportText: store.formatInspectionReport(record),
            ),
            icon: const Icon(Icons.share_outlined),
          ),
          IconButton(
            tooltip: 'Delete inspection',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('Delete Inspection?'),
                  content: const Text(
                    'This removes the inspection record from local history. Logged hazards stay in the Hazards tab.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(dialogContext, true),
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.critical,
                      ),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (confirm == true && context.mounted) {
                store.deleteInspection(record.id);
                Navigator.pop(context);
              }
            },
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  SafetyScoreRing(
                    score: record.scorePercent,
                    size: 84,
                    strokeWidth: 8,
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.playgroundName,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          SafetyFormatters.shortDateTime(record.timestamp),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                        Text(
                          'By ${record.inspectorName}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 8),
                        VerdictBadge(verdict: record.verdict),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SummaryPill(
                  label: 'Safe',
                  value: '${record.safeCount}',
                  color: palette.safe,
                  container: palette.safeContainer,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _SummaryPill(
                  label: 'Repair',
                  value: '${record.needsRepairCount}',
                  color: palette.medium,
                  container: palette.mediumContainer,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _SummaryPill(
                  label: 'Damaged',
                  value: '${record.damagedCount}',
                  color: palette.critical,
                  container: palette.criticalContainer,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _SummaryPill(
                  label: 'N/A',
                  value: '${record.naCount}',
                  color: scheme.onSurfaceVariant,
                  container: scheme.surfaceContainerHighest,
                ),
              ),
            ],
          ),
          if (record.overallNotes.isNotEmpty) ...[
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Inspector notes',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      record.overallNotes,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          Text(
            'Itemized checklist (${record.results.length})',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          ...record.results.map((item) {
            final (icon, color, container) = switch (item.status) {
              CheckStatus.pass => (
                Icons.check_circle_rounded,
                palette.safe,
                palette.safeContainer,
              ),
              CheckStatus.needsRepair => (
                Icons.build_circle_rounded,
                palette.medium,
                palette.mediumContainer,
              ),
              CheckStatus.issue => (
                Icons.error_rounded,
                palette.critical,
                palette.criticalContainer,
              ),
              CheckStatus.na => (
                Icons.remove_circle_outline_rounded,
                scheme.onSurfaceVariant,
                scheme.surfaceContainerHighest,
              ),
              CheckStatus.pending => (
                Icons.radio_button_unchecked_rounded,
                scheme.onSurfaceVariant,
                scheme.surfaceContainerHighest,
              ),
            };
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: container,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(icon, size: 18, color: color),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  item.category.label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              ConditionStatusBadge(
                                status: item.status,
                                compact: true,
                              ),
                              if (item.status.isFlagged) ...[
                                const SizedBox(height: 4),
                                SeverityBadge(
                                  severity: item.severity,
                                  compact: true,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                      if (item.note.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          item.note,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                      if (item.photoPath != null) ...[
                        const SizedBox(height: 10),
                        PhotoEvidencePreview(
                          path: item.photoPath!,
                          width: double.infinity,
                          height: 150,
                          borderRadius: 12,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => showSafetyReportDialog(
              context,
              title: 'Inspection Report',
              reportText: store.formatInspectionReport(record),
            ),
            icon: const Icon(Icons.copy_all_rounded),
            label: const Text('View & Copy Text Report'),
          ),
        ],
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
    required this.label,
    required this.value,
    required this.color,
    required this.container,
  });

  final String label;
  final String value;
  final Color color;
  final Color container;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: container,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
