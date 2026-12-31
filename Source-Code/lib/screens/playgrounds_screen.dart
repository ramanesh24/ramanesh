import 'package:material_ui/material_ui.dart';

import '../data/safety_catalog.dart';
import '../models/safety_models.dart';
import '../services/safety_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/safety_badges.dart';

class PlaygroundsScreen extends StatelessWidget {
  const PlaygroundsScreen({super.key, required this.store});

  final SafetyStore store;

  Future<void> _showSiteDialog(
    BuildContext context, {
    PlaygroundSite? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final locationCtrl = TextEditingController(text: existing?.location ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    var ageGroup = existing?.ageGroup ?? SafetyCatalog.ageGroups.last;
    var surfaceType =
        existing?.surfaceType ?? SafetyCatalog.surfaceTypes.first;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add Playground' : 'Edit Playground'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: locationCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Location / address',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: SafetyCatalog.ageGroups.contains(ageGroup)
                      ? ageGroup
                      : SafetyCatalog.ageGroups.last,
                  decoration: const InputDecoration(labelText: 'Age group'),
                  items: SafetyCatalog.ageGroups
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => ageGroup = v);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: SafetyCatalog.surfaceTypes.contains(surfaceType)
                      ? surfaceType
                      : SafetyCatalog.surfaceTypes.first,
                  decoration: const InputDecoration(labelText: 'Surfacing'),
                  items: SafetyCatalog.surfaceTypes
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => surfaceType = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesCtrl,
                  minLines: 2,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Notes'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                if (existing == null) {
                  store.addPlayground(
                    name: nameCtrl.text,
                    location: locationCtrl.text,
                    ageGroup: ageGroup,
                    surfaceType: surfaceType,
                    notes: notesCtrl.text,
                  );
                } else {
                  store.updatePlayground(
                    existing.copyWith(
                      name: nameCtrl.text.trim(),
                      location: locationCtrl.text.trim(),
                      ageGroup: ageGroup,
                      surfaceType: surfaceType,
                      notes: notesCtrl.text.trim(),
                    ),
                  );
                }
                Navigator.pop(dialogContext);
              },
              child: Text(existing == null ? 'Add' : 'Save'),
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
    locationCtrl.dispose();
    notesCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final palette = context.safetyColors;
        final sites = store.playgrounds;

        return Scaffold(
          appBar: AppBar(title: const Text('Managed Playgrounds')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showSiteDialog(context),
            icon: const Icon(Icons.add_location_alt_outlined),
            label: const Text('Add Site'),
          ),
          body: sites.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    EmptyStateCard(
                      icon: Icons.park_outlined,
                      title: 'No playground sites yet',
                      message:
                          'Add parks, school yards, or daycare play areas to organize inspections.',
                      actionLabel: 'Add Playground',
                      onAction: () => _showSiteDialog(context),
                    ),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 96),
                  itemCount: sites.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final site = sites[index];
                    final siteInspections = store.inspectionsForPlayground(
                      site.id,
                    );
                    final openHazards = store.openHazardsForPlayground(site.id);
                    final latest = siteInspections.isNotEmpty
                        ? siteInspections.first
                        : null;

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: scheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.park_outlined,
                                    color: scheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        site.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      if (site.location.isNotEmpty)
                                        Text(
                                          site.location,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: scheme.onSurfaceVariant,
                                              ),
                                        ),
                                    ],
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _showSiteDialog(context, existing: site);
                                    } else if (value == 'delete') {
                                      store.deletePlayground(site.id);
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit site'),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Delete site'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                Chip(
                                  label: Text(site.ageGroup),
                                  visualDensity: VisualDensity.compact,
                                ),
                                Chip(
                                  label: Text(site.surfaceType),
                                  visualDensity: VisualDensity.compact,
                                ),
                                Chip(
                                  backgroundColor: openHazards > 0
                                      ? palette.criticalContainer
                                      : palette.safeContainer,
                                  label: Text(
                                    openHazards == 0
                                        ? 'No open hazards'
                                        : '$openHazards open hazard${openHazards == 1 ? '' : 's'}',
                                    style: TextStyle(
                                      color: openHazards > 0
                                          ? palette.critical
                                          : palette.safe,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ),
                            if (site.notes.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                site.notes,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Text(
                              latest == null
                                  ? 'Not inspected yet'
                                  : 'Last checked ${SafetyFormatters.shortDate(latest.timestamp)} · Score ${latest.scorePercent}%',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: scheme.primary,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
