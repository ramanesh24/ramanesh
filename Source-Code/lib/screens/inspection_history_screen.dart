import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/safety_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/safety_badges.dart';

class InspectionHistoryScreen extends StatefulWidget {
  const InspectionHistoryScreen({
    super.key,
    required this.store,
    required this.onOpenInspection,
    required this.onStartInspection,
    this.embedded = false,
  });

  final SafetyStore store;
  final ValueChanged<InspectionRecord> onOpenInspection;
  final VoidCallback onStartInspection;
  final bool embedded;

  @override
  State<InspectionHistoryScreen> createState() =>
      _InspectionHistoryScreenState();
}

class _InspectionHistoryScreenState extends State<InspectionHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _filter = 'All';

  static const _filters = [
    'All',
    'Safe to Play',
    'Monitor Closely',
    'Action Needed',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.safetyColors;
    final q = _query.trim().toLowerCase();

    final filtered = widget.store.inspections.where((record) {
      final matchesFilter = switch (_filter) {
        'Safe to Play' => record.verdict == InspectionVerdict.safe,
        'Monitor Closely' => record.verdict == InspectionVerdict.monitor,
        'Action Needed' => record.verdict == InspectionVerdict.actionNeeded,
        _ => true,
      };
      final matchesQuery =
          q.isEmpty ||
          record.playgroundName.toLowerCase().contains(q) ||
          record.inspectorName.toLowerCase().contains(q) ||
          record.overallNotes.toLowerCase().contains(q);
      return matchesFilter && matchesQuery;
    }).toList();

    final content = ListView(
      padding: EdgeInsets.fromLTRB(
        18,
        widget.embedded ? 8 : 12,
        18,
        28,
      ),
      children: [
        if (!widget.embedded) ...[
          Text(
            'Review previous playground inspections, dates, and equipment conditions.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
        ],
        TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            hintText: 'Search playground or inspector...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                    icon: const Icon(Icons.close),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _filters.map((filter) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(filter),
                  selected: _filter == filter,
                  onSelected: (_) => setState(() => _filter = filter),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          EmptyStateCard(
            icon: Icons.history_rounded,
            title: widget.store.inspections.isEmpty
                ? 'No inspection history yet'
                : 'No matching inspections',
            message: widget.store.inspections.isEmpty
                ? 'Complete your first playground equipment check to build your inspection history.'
                : 'Try adjusting your search or condition filter.',
            actionLabel: widget.store.inspections.isEmpty
                ? 'Start Inspection'
                : null,
            onAction: widget.store.inspections.isEmpty
                ? widget.onStartInspection
                : null,
          )
        else
          ...filtered.map(
            (record) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => widget.onOpenInspection(record),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today_outlined,
                                        size: 13,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 5),
                                      Expanded(
                                        child: Text(
                                          SafetyFormatters.shortDateTime(
                                            record.timestamp,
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
                        const SizedBox(height: 12),
                        Divider(color: palette.subtleBorder, height: 1),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _ConditionChip(
                              icon: Icons.check_circle_rounded,
                              label: '${record.safeCount} Safe',
                              color: palette.safe,
                              background: palette.safeContainer,
                            ),
                            _ConditionChip(
                              icon: Icons.build_circle_rounded,
                              label: '${record.needsRepairCount} Needs Repair',
                              color: palette.medium,
                              background: palette.mediumContainer,
                            ),
                            _ConditionChip(
                              icon: Icons.error_rounded,
                              label: '${record.damagedCount} Damaged',
                              color: palette.critical,
                              background: palette.criticalContainer,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    if (widget.embedded) return content;

    return Scaffold(
      appBar: AppBar(title: const Text('Inspection History')),
      body: SafeArea(child: content),
    );
  }
}

class _ConditionChip extends StatelessWidget {
  const _ConditionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
