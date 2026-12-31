import 'package:material_ui/material_ui.dart';

import '../data/safety_catalog.dart';
import '../models/safety_models.dart';
import '../theme/app_theme.dart';

class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  // Surfacing depth calculator state
  SurfaceRequirement _selectedSurface = SafetyCatalog.surfaceRequirements.first;
  double _fallHeightFeet = 6.0;
  double _measuredDepthInches = 8.0;

  // Entrapment gap checker state
  double _gapInches = 4.5;

  // Search state
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.safetyColors;

    final surfaceResult = SafetyCatalog.evaluateSurfaceDepth(
      surface: _selectedSurface,
      fallHeightFeet: _fallHeightFeet,
      measuredInches: _measuredDepthInches,
    );
    final gapResult = SafetyCatalog.evaluateEntrapmentGap(_gapInches);

    final q = _query.trim().toLowerCase();
    final topics = SafetyCatalog.guideTopics.where((topic) {
      return q.isEmpty ||
          topic.title.toLowerCase().contains(q) ||
          topic.category.toLowerCase().contains(q) ||
          topic.summary.toLowerCase().contains(q);
    }).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
        children: [
          Text(
            'Safety Guide & Tools',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Field-ready checks based on common playground safety practices.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),

          // Tool 1: Surfacing Depth Checker
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.layers_outlined,
                          color: scheme.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Surfacing Depth Checker',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              'Verify cushion depth beneath falls',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedSurface.name,
                    decoration: const InputDecoration(
                      labelText: 'Surfacing material',
                    ),
                    items: SafetyCatalog.surfaceRequirements
                        .map(
                          (s) => DropdownMenuItem(
                            value: s.name,
                            child: Text(
                              s.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      final match = SafetyCatalog.surfaceRequirements
                          .firstWhere((s) => s.name == value);
                      setState(() => _selectedSurface = match);
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Equipment fall height',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        '${_fallHeightFeet.toStringAsFixed(1)} ft',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _fallHeightFeet,
                    min: 2,
                    max: 12,
                    divisions: 20,
                    label: '${_fallHeightFeet.toStringAsFixed(1)} ft',
                    onChanged: (v) => setState(() => _fallHeightFeet = v),
                  ),
                  if (_selectedSurface.isLooseFill) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Your measured depth',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          '${_measuredDepthInches.toStringAsFixed(1)} in',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _measuredDepthInches,
                      min: 1,
                      max: 16,
                      divisions: 30,
                      label: '${_measuredDepthInches.toStringAsFixed(1)} in',
                      onChanged: (v) =>
                          setState(() => _measuredDepthInches = v),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: surfaceResult.meetsStandard
                          ? palette.safeContainer
                          : palette.criticalContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          surfaceResult.meetsStandard
                              ? Icons.check_circle_rounded
                              : Icons.warning_rounded,
                          color: surfaceResult.meetsStandard
                              ? palette.safe
                              : palette.critical,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selectedSurface.isLooseFill
                                    ? (surfaceResult.meetsStandard
                                          ? 'Depth meets guideline (≥ ${surfaceResult.recommendedInches} in)'
                                          : 'Needs more surfacing (target ${surfaceResult.recommendedInches} in)')
                                    : 'Unitary surface — check drop-test spec',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: surfaceResult.meetsStandard
                                      ? palette.safe
                                      : palette.critical,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                surfaceResult.message,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: surfaceResult.meetsStandard
                                      ? palette.safe
                                      : palette.critical,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Tool 2: Entrapment Gap Checker
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: palette.mediumContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.straighten_rounded,
                          color: palette.medium,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Head Entrapment Gap Checker',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              'Flag openings between 3.5 in and 9.0 in',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Measured opening width',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        '${_gapInches.toStringAsFixed(1)} in (${(_gapInches * 2.54).toStringAsFixed(1)} cm)',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: gapResult.isHazard
                              ? palette.critical
                              : palette.safe,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _gapInches,
                    min: 1,
                    max: 14,
                    divisions: 26,
                    label: '${_gapInches.toStringAsFixed(1)} in',
                    onChanged: (v) => setState(() => _gapInches = v),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: gapResult.isHazard
                          ? palette.criticalContainer
                          : palette.safeContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          gapResult.isHazard
                              ? Icons.error_rounded
                              : Icons.verified_rounded,
                          color: gapResult.isHazard
                              ? palette.critical
                              : palette.safe,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                gapResult.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: gapResult.isHazard
                                      ? palette.critical
                                      : palette.safe,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                gapResult.message,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: gapResult.isHazard
                                      ? palette.critical
                                      : palette.safe,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),
          Text(
            'Reference topics',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Search safety guides...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          ...topics.map(
            (topic) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  shape: const Border(),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(topic.icon, color: scheme.primary, size: 20),
                  ),
                  title: Text(
                    topic.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${topic.category} · ${topic.keyMeasurement}',
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        topic.summary,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Why it matters: ${topic.whyItMatters}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                          height: 1.35,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...topic.checkSteps.map(
                      (step) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: palette.safe,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                step,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(height: 1.35),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Note: PlaygroundLens supports visual checks and awareness. For formal playground certification, consult a certified playground safety inspector (CPSI) and local regulations.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.35,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
