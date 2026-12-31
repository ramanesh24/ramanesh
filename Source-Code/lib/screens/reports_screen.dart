import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/safety_store.dart';
import '../widgets/report_dialog.dart';
import 'hazards_screen.dart';
import 'inspection_history_screen.dart';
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
                          icon: const Icon(Icons.history_rounded),
                          label: Text('History ($inspectionCount)'),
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
                  : InspectionHistoryScreen(
                      store: widget.store,
                      onOpenInspection: widget.onOpenInspection,
                      onStartInspection: widget.onStartInspection,
                      embedded: true,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
