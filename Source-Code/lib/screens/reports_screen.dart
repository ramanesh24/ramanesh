import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/safety_store.dart';
import '../utils/formatters.dart';
import '../widgets/report_dialog.dart';
import '../widgets/safety_badges.dart';
import 'hazards_screen.dart';
import 'repair_request_screen.dart';

enum _ReportsTab { hazards, inspections }

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({
    super.key,
    required this.store,
    required this.onOpenInspection,
    required this.onStartInspection,
  });

  final SafetyStore store;
  final ValueChanged<InspectionRecord> onOpenInspection;
  final VoidCallback onStartInspection;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  _ReportsTab _tab = _ReportsTab.hazards;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final openCount = widget.store.openHazardCount;
    final inspectionCount = widget.store.inspections.length;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Reports',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              '$openCount pending repair${openCount == 1 ? '' : 's'} · $inspectionCount inspection${inspectionCount == 1 ? '' : 's'}',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'New repair request',
                        onPressed: () async {
                          final ticket = await Navigator.push<HazardReport>(
                            context,
                            MaterialPageRoute<HazardReport>(
                              builder: (_) =>
                                  RepairRequestScreen(store: widget.store),
                            ),
                          );
                          if (ticket != null && context.mounted) {
                            setState(() => _tab = _ReportsTab.hazards);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Submitted repair request for "${ticket.equipmentName}".',
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.handyman_outlined),
                      ),
                      const SizedBox(width: 6),
                      IconButton.filledTonal(
                        tooltip: 'Share open hazards report',
                        onPressed: () => showSafetyReportDialog(
                          context,
                          title: 'Open Hazards Report',
                          reportText: widget.store.formatOpenHazardsReport(),
                        ),
                        icon: const Icon(Icons.share_outlined),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<_ReportsTab>(
                      segments: [
                        ButtonSegment(
                          value: _ReportsTab.hazards,
                          icon: const Icon(Icons.report_problem_outlined),
                          label: Text('Hazards ($openCount)'),
                        ),
                        ButtonSegment(
                          value: _ReportsTab.inspections,
                          icon: const Icon(Icons.assignment_turned_in_outlined),
                          label: Text('Inspections ($inspectionCount)'),
                        ),
                      ],
                      selected: {_tab},
                      onSelectionChanged: (selection) =>
                          setState(() => _tab = selection.first),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _tab == _ReportsTab.hazards
                  ? HazardsScreen(store: widget.store, embedded: true)
                  : _InspectionHistoryList(
                      store: widget.store,
                      onOpenInspection: widget.onOpenInspection,
                      onStartInspection: widget.onStartInspection,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InspectionHistoryList extends StatelessWidget {
  const _InspectionHistoryList({
    required this.store,
    required this.onOpenInspection,
    required this.onStartInspection,
  });

  final SafetyStore store;
  final ValueChanged<InspectionRecord> onOpenInspection;
  final VoidCallback onStartInspection;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final inspections = store.inspections;

    if (inspections.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        children: [
          EmptyStateCard(
            icon: Icons.fact_check_outlined,
            title: 'No inspection reports yet',
            message:
                'Complete your first playground equipment check to view saved reports here.',
            actionLabel: 'Start Inspection',
            onAction: onStartInspection,
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
      itemCount: inspections.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final record = inspections[index];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onOpenInspection(record),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  SafetyScoreRing(
                    score: record.scorePercent,
                    size: 58,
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
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${SafetyFormatters.shortDateTime(record.timestamp)} · ${record.inspectorName}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            VerdictBadge(verdict: record.verdict),
                            const SizedBox(width: 8),
                            Text(
                              '${record.passCount}P · ${record.issueCount}I',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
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
        );
      },
    );
  }
}
