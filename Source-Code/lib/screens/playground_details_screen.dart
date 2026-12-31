import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/safety_catalog.dart';
import '../services/safety_store.dart';
import '../utils/formatters.dart';

class PlaygroundDetailsScreen extends StatefulWidget {
  const PlaygroundDetailsScreen({
    super.key,
    required this.store,
    this.existing,
  });

  final SafetyStore store;
  final PlaygroundSite? existing;

  @override
  State<PlaygroundDetailsScreen> createState() =>
      _PlaygroundDetailsScreenState();
}

class _PlaygroundDetailsScreenState extends State<PlaygroundDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late final TextEditingController _addressController;
  late final TextEditingController _notesController;
  late DateTime _inspectionDate;
  late String _ageGroup;
  late String _surfaceType;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _locationController = TextEditingController(text: existing?.location ?? '');
    _addressController = TextEditingController(text: existing?.address ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _inspectionDate = existing?.inspectionDate ?? DateTime.now();
    _ageGroup = (existing != null &&
            SafetyCatalog.ageGroups.contains(existing.ageGroup))
        ? existing.ageGroup
        : SafetyCatalog.ageGroups.last;
    _surfaceType = (existing != null &&
            SafetyCatalog.surfaceTypes.contains(existing.surfaceType))
        ? existing.surfaceType
        : SafetyCatalog.surfaceTypes.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickInspectionDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _inspectionDate,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      helpText: 'Select inspection date',
    );
    if (picked != null) {
      setState(() => _inspectionDate = picked);
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final PlaygroundSite result;
    if (_isEditing) {
      result = widget.existing!.copyWith(
        name: _nameController.text.trim(),
        location: _locationController.text.trim(),
        address: _addressController.text.trim(),
        inspectionDate: _inspectionDate,
        ageGroup: _ageGroup,
        surfaceType: _surfaceType,
        notes: _notesController.text.trim(),
      );
      widget.store.updatePlayground(result);
    } else {
      result = widget.store.addPlayground(
        name: _nameController.text,
        location: _locationController.text,
        address: _addressController.text,
        inspectionDate: _inspectionDate,
        ageGroup: _ageGroup,
        surfaceType: _surfaceType,
        notes: _notesController.text,
      );
    }

    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Playground Details' : 'Playground Details'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
            children: [
              Text(
                'Enter the playground information and scheduled or completed inspection date.',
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
                        'Site Information',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Playground name',
                          hintText: 'e.g., Riverside Park Playground',
                          prefixIcon: Icon(Icons.park_outlined),
                        ),
                        validator: (value) {
                          if ((value?.trim() ?? '').isEmpty) {
                            return 'Please enter the playground name.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _locationController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Location',
                          hintText: 'e.g., North District / East Entrance',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                        validator: (value) {
                          if ((value?.trim() ?? '').isEmpty) {
                            return 'Please enter the playground location.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _addressController,
                        textCapitalization: TextCapitalization.words,
                        minLines: 2,
                        maxLines: 3,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Address',
                          hintText: 'e.g., 245 Pine Street, Springfield',
                          prefixIcon: Icon(Icons.home_work_outlined),
                          alignLabelWithHint: true,
                        ),
                        validator: (value) {
                          if ((value?.trim() ?? '').isEmpty) {
                            return 'Please enter the street address.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      InkWell(
                        onTap: _pickInspectionDate,
                        borderRadius: BorderRadius.circular(16),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Inspection date',
                            prefixIcon: Icon(Icons.calendar_today_outlined),
                            suffixIcon: Icon(Icons.edit_calendar_outlined),
                          ),
                          child: Text(
                            SafetyFormatters.shortDate(_inspectionDate),
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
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
                        'Additional Details (Optional)',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _ageGroup,
                        decoration: const InputDecoration(
                          labelText: 'Age group',
                          prefixIcon: Icon(Icons.groups_outlined),
                        ),
                        items: SafetyCatalog.ageGroups
                            .map(
                              (g) => DropdownMenuItem(value: g, child: Text(g)),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) setState(() => _ageGroup = value);
                        },
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _surfaceType,
                        decoration: const InputDecoration(
                          labelText: 'Surfacing material',
                          prefixIcon: Icon(Icons.layers_outlined),
                        ),
                        items: SafetyCatalog.surfaceTypes
                            .map(
                              (s) => DropdownMenuItem(value: s, child: Text(s)),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _surfaceType = value);
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _notesController,
                        minLines: 2,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Notes',
                          hintText: 'Gate access, shade notes, contact info...',
                          alignLabelWithHint: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_outlined),
                label: Text(
                  _isEditing
                      ? 'Save Playground Details'
                      : 'Add Playground Details',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
