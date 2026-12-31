import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/safety_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/photo_attachment_tile.dart';
import '../widgets/safety_badges.dart';

class _HazardCheckDef {
  const _HazardCheckDef({
    required this.id,
    required this.title,
    required this.description,
    required this.tip,
    required this.category,
    required this.defaultSeverity,
    required this.icon,
  });

  final String id;
  final String title;
  final String description;
  final String tip;
  final EquipmentCategory category;
  final SafetySeverity defaultSeverity;
  final IconData icon;
}

class SafetyInspectionScreen extends StatefulWidget {
  const SafetyInspectionScreen({
    super.key,
    required this.store,
    this.initialPlayground,
  });

  final SafetyStore store;
  final PlaygroundSite? initialPlayground;

  @override
  State<SafetyInspectionScreen> createState() => _SafetyInspectionScreenState();
}

class _SafetyInspectionScreenState extends State<SafetyInspectionScreen> {
  static const _checks = <_HazardCheckDef>[
    _HazardCheckDef(
      id: 'si-sharp-edges',
      title: 'Sharp edges',
      description:
          'Check for metal burrs, protruding screw tips, sheared edges, or splintered wood.',
      tip: 'Visually scan child-height handrails, slide edges, and seat brackets.',
      category: EquipmentCategory.general,
      defaultSeverity: SafetySeverity.high,
      icon: Icons.cut_rounded,
    ),
    _HazardCheckDef(
      id: 'si-broken-parts',
      title: 'Broken parts',
      description:
          'Inspect for cracked swing seats, snapped chains, missing rungs, or fractured slide beds.',
      tip: 'Look at high-stress joints, connectors, and plastic enclosures.',
      category: EquipmentCategory.otherEquipment,
      defaultSeverity: SafetySeverity.critical,
      icon: Icons.broken_image_outlined,
    ),
    _HazardCheckDef(
      id: 'si-loose-bolts',
      title: 'Loose bolts',
      description:
          'Check anchors, footings, guardrails, and fasteners for wobble or missing bolt caps.',
      tip: 'Gently shake handrails, posts, and ladder rails to detect play.',
      category: EquipmentCategory.climber,
      defaultSeverity: SafetySeverity.critical,
      icon: Icons.build_outlined,
    ),
    _HazardCheckDef(
      id: 'si-damaged-surfaces',
      title: 'Damaged surfaces',
      description:
          'Verify surfacing has no deep kick-out pits, lifted rubber seams, bare concrete, or standing water.',
      tip: 'Inspect landing zones below slides, swings, and climbing frames.',
      category: EquipmentCategory.surfacing,
      defaultSeverity: SafetySeverity.high,
      icon: Icons.layers_outlined,
    ),
    _HazardCheckDef(
      id: 'si-unsafe-areas',
      title: 'Unsafe playground areas',
      description:
          'Scan for broken glass, sharp litter, faulty gate latches, blind supervision spots, or low dead branches.',
      tip: 'Walk the entire perimeter and shaded corners before children play.',
      category: EquipmentCategory.fencingGate,
      defaultSeverity: SafetySeverity.critical,
      icon: Icons.warning_amber_rounded,
    ),
  ];

  late String? _selectedSiteId;
  final Map<String, InspectionCheckResult> _results = {};
  final Map<String, TextEditingController> _noteControllers = {};
  final TextEditingController _overallNotesController = TextEditingController();
  bool _autoLogHazards = true;

  @override
  void initState() {
    super.initState();
    _selectedSiteId =
        widget.initialPlayground?.id ??
        (widget.store.playgrounds.isNotEmpty
            ? widget.store.playgrounds.first.id
            : null);
    for (final def in _checks) {
      _results[def.id] = InspectionCheckResult(
        templateId: def.id,
        title: def.title,
        category: def.category,
        status: CheckStatus.pending,
        severity: def.defaultSeverity,
      );
      _noteControllers[def.id] = TextEditingController();
    }
  }

  @override
  void dispose() {
    _overallNotesController.dispose();
    for (final c in _noteControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  PlaygroundSite? get _activeSite {
    final sites = widget.store.playgrounds;
    if (sites.isEmpty) return null;
    if (_selectedSiteId != null) {
      final found = widget.store.findPlayground(_selectedSiteId!);
      if (found != null) return found;
    }
    return sites.first;
  }

  void _update(
    _HazardCheckDef def,
    InspectionCheckResult Function(InspectionCheckResult current) transform,
  ) {
    setState(() {
      _results[def.id] = transform(_results[def.id]!);
    });
  }

  void _save() {
    final site = _activeSite;
    if (site == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a playground site first.')),
      );
      return;
    }

    final finalResults = _checks
        .map(
          (def) => _results[def.id]!.copyWith(
            note: _noteControllers[def.id]?.text ?? '',
          ),
        )
        .toList();

    final checked = finalResults
        .where((r) => r.status != CheckStatus.pending)
        .length;
    if (checked == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mark at least one safety check before saving.'),
        ),
      );
      return;
    }

    final record = widget.store.saveInspection(
      playground: site,
      equipmentCategories: _checks.map((c) => c.category).toSet().toList(),
      inspectorName: widget.store.inspectorName,
      results: finalResults,
      overallNotes: _overallNotesController.text,
      createHazardsFromIssues: _autoLogHazards,
    );

    Navigator.pop(context, record);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.safetyColors;
    final sites = widget.store.playgrounds;
    final activeSite = _activeSite;
    final list = _checks.map((c) => _results[c.id]!).toList();
    final checkedCount = list
        .where((r) => r.status != CheckStatus.pending)
        .length;
    final preview = SafetyFormatters.calculateScore(list);

    return Scaffold(
      appBar: AppBar(title: const Text('Safety Inspection')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
          children: [
            Text(
              'Check for sharp edges, broken parts, loose bolts, damaged surfaces, and unsafe playground areas.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            if (sites.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: DropdownButtonFormField<String>(
                    initialValue: activeSite?.id,
                    decoration: const InputDecoration(
                      labelText: 'Playground site',
                      prefixIcon: Icon(Icons.park_outlined),
                    ),
                    items: sites
                        .map(
                          (s) => DropdownMenuItem(
                            value: s.id,
                            child: Text(
                              s.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedSiteId = value);
                      }
                    },
                  ),
                ),
              ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '5-Point Hazard Checks',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '$checkedCount/${_checks.length} checked',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: checkedCount / _checks.length,
                minHeight: 7,
                backgroundColor: scheme.primaryContainer.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 14),
            ..._checks.map((def) {
              final result = _results[def.id]!;
              final isFlagged = result.status.isFlagged;
              final isDamaged = result.status == CheckStatus.issue;
              final isRepair = result.status == CheckStatus.needsRepair;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isDamaged
                          ? palette.critical.withValues(alpha: 0.7)
                          : isRepair
                          ? palette.medium.withValues(alpha: 0.75)
                          : result.status == CheckStatus.pass
                          ? palette.safe.withValues(alpha: 0.5)
                          : palette.subtleBorder,
                      width: isFlagged ? 1.5 : 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Icon(
                                def.icon,
                                size: 19,
                                color: scheme.primary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                def.title,
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                            if (result.status != CheckStatus.pending)
                              ConditionStatusBadge(
                                status: result.status,
                                compact: true,
                              )
                            else
                              SeverityBadge(
                                severity: result.severity,
                                compact: true,
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          def.description,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: scheme.onSurfaceVariant,
                                height: 1.38,
                              ),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.tips_and_updates_outlined,
                              size: 14,
                              color: scheme.secondary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                def.tip,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: scheme.secondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _QuickStatusTile(
                              label: 'Safe',
                              icon: Icons.check_circle_outline_rounded,
                              selected: result.status == CheckStatus.pass,
                              color: palette.safe,
                              container: palette.safeContainer,
                              onTap: () => _update(
                                def,
                                (c) => c.copyWith(status: CheckStatus.pass),
                              ),
                            ),
                            const SizedBox(width: 6),
                            _QuickStatusTile(
                              label: 'Repair',
                              icon: Icons.build_circle_outlined,
                              selected: isRepair,
                              color: palette.medium,
                              container: palette.mediumContainer,
                              onTap: () => _update(
                                def,
                                (c) => c.copyWith(
                                  status: CheckStatus.needsRepair,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            _QuickStatusTile(
                              label: 'Damaged',
                              icon: Icons.error_outline_rounded,
                              selected: isDamaged,
                              color: palette.critical,
                              container: palette.criticalContainer,
                              onTap: () => _update(
                                def,
                                (c) => c.copyWith(status: CheckStatus.issue),
                              ),
                            ),
                            const SizedBox(width: 6),
                            _QuickStatusTile(
                              label: 'N/A',
                              icon: Icons.remove_circle_outline_rounded,
                              selected: result.status == CheckStatus.na,
                              color: scheme.onSurfaceVariant,
                              container: scheme.surfaceContainerHighest,
                              onTap: () => _update(
                                def,
                                (c) => c.copyWith(status: CheckStatus.na),
                              ),
                            ),
                          ],
                        ),
                        if (isFlagged) ...[
                          const SizedBox(height: 12),
                          Divider(color: palette.subtleBorder, height: 1),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: SafetySeverity.values.map((sev) {
                              return ChoiceChip(
                                label: Text(sev.label),
                                selected: result.severity == sev,
                                visualDensity: VisualDensity.compact,
                                onSelected: (_) => _update(
                                  def,
                                  (c) => c.copyWith(severity: sev),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _noteControllers[def.id],
                            minLines: 1,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Hazard details & exact location',
                            ),
                          ),
                          const SizedBox(height: 10),
                          PhotoAttachmentControl(
                            label: 'Damage photo (Camera or Gallery)',
                            photoPath: result.photoPath,
                            onPhotoSelected: (path) => _update(
                              def,
                              (c) => path == null
                                  ? c.copyWith(clearPhoto: true)
                                  : c.copyWith(photoPath: path),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 4),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SafetyScoreRing(
                          score: preview.scorePercent,
                          size: 62,
                          strokeWidth: 6,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Live safety score',
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 4),
                              VerdictBadge(verdict: preview.verdict),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _overallNotesController,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Overall safety observations (optional)',
                      ),
                    ),
                    const SizedBox(height: 6),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _autoLogHazards,
                      onChanged: (v) => setState(() => _autoLogHazards = v),
                      title: const Text(
                        'Auto-log flagged hazards to Reports',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _save,
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Save Safety Inspection'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickStatusTile extends StatelessWidget {
  const _QuickStatusTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.container,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final Color container;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Material(
        color: selected
            ? container
            : scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? color : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: selected ? color : scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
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
