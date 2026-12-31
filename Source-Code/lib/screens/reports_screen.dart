import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/safety_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/photo_attachment_tile.dart';
import '../widgets/report_dialog.dart';
import '../widgets/safety_badges.dart';
import 'damage_description_screen.dart';
import 'inspection_history_screen.dart';
import 'repair_request_screen.dart';

enum _ReportsSection { damaged, inspections, requests, completed }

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
  final TextEditingController _searchController = TextEditingController();
  _ReportsSection _section = _ReportsSection.damaged;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openDamageForm() async {
    if (widget.store.playgrounds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add a playground site in the Inspection tab first.'),
        ),
      );
      return;
    }
    final saved = await Navigator.push<HazardReport>(
      context,
      MaterialPageRoute<HazardReport>(
        builder: (_) => DamageDescriptionScreen(store: widget.store),
      ),
    );
    if (saved != null && mounted) {
      setState(() => _section = _ReportsSection.damaged);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Logged damage report for "${saved.equipmentName.isNotEmpty ? saved.equipmentName : saved.title}".',
          ),
        ),
      );
    }
  }

  Future<void> _openRepairRequest() async {
    final ticket = await Navigator.push<HazardReport>(
      context,
      MaterialPageRoute<HazardReport>(
        builder: (_) => RepairRequestScreen(store: widget.store),
      ),
    );
    if (ticket != null && mounted) {
      setState(() => _section = _ReportsSection.requests);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Submitted repair request for "${ticket.equipmentName}".',
          ),
        ),
      );
    }
  }

  Future<void> _changeStatus(HazardReport hazard, HazardStatus next) async {
    if (next == hazard.status) return;
    if (next == HazardStatus.resolved) {
      await _showResolveDialog(hazard);
      return;
    }
    widget.store.updateHazardStatus(hazard.id, next);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Updated "${hazard.title}" to ${next.label}.'),
        ),
      );
    }
  }

  Future<void> _showResolveDialog(HazardReport hazard) async {
    final saved = await showDialog<String>(
      context: context,
      builder: (_) => _ResolveHazardDialog(title: hazard.title),
    );
    if (saved != null && mounted) {
      widget.store.resolveHazard(hazard.id, resolutionNote: saved);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Marked "${hazard.title}" as completed.')),
      );
    }
  }

  bool _matchesQuery(HazardReport h, String q) {
    if (q.isEmpty) return true;
    return h.title.toLowerCase().contains(q) ||
        h.playgroundName.toLowerCase().contains(q) ||
        h.category.label.toLowerCase().contains(q) ||
        h.equipmentName.toLowerCase().contains(q) ||
        h.description.toLowerCase().contains(q) ||
        h.safetyObservations.toLowerCase().contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.safetyColors;

    final openHazards = widget.store.openHazards;
    final damagedItems = openHazards.where((h) => !h.isRepairRequest).toList();
    final repairRequests = openHazards.where((h) => h.isRepairRequest).toList();
    final completedRepairs = widget.store.hazards
        .where((h) => h.status == HazardStatus.resolved)
        .toList();
    final inspectionCount = widget.store.inspections.length;

    final q = _query.trim().toLowerCase();

    return Scaffold(
      floatingActionButton: switch (_section) {
        _ReportsSection.damaged => FloatingActionButton.extended(
          onPressed: _openDamageForm,
          icon: const Icon(Icons.add_alert_outlined),
          label: const Text('Report Hazard'),
        ),
        _ReportsSection.requests => FloatingActionButton.extended(
          onPressed: _openRepairRequest,
          icon: const Icon(Icons.handyman_outlined),
          label: const Text('New Request'),
        ),
        _ => null,
      },
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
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
                              'Damage, inspections, repairs & completions',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'New repair request',
                        onPressed: _openRepairRequest,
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

                  // 4-section summary strip (also switches tabs on tap)
                  Row(
                    children: [
                      _SummaryTabTile(
                        label: 'Damaged',
                        count: damagedItems.length,
                        selected: _section == _ReportsSection.damaged,
                        color: palette.critical,
                        background: palette.criticalContainer,
                        onTap: () =>
                            setState(() => _section = _ReportsSection.damaged),
                      ),
                      const SizedBox(width: 6),
                      _SummaryTabTile(
                        label: 'Inspections',
                        count: inspectionCount,
                        selected: _section == _ReportsSection.inspections,
                        color: scheme.primary,
                        background: scheme.primaryContainer,
                        onTap: () => setState(
                          () => _section = _ReportsSection.inspections,
                        ),
                      ),
                      const SizedBox(width: 6),
                      _SummaryTabTile(
                        label: 'Requests',
                        count: repairRequests.length,
                        selected: _section == _ReportsSection.requests,
                        color: palette.high,
                        background: palette.highContainer,
                        onTap: () =>
                            setState(() => _section = _ReportsSection.requests),
                      ),
                      const SizedBox(width: 6),
                      _SummaryTabTile(
                        label: 'Completed',
                        count: completedRepairs.length,
                        selected: _section == _ReportsSection.completed,
                        color: palette.safe,
                        background: palette.safeContainer,
                        onTap: () => setState(
                          () => _section = _ReportsSection.completed,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: _section == _ReportsSection.inspections
                  ? InspectionHistoryScreen(
                      store: widget.store,
                      onOpenInspection: widget.onOpenInspection,
                      onStartInspection: widget.onStartInspection,
                      embedded: true,
                    )
                  : _buildHazardListSection(
                      context,
                      items: switch (_section) {
                        _ReportsSection.damaged => damagedItems,
                        _ReportsSection.requests => repairRequests,
                        _ReportsSection.completed => completedRepairs,
                        _ReportsSection.inspections => const <HazardReport>[],
                      }.where((h) => _matchesQuery(h, q)).toList(),
                      emptyTitle: switch (_section) {
                        _ReportsSection.damaged => 'No damaged equipment open',
                        _ReportsSection.requests => 'No open repair requests',
                        _ReportsSection.completed => 'No completed repairs yet',
                        _ReportsSection.inspections => '',
                      },
                      emptyMessage: switch (_section) {
                        _ReportsSection.damaged =>
                          'All flagged equipment hazards have been addressed.',
                        _ReportsSection.requests =>
                          'Submit a repair request when equipment needs maintenance.',
                        _ReportsSection.completed =>
                          'Resolved hazards and completed repairs will appear here.',
                        _ReportsSection.inspections => '',
                      },
                      emptyIcon: switch (_section) {
                        _ReportsSection.damaged => Icons.verified_user_outlined,
                        _ReportsSection.requests => Icons.handyman_outlined,
                        _ReportsSection.completed => Icons.task_alt_rounded,
                        _ReportsSection.inspections => Icons.history_rounded,
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHazardListSection(
    BuildContext context, {
    required List<HazardReport> items,
    required String emptyTitle,
    required String emptyMessage,
    required IconData emptyIcon,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.safetyColors;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 96),
      children: [
        TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            hintText: 'Search equipment, playground, details...',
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
        const SizedBox(height: 12),
        if (items.isEmpty)
          EmptyStateCard(
            icon: emptyIcon,
            title: emptyTitle,
            message: emptyMessage,
          )
        else
          ...items.map((hazard) {
            final isResolved = hazard.status == HazardStatus.resolved;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SeverityBadge(
                            severity: hazard.severity,
                            compact: true,
                            labelOverride: hazard.isRepairRequest
                                ? hazard.repairPriority.label
                                : null,
                          ),
                          const SizedBox(width: 8),
                          RepairStatusBadge(
                            status: hazard.status,
                            compact: true,
                          ),
                          const Spacer(),
                          Text(
                            SafetyFormatters.relativeTime(
                              isResolved && hazard.resolvedAt != null
                                  ? hazard.resolvedAt!
                                  : hazard.reportedAt,
                            ),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hazard.title,
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        decoration: isResolved
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(
                                      hazard.category.icon,
                                      size: 14,
                                      color: scheme.primary,
                                    ),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Text(
                                        [
                                          hazard.playgroundName,
                                          hazard.category.label,
                                          if (hazard.equipmentName.isNotEmpty &&
                                              hazard.equipmentName !=
                                                  hazard.title)
                                            hazard.equipmentName,
                                        ].join(' · '),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: scheme.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (hazard.photoPath != null) ...[
                            const SizedBox(width: 10),
                            PhotoEvidencePreview(
                              path: hazard.photoPath!,
                              width: 58,
                              height: 58,
                            ),
                          ],
                        ],
                      ),
                      if (hazard.description.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          hazard.description,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: scheme.onSurfaceVariant,
                                height: 1.35,
                              ),
                        ),
                      ],
                      if (hazard.allPhotoPaths.length > 1) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: hazard.allPhotoPaths
                              .asMap()
                              .entries
                              .map(
                                (entry) => PhotoEvidencePreview(
                                  path: entry.value,
                                  width: 64,
                                  height: 64,
                                  viewerTitle: 'Damage photo ${entry.key + 1}',
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      if (hazard.safetyObservations.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer.withValues(
                              alpha: 0.45,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Observations: ${hazard.safetyObservations}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ],
                      if (isResolved && hazard.resolutionNote.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: palette.safeContainer.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Resolution: ${hazard.resolutionNote}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: palette.safe,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          PopupMenuButton<HazardStatus>(
                            tooltip: 'Update repair status',
                            onSelected: (status) =>
                                _changeStatus(hazard, status),
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: HazardStatus.open,
                                child: Row(
                                  children: [
                                    Icon(Icons.schedule_rounded, size: 18),
                                    SizedBox(width: 8),
                                    Text('Pending'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: HazardStatus.inProgress,
                                child: Row(
                                  children: [
                                    Icon(Icons.autorenew_rounded, size: 18),
                                    SizedBox(width: 8),
                                    Text('In Progress'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: HazardStatus.resolved,
                                child: Row(
                                  children: [
                                    Icon(Icons.check_circle_rounded, size: 18),
                                    SizedBox(width: 8),
                                    Text('Completed'),
                                  ],
                                ),
                              ),
                            ],
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer.withValues(
                                  alpha: 0.7,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.edit_note_rounded,
                                    size: 18,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'Update Status',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: scheme.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  Icon(
                                    Icons.arrow_drop_down_rounded,
                                    size: 18,
                                    color: scheme.primary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Delete entry',
                            onPressed: () {
                              widget.store.deleteHazard(hazard.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Removed "${hazard.title}".'),
                                ),
                              );
                            },
                            icon: Icon(
                              Icons.delete_outline,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _SummaryTabTile extends StatelessWidget {
  const _SummaryTabTile({
    required this.label,
    required this.count,
    required this.selected,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.safetyColors;

    return Expanded(
      child: Material(
        color: selected ? background : scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? color : palette.subtleBorder,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Column(
              children: [
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: selected ? color : scheme.onSurface,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? color : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResolveHazardDialog extends StatefulWidget {
  const _ResolveHazardDialog({required this.title});

  final String title;

  @override
  State<_ResolveHazardDialog> createState() => _ResolveHazardDialogState();
}

class _ResolveHazardDialogState extends State<_ResolveHazardDialog> {
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Mark Repair Completed'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            minLines: 2,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Resolution note (optional)',
              hintText: 'e.g., Replaced worn S-hook and tested load',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _noteController.text),
          child: const Text('Complete'),
        ),
      ],
    );
  }
}
