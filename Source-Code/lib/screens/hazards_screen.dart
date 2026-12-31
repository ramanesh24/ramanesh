import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/safety_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/photo_attachment_tile.dart';
import '../widgets/report_dialog.dart';
import '../widgets/safety_badges.dart';

class HazardsScreen extends StatefulWidget {
  const HazardsScreen({
    super.key,
    required this.store,
    this.embedded = false,
  });

  final SafetyStore store;
  final bool embedded;

  @override
  State<HazardsScreen> createState() => _HazardsScreenState();
}

class _HazardsScreenState extends State<HazardsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _filter = 'Open';

  static const _filters = ['Open', 'Critical', 'High', 'Resolved', 'All'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showResolveDialog(HazardReport hazard) async {
    final noteCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Mark Hazard Resolved'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              hazard.title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtrl,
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
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Mark Resolved'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      widget.store.resolveHazard(hazard.id, resolutionNote: noteCtrl.text);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Resolved "${hazard.title}".')),
      );
    }
    noteCtrl.dispose();
  }

  Future<void> _showQuickReportSheet() async {
    final sites = widget.store.playgrounds;
    if (sites.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add a playground site in the Inspect tab first.'),
        ),
      );
      return;
    }

    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    var selectedSite = sites.first;
    var category = EquipmentCategory.surfacing;
    var severity = SafetySeverity.high;
    String? photoPath;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quick Hazard Report',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'Flag an immediate safety concern without running a full checklist.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedSite.id,
                  decoration: const InputDecoration(labelText: 'Playground'),
                  items: sites
                      .map(
                        (s) => DropdownMenuItem(value: s.id, child: Text(s.name)),
                      )
                      .toList(),
                  onChanged: (value) {
                    final match = sites.firstWhere((s) => s.id == value);
                    setSheetState(() => selectedSite = match);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<EquipmentCategory>(
                  initialValue: category,
                  decoration: const InputDecoration(
                    labelText: 'Equipment category',
                  ),
                  items: EquipmentCategory.values
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Row(
                            children: [
                              Icon(c.icon, size: 18),
                              const SizedBox(width: 8),
                              Text(c.label),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setSheetState(() => category = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Hazard title',
                    hintText: 'e.g., Broken glass near slide exit',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  minLines: 2,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Details & exact spot',
                    hintText: 'Help maintenance locate and fix it quickly',
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Severity',
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: SafetySeverity.values.map((sev) {
                    return ChoiceChip(
                      label: Text(sev.label),
                      selected: severity == sev,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => setSheetState(() => severity = sev),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                PhotoAttachmentControl(
                  label: 'Damage photo (Camera or Gallery)',
                  photoPath: photoPath,
                  onPhotoSelected: (path) =>
                      setSheetState(() => photoPath = path),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      if (titleCtrl.text.trim().isEmpty) return;
                      widget.store.addHazard(
                        playground: selectedSite,
                        category: category,
                        title: titleCtrl.text,
                        description: descCtrl.text,
                        severity: severity,
                        photoPath: photoPath,
                      );
                      Navigator.pop(sheetContext, true);
                    },
                    icon: const Icon(Icons.report_problem_outlined),
                    label: const Text('Log Hazard'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    titleCtrl.dispose();
    descCtrl.dispose();
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hazard logged to action tracker.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.safetyColors;
    final q = _query.trim().toLowerCase();

    final filtered = widget.store.hazards.where((h) {
      final matchesFilter = switch (_filter) {
        'Open' => h.status == HazardStatus.open,
        'Resolved' => h.status == HazardStatus.resolved,
        'Critical' =>
          h.status == HazardStatus.open &&
              h.severity == SafetySeverity.critical,
        'High' =>
          h.status == HazardStatus.open && h.severity == SafetySeverity.high,
        _ => true,
      };
      final matchesQuery =
          q.isEmpty ||
          h.title.toLowerCase().contains(q) ||
          h.playgroundName.toLowerCase().contains(q) ||
          h.category.label.toLowerCase().contains(q) ||
          h.description.toLowerCase().contains(q);
      return matchesFilter && matchesQuery;
    }).toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showQuickReportSheet,
        icon: const Icon(Icons.add_alert_outlined),
        label: const Text('Report Hazard'),
      ),
      body: SafeArea(
        top: !widget.embedded,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            18,
            widget.embedded ? 6 : 14,
            18,
            96,
          ),
          children: [
            if (!widget.embedded) ...[
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hazard Tracker',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                        ),
                        Text(
                          '${widget.store.openHazardCount} open · ${widget.store.resolvedHazardCount} resolved',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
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
              const SizedBox(height: 14),
            ],
            TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search hazard, playground, equipment...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
            const SizedBox(height: 12),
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
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              EmptyStateCard(
                icon: Icons.verified_user_outlined,
                title: 'No matching hazards',
                message: _filter == 'Open'
                    ? 'Great news — no open hazards match your current view.'
                    : 'Try changing filters or log a new equipment hazard.',
              )
            else
              ...filtered.map((hazard) {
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
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: isResolved
                                      ? palette.safeContainer
                                      : scheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  hazard.status.label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: isResolved
                                        ? palette.safe
                                        : scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                SafetyFormatters.relativeTime(
                                  hazard.reportedAt,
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
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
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
                                            '${hazard.playgroundName} · ${hazard.category.label}',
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
                          if (isResolved &&
                              hazard.resolutionNote.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: palette.safeContainer.withValues(
                                  alpha: 0.55,
                                ),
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
                              if (!isResolved)
                                FilledButton.tonalIcon(
                                  onPressed: () => _showResolveDialog(hazard),
                                  icon: const Icon(
                                    Icons.check_circle_outline,
                                    size: 18,
                                  ),
                                  label: const Text('Mark Resolved'),
                                )
                              else
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      widget.store.reopenHazard(hazard.id),
                                  icon: const Icon(Icons.refresh, size: 18),
                                  label: const Text('Reopen'),
                                ),
                              const Spacer(),
                              IconButton(
                                tooltip: 'Delete hazard',
                                onPressed: () {
                                  widget.store.deleteHazard(hazard.id);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Removed "${hazard.title}".',
                                      ),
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
        ),
      ),
    );
  }
}
