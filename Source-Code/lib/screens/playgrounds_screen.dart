import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/safety_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/safety_badges.dart';
import 'playground_details_screen.dart';

class PlaygroundsScreen extends StatelessWidget {
  const PlaygroundsScreen({super.key, required this.store});

  final SafetyStore store;

  Future<void> _openDetailsForm(
    BuildContext context, {
    PlaygroundSite? existing,
  }) async {
    final saved = await Navigator.push<PlaygroundSite>(
      context,
      MaterialPageRoute<PlaygroundSite>(
        builder: (_) => PlaygroundDetailsScreen(
          store: store,
          existing: existing,
        ),
      ),
    );
    if (saved != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? 'Added "${saved.name}".'
                : 'Updated "${saved.name}".',
          ),
        ),
      );
    }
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
            onPressed: () => _openDetailsForm(context),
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
                      onAction: () => _openDetailsForm(context),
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
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => _openDetailsForm(context, existing: site),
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
                                                  color: scheme.primary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        if (site.address.isNotEmpty)
                                          Text(
                                            site.address,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    onSelected: (value) {
                                      if (value == 'edit') {
                                        _openDetailsForm(
                                          context,
                                          existing: site,
                                        );
                                      } else if (value == 'delete') {
                                        store.deletePlayground(site.id);
                                      }
                                    },
                                    itemBuilder: (_) => const [
                                      PopupMenuItem(
                                        value: 'edit',
                                        child: Text('Edit details'),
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
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today_outlined,
                                    size: 13,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(
                                      site.inspectionDate != null
                                          ? 'Inspection date: ${SafetyFormatters.shortDate(site.inspectionDate!)}'
                                          : (latest == null
                                                ? 'No inspection date set'
                                                : 'Last checked ${SafetyFormatters.shortDate(latest.timestamp)} · Score ${latest.scorePercent}%'),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: scheme.primary,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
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
