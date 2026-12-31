import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/safety_catalog.dart';
import '../services/safety_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/photo_attachment_tile.dart';
import '../widgets/safety_badges.dart';
import 'playground_details_screen.dart';
import 'safety_inspection_screen.dart';

class InspectScreen extends StatefulWidget {
  const InspectScreen({
    super.key,
    required this.store,
    required this.onInspectionSaved,
  });

  final SafetyStore store;
  final ValueChanged<InspectionRecord> onInspectionSaved;

  @override
  State<InspectScreen> createState() => _InspectScreenState();
}

class _InspectScreenState extends State<InspectScreen> {
  String? _selectedSiteId;
  static const _coreCategories = <EquipmentCategory>{
    EquipmentCategory.swings,
    EquipmentCategory.slide,
    EquipmentCategory.seesawSpinner,
    EquipmentCategory.climber,
    EquipmentCategory.otherEquipment,
  };

  final Set<EquipmentCategory> _selectedCategories = {..._coreCategories};
  final Map<String, InspectionCheckResult> _draftResults = {};
  final Map<String, TextEditingController> _noteControllers = {};
  final TextEditingController _overallNotesController = TextEditingController();
  late final TextEditingController _inspectorController;
  bool _createHazardsFromIssues = true;

  @override
  void initState() {
    super.initState();
    _inspectorController = TextEditingController(
      text: widget.store.inspectorName,
    );
    if (widget.store.playgrounds.isNotEmpty) {
      _selectedSiteId = widget.store.playgrounds.first.id;
    }
    _syncChecklistItems();
  }

  @override
  void dispose() {
    _overallNotesController.dispose();
    _inspectorController.dispose();
    for (final controller in _noteControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _syncChecklistItems() {
    final templates = SafetyCatalog.templatesForCategories(
      _selectedCategories,
    );
    for (final template in templates) {
      _draftResults.putIfAbsent(
        template.id,
        () => InspectionCheckResult(
          templateId: template.id,
          title: template.title,
          category: template.category,
          status: CheckStatus.pending,
          severity: template.defaultSeverity,
        ),
      );
      _noteControllers.putIfAbsent(template.id, () => TextEditingController());
    }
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

  void _toggleCategory(EquipmentCategory category) {
    setState(() {
      if (_selectedCategories.contains(category)) {
        if (_selectedCategories.length > 1) {
          _selectedCategories.remove(category);
        }
      } else {
        _selectedCategories.add(category);
      }
      _syncChecklistItems();
    });
  }

  void _updateResult(
    ChecklistTemplateItem template,
    InspectionCheckResult Function(InspectionCheckResult current) transform,
  ) {
    setState(() {
      final current =
          _draftResults[template.id] ??
          InspectionCheckResult(
            templateId: template.id,
            title: template.title,
            category: template.category,
            status: CheckStatus.pending,
            severity: template.defaultSeverity,
          );
      _draftResults[template.id] = transform(current);
    });
  }

  void _markRemainingPass() {
    final templates = SafetyCatalog.templatesForCategories(
      _selectedCategories,
    );
    setState(() {
      for (final template in templates) {
        final current = _draftResults[template.id];
        if (current == null || current.status == CheckStatus.pending) {
          _draftResults[template.id] = InspectionCheckResult(
            templateId: template.id,
            title: template.title,
            category: template.category,
            status: CheckStatus.pass,
            severity: template.defaultSeverity,
          );
        }
      }
    });
  }

  Future<void> _showQuickAddPlayground() async {
    final created = await Navigator.push<PlaygroundSite>(
      context,
      MaterialPageRoute<PlaygroundSite>(
        builder: (_) => PlaygroundDetailsScreen(store: widget.store),
      ),
    );
    if (created != null && mounted) {
      setState(() => _selectedSiteId = created.id);
    }
  }

  void _submitInspection() {
    final site = _activeSite;
    if (site == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a playground site first.')),
      );
      return;
    }

    final templates = SafetyCatalog.templatesForCategories(
      _selectedCategories,
    );
    final results = templates.map((template) {
      final base = _draftResults[template.id]!;
      return base.copyWith(note: _noteControllers[template.id]?.text ?? '');
    }).toList();

    final answered = results
        .where((r) => r.status != CheckStatus.pending)
        .length;
    if (answered == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mark at least one checklist item before saving.'),
        ),
      );
      return;
    }

    final record = widget.store.saveInspection(
      playground: site,
      equipmentCategories: _selectedCategories.toList(),
      inspectorName: _inspectorController.text,
      results: results,
      overallNotes: _overallNotesController.text,
      createHazardsFromIssues: _createHazardsFromIssues,
    );

    // Reset draft statuses for next inspection
    setState(() {
      _overallNotesController.clear();
      for (final controller in _noteControllers.values) {
        controller.clear();
      }
      _draftResults.clear();
      _syncChecklistItems();
    });

    final issueCount = record.issueCount;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          issueCount > 0 && _createHazardsFromIssues
              ? 'Saved inspection (${record.scorePercent}%) & logged $issueCount hazard${issueCount == 1 ? '' : 's'}.'
              : 'Saved inspection for ${site.name} (${record.scorePercent}%).',
        ),
      ),
    );
    widget.onInspectionSaved(record);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.safetyColors;
    final sites = widget.store.playgrounds;
    final activeSite = _activeSite;
    final templates = SafetyCatalog.templatesForCategories(
      _selectedCategories,
    );
    final activeResults = templates
        .map((t) => _draftResults[t.id]!)
        .toList();
    final checkedCount = activeResults
        .where((r) => r.status != CheckStatus.pending)
        .length;
    final issueCount = activeResults
        .where((r) => r.status == CheckStatus.issue)
        .length;
    final previewScore = SafetyFormatters.calculateScore(activeResults);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
        children: [
          Text(
            'Inspect Equipment',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Select a playground and equipment zones to run a guided safety check.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          Card(
            color: scheme.primaryContainer.withValues(alpha: 0.5),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.shield_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '5-Point Safety Inspection',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: scheme.onPrimaryContainer,
                              ),
                        ),
                        Text(
                          'Sharp edges, broken parts, loose bolts, surfaces & unsafe areas',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: scheme.onPrimaryContainer),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonal(
                    onPressed: () async {
                      final record = await Navigator.push<InspectionRecord>(
                        context,
                        MaterialPageRoute<InspectionRecord>(
                          builder: (_) => SafetyInspectionScreen(
                            store: widget.store,
                            initialPlayground: activeSite,
                          ),
                        ),
                      );
                      if (record != null && mounted) {
                        widget.onInspectionSaved(record);
                      }
                    },
                    child: const Text('Start'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '1. Playground site',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _showQuickAddPlayground,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('New site'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (sites.isEmpty)
                    OutlinedButton.icon(
                      onPressed: _showQuickAddPlayground,
                      icon: const Icon(Icons.add_location_alt_outlined),
                      label: const Text('Add your first playground'),
                    )
                  else
                    DropdownButtonFormField<String>(
                      initialValue: activeSite?.id,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.park_outlined),
                      ),
                      items: sites
                          .map(
                            (site) => DropdownMenuItem(
                              value: site.id,
                              child: Text(
                                site.name,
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
                  if (activeSite != null) ...[
                    if (activeSite.address.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.home_work_outlined,
                            size: 14,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              activeSite.address,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Chip(
                          avatar: const Icon(Icons.groups_outlined, size: 16),
                          label: Text(activeSite.ageGroup),
                          visualDensity: VisualDensity.compact,
                        ),
                        Chip(
                          avatar: const Icon(Icons.layers_outlined, size: 16),
                          label: Text(activeSite.surfaceType),
                          visualDensity: VisualDensity.compact,
                        ),
                        if (activeSite.inspectionDate != null)
                          Chip(
                            avatar: const Icon(
                              Icons.calendar_today_outlined,
                              size: 14,
                            ),
                            label: Text(
                              SafetyFormatters.shortDate(
                                activeSite.inspectionDate!,
                              ),
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: _inspectorController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Inspector name',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '2. Equipment zones to inspect',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _selectedCategories
                              ..clear()
                              ..addAll(_coreCategories);
                            _syncChecklistItems();
                          });
                        },
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text('Core 5'),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _selectedCategories.addAll(
                              EquipmentCategory.values,
                            );
                            _syncChecklistItems();
                          });
                        },
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text('All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: EquipmentCategory.values.map((category) {
                      final selected = _selectedCategories.contains(category);
                      return FilterChip(
                        avatar: Icon(category.icon, size: 17),
                        label: Text(category.label),
                        selected: selected,
                        onSelected: (_) => _toggleCategory(category),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '3. Safety checklist',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '$checkedCount of ${templates.length} checked · $issueCount issue${issueCount == 1 ? '' : 's'}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: _markRemainingPass,
                icon: const Icon(Icons.done_all_rounded, size: 18),
                label: const Text('Pass rest'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: templates.isEmpty ? 0 : checkedCount / templates.length,
              minHeight: 7,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 14),
          ...EquipmentCategory.values
              .where((cat) => _selectedCategories.contains(cat))
              .expand((category) {
            final sectionItems = templates
                .where((t) => t.category == category)
                .toList();
            if (sectionItems.isEmpty) return const <Widget>[];
            final sectionChecked = sectionItems
                .where((t) => _draftResults[t.id]!.status != CheckStatus.pending)
                .length;
            return <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 6, 2, 10),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        category.icon,
                        size: 18,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        category.label,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: sectionChecked == sectionItems.length
                            ? palette.safeContainer
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$sectionChecked/${sectionItems.length}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: sectionChecked == sectionItems.length
                              ? palette.safe
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ...sectionItems.map((template) {
            final result = _draftResults[template.id]!;
            final isFlagged = result.status.isFlagged;
            final isDamaged = result.status == CheckStatus.issue;
            final isNeedsRepair = result.status == CheckStatus.needsRepair;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(
                    color: isDamaged
                        ? palette.critical.withValues(alpha: 0.7)
                        : isNeedsRepair
                        ? palette.medium.withValues(alpha: 0.75)
                        : result.status == CheckStatus.pass
                        ? palette.safe.withValues(alpha: 0.5)
                        : palette.subtleBorder,
                    width: isFlagged ? 1.5 : 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            template.category.icon,
                            size: 16,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              template.category.label,
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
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
                        template.title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        template.description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 6),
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
                              template.inspectionTip,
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
                          _StatusChoiceButton(
                            label: 'Safe',
                            icon: Icons.check_circle_outline_rounded,
                            selected: result.status == CheckStatus.pass,
                            color: palette.safe,
                            container: palette.safeContainer,
                            onTap: () => _updateResult(
                              template,
                              (c) => c.copyWith(status: CheckStatus.pass),
                            ),
                          ),
                          const SizedBox(width: 6),
                          _StatusChoiceButton(
                            label: 'Needs Repair',
                            shortLabel: 'Repair',
                            icon: Icons.build_circle_outlined,
                            selected: isNeedsRepair,
                            color: palette.medium,
                            container: palette.mediumContainer,
                            onTap: () => _updateResult(
                              template,
                              (c) => c.copyWith(
                                status: CheckStatus.needsRepair,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          _StatusChoiceButton(
                            label: 'Damaged',
                            icon: Icons.error_outline_rounded,
                            selected: isDamaged,
                            color: palette.critical,
                            container: palette.criticalContainer,
                            onTap: () => _updateResult(
                              template,
                              (c) => c.copyWith(status: CheckStatus.issue),
                            ),
                          ),
                          const SizedBox(width: 6),
                          _StatusChoiceButton(
                            label: 'N/A',
                            icon: Icons.remove_circle_outline_rounded,
                            selected: result.status == CheckStatus.na,
                            color: scheme.onSurfaceVariant,
                            container: scheme.surfaceContainerHighest,
                            onTap: () => _updateResult(
                              template,
                              (c) => c.copyWith(status: CheckStatus.na),
                            ),
                          ),
                        ],
                      ),
                      if (isFlagged) ...[
                        const SizedBox(height: 12),
                        Divider(color: palette.subtleBorder, height: 1),
                        const SizedBox(height: 12),
                        Text(
                          'Hazard severity',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: SafetySeverity.values.map((sev) {
                            return ChoiceChip(
                              label: Text(sev.label),
                              selected: result.severity == sev,
                              visualDensity: VisualDensity.compact,
                              onSelected: (_) => _updateResult(
                                template,
                                (c) => c.copyWith(severity: sev),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _noteControllers[template.id],
                          minLines: 1,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Describe the issue & exact location',
                            hintText: 'e.g., West swing bay 2 hook worn thin',
                          ),
                        ),
                        const SizedBox(height: 10),
                        PhotoAttachmentControl(
                          label: 'Damage photo (Camera or Gallery)',
                          photoPath: result.photoPath,
                          onPhotoSelected: (path) => _updateResult(
                            template,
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
            ];
          }),
          const SizedBox(height: 6),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SafetyScoreRing(
                        score: previewScore.scorePercent,
                        size: 62,
                        strokeWidth: 6,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Live safety preview',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            VerdictBadge(verdict: previewScore.verdict),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _overallNotesController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Overall inspection notes (optional)',
                      hintText: 'Weather, maintenance requests, follow-up date...',
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _createHazardsFromIssues,
                    onChanged: (v) =>
                        setState(() => _createHazardsFromIssues = v),
                    title: const Text(
                      'Auto-log flagged issues as open hazards',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    subtitle: const Text(
                      'Tracks follow-up fixes in the Hazards tab.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _submitInspection,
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
    );
  }
}

class _StatusChoiceButton extends StatelessWidget {
  const _StatusChoiceButton({
    required this.label,
    this.shortLabel,
    required this.icon,
    required this.selected,
    required this.color,
    required this.container,
    required this.onTap,
  });

  final String label;
  final String? shortLabel;
  final IconData icon;
  final bool selected;
  final Color color;
  final Color container;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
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
                    shortLabel ?? label,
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
      ),
    );
  }
}
