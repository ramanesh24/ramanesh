import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/safety_store.dart';
import '../widgets/photo_attachment_tile.dart';

class DamageDescriptionScreen extends StatefulWidget {
  const DamageDescriptionScreen({
    super.key,
    required this.store,
    this.initialPlayground,
    this.initialCategory,
  });

  final SafetyStore store;
  final PlaygroundSite? initialPlayground;
  final EquipmentCategory? initialCategory;

  @override
  State<DamageDescriptionScreen> createState() =>
      _DamageDescriptionScreenState();
}

class _DamageDescriptionScreenState extends State<DamageDescriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _equipmentNameController = TextEditingController();
  final _damageDetailsController = TextEditingController();
  final _observationsController = TextEditingController();

  late PlaygroundSite _selectedSite;
  late EquipmentCategory _category;
  SafetySeverity _severity = SafetySeverity.high;
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    _selectedSite = widget.initialPlayground ?? widget.store.playgrounds.first;
    _category = widget.initialCategory ?? EquipmentCategory.swings;
  }

  @override
  void dispose() {
    _equipmentNameController.dispose();
    _damageDetailsController.dispose();
    _observationsController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final equipmentName = _equipmentNameController.text.trim();
    final details = _damageDetailsController.text.trim();
    final observations = _observationsController.text.trim();

    final created = widget.store.addHazard(
      playground: _selectedSite,
      category: _category,
      equipmentName: equipmentName,
      title: equipmentName,
      description: details,
      safetyObservations: observations,
      severity: _severity,
      photoPath: _photoPath,
    );

    Navigator.pop(context, created);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sites = widget.store.playgrounds;

    return Scaffold(
      appBar: AppBar(title: const Text('Damage Description')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
            children: [
              Text(
                'Record equipment name, exact damage details, and any additional safety observations for maintenance.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Equipment Information',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedSite.id,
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
                          if (value == null) return;
                          setState(() {
                            _selectedSite = sites.firstWhere(
                              (s) => s.id == value,
                            );
                          });
                        },
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<EquipmentCategory>(
                        initialValue: _category,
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
                            setState(() => _category = value);
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _equipmentNameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Equipment name',
                          hintText: 'e.g., West Bay Toddler Swing',
                          prefixIcon: Icon(Icons.construction_outlined),
                        ),
                        validator: (value) {
                          if ((value?.trim() ?? '').isEmpty) {
                            return 'Please enter the equipment name.';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Damage & Observations',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _damageDetailsController,
                        textCapitalization: TextCapitalization.sentences,
                        minLines: 3,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          labelText: 'Damage details',
                          hintText:
                              'Describe cracks, rust, sharp edges, loose bolts, or broken parts...',
                          alignLabelWithHint: true,
                        ),
                        validator: (value) {
                          if ((value?.trim() ?? '').isEmpty) {
                            return 'Please describe the damage.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _observationsController,
                        textCapitalization: TextCapitalization.sentences,
                        minLines: 2,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Additional safety observations',
                          hintText:
                              'Area cordoned off? Surrounding surfacing wet or worn? Nearby hazards?',
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Risk severity',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: SafetySeverity.values.map((sev) {
                          return ChoiceChip(
                            label: Text(sev.label),
                            selected: _severity == sev,
                            visualDensity: VisualDensity.compact,
                            onSelected: (_) => setState(() => _severity = sev),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      PhotoAttachmentControl(
                        label: 'Damage photo (Camera or Gallery)',
                        photoPath: _photoPath,
                        onPhotoSelected: (path) =>
                            setState(() => _photoPath = path),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save Damage Report'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
