import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/photo_storage_service.dart';
import '../services/safety_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/photo_attachment_tile.dart';
import 'playground_details_screen.dart';

class RepairRequestScreen extends StatefulWidget {
  const RepairRequestScreen({
    super.key,
    required this.store,
    this.initialPlayground,
  });

  final SafetyStore store;
  final PlaygroundSite? initialPlayground;

  @override
  State<RepairRequestScreen> createState() => _RepairRequestScreenState();
}

class _RepairRequestScreenState extends State<RepairRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _equipmentNameController = TextEditingController();
  final _damageDescriptionController = TextEditingController();
  final _notesController = TextEditingController();

  PlaygroundSite? _selectedSite;
  EquipmentCategory _category = EquipmentCategory.swings;
  RepairPriority _priority = RepairPriority.high;
  final List<String> _uploadedPhotos = [];

  @override
  void initState() {
    super.initState();
    _selectedSite =
        widget.initialPlayground ??
        (widget.store.playgrounds.isNotEmpty
            ? widget.store.playgrounds.first
            : null);
  }

  @override
  void dispose() {
    _equipmentNameController.dispose();
    _damageDescriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _addPhoto(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 82,
      );
      if (picked == null) return;
      final savedPath = kIsWeb
          ? picked.path
          : await PhotoStorageService.persist(picked.path);
      if (mounted) {
        setState(() => _uploadedPhotos.add(savedPath));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              source == ImageSource.camera
                  ? 'Camera is unavailable on this device. Try Gallery.'
                  : 'Could not open photo gallery on this device.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _addPlaygroundSite() async {
    final created = await Navigator.push<PlaygroundSite>(
      context,
      MaterialPageRoute<PlaygroundSite>(
        builder: (_) => PlaygroundDetailsScreen(store: widget.store),
      ),
    );
    if (created != null && mounted) {
      setState(() => _selectedSite = created);
    }
  }

  void _submit() {
    final site = _selectedSite;
    if (site == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add or select a playground site.')),
      );
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final equipmentName = _equipmentNameController.text.trim();
    final description = _damageDescriptionController.text.trim();
    final primaryPhoto = _uploadedPhotos.isNotEmpty
        ? _uploadedPhotos.first
        : null;
    final extraPhotos = _uploadedPhotos.length > 1
        ? _uploadedPhotos.sublist(1)
        : const <String>[];

    final ticket = widget.store.addHazard(
      playground: site,
      category: _category,
      equipmentName: equipmentName,
      title: 'Repair Request: $equipmentName',
      description: description,
      safetyObservations: _notesController.text.trim(),
      severity: _priority.toSeverity,
      photoPath: primaryPhoto,
      extraPhotoPaths: extraPhotos,
    );

    Navigator.pop(context, ticket);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.safetyColors;
    final sites = widget.store.playgrounds;
    final site = _selectedSite;

    return Scaffold(
      appBar: AppBar(title: const Text('Repair Request')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
            children: [
              Text(
                'Submit a maintenance repair ticket with playground details, damaged equipment name, description, and photos.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),

              // 1. Playground details
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '1. Playground details',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _addPlaygroundSite,
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('New site'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (sites.isEmpty)
                        OutlinedButton.icon(
                          onPressed: _addPlaygroundSite,
                          icon: const Icon(Icons.add_location_alt_outlined),
                          label: const Text('Add playground details'),
                        )
                      else
                        DropdownButtonFormField<String>(
                          initialValue: site?.id,
                          decoration: const InputDecoration(
                            labelText: 'Playground name',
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
                      if (site != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: palette.subtleBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (site.location.isNotEmpty)
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      size: 15,
                                      color: scheme.primary,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        site.location,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: scheme.onSurface,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              if (site.address.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  site.address,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                              if (site.inspectionDate != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'Inspection date: ${SafetyFormatters.shortDate(site.inspectionDate!)}',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: scheme.primary),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 2. Equipment & damage description
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '2. Equipment & damage description',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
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
                          if (value != null) setState(() => _category = value);
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _equipmentNameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Equipment name',
                          hintText: 'e.g., East Bay Chain Swing',
                          prefixIcon: Icon(Icons.handyman_outlined),
                        ),
                        validator: (value) {
                          if ((value?.trim() ?? '').isEmpty) {
                            return 'Please enter the equipment name.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _damageDescriptionController,
                        textCapitalization: TextCapitalization.sentences,
                        minLines: 3,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          labelText: 'Damage description',
                          hintText:
                              'Describe what needs repair, exact location on the unit, and safety risk...',
                          alignLabelWithHint: true,
                        ),
                        validator: (value) {
                          if ((value?.trim() ?? '').isEmpty) {
                            return 'Please enter a damage description.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Repair priority',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: RepairPriority.values.map((priority) {
                          final selected = _priority == priority;
                          final (fg, bg) = switch (priority) {
                            RepairPriority.low => (
                              palette.safe,
                              palette.safeContainer,
                            ),
                            RepairPriority.medium => (
                              palette.medium,
                              palette.mediumContainer,
                            ),
                            RepairPriority.high => (
                              palette.high,
                              palette.highContainer,
                            ),
                            RepairPriority.urgent => (
                              palette.critical,
                              palette.criticalContainer,
                            ),
                          };
                          return ChoiceChip(
                            label: Text(priority.label),
                            selected: selected,
                            selectedColor: bg,
                            checkmarkColor: fg,
                            side: BorderSide(
                              color: selected ? fg : palette.subtleBorder,
                              width: selected ? 1.4 : 1,
                            ),
                            labelStyle: TextStyle(
                              color: selected ? fg : scheme.onSurface,
                              fontWeight: selected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                            ),
                            visualDensity: VisualDensity.compact,
                            onSelected: (_) =>
                                setState(() => _priority = priority),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_priority.label}: ${_priority.guidance}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: _priority == RepairPriority.urgent
                              ? palette.critical
                              : scheme.onSurfaceVariant,
                          fontWeight: _priority == RepairPriority.urgent
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _notesController,
                        textCapitalization: TextCapitalization.sentences,
                        minLines: 2,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Safety observations / notes (optional)',
                          hintText:
                              'e.g., Temporary warning tape placed around swing bay',
                          alignLabelWithHint: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 3. Uploaded photos
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '3. Uploaded photos',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          Text(
                            '${_uploadedPhotos.length} attached',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: scheme.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Capture new damage photos with the camera or upload from your gallery.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _addPhoto(ImageSource.camera),
                              icon: const Icon(
                                Icons.photo_camera_outlined,
                                size: 18,
                              ),
                              label: const Text('Camera'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _addPhoto(ImageSource.gallery),
                              icon: const Icon(
                                Icons.photo_library_outlined,
                                size: 18,
                              ),
                              label: const Text('Gallery'),
                            ),
                          ),
                        ],
                      ),
                      if (_uploadedPhotos.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: _uploadedPhotos.asMap().entries.map((
                            entry,
                          ) {
                            final idx = entry.key;
                            final path = entry.value;
                            return Stack(
                              clipBehavior: Clip.none,
                              children: [
                                PhotoEvidencePreview(
                                  path: path,
                                  width: 78,
                                  height: 78,
                                  viewerTitle: 'Repair photo ${idx + 1}',
                                ),
                                Positioned(
                                  top: -6,
                                  right: -6,
                                  child: Material(
                                    color: palette.critical,
                                    shape: const CircleBorder(),
                                    child: InkWell(
                                      customBorder: const CircleBorder(),
                                      onTap: () => setState(
                                        () => _uploadedPhotos.removeAt(idx),
                                      ),
                                      child: const Padding(
                                        padding: EdgeInsets.all(4),
                                        child: Icon(
                                          Icons.close_rounded,
                                          size: 14,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.send_rounded),
                label: const Text('Submit Repair Request'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
