import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../services/photo_storage_service.dart';
import 'photo_preview_stub.dart'
    if (dart.library.io) 'photo_preview_io.dart';

class PhotoEvidencePreview extends StatelessWidget {
  const PhotoEvidencePreview({
    super.key,
    required this.path,
    this.width = 64,
    this.height = 64,
    this.borderRadius = 12,
  });

  final String path;
  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width,
        height: height,
        child: buildPlatformPhoto(path),
      ),
    );
  }
}

class PhotoAttachmentControl extends StatelessWidget {
  const PhotoAttachmentControl({
    super.key,
    required this.photoPath,
    required this.onPhotoSelected,
    this.label = 'Add photo evidence',
  });

  final String? photoPath;
  final ValueChanged<String?> onPhotoSelected;
  final String label;

  Future<void> _pick(BuildContext context, ImageSource source) async {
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
      onPhotoSelected(savedPath);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not access camera or gallery on this device.'),
          ),
        );
      }
    }
  }

  Future<void> _showSourceChooser(BuildContext context) async {
    if (kIsWeb) {
      await _pick(context, ImageSource.gallery);
      return;
    }
    final choice = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              subtitle: const Text('Capture equipment issue with camera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              subtitle: const Text('Attach an existing photo'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (choice != null && context.mounted) {
      await _pick(context, choice);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (photoPath == null) {
      return OutlinedButton.icon(
        onPressed: () => _showSourceChooser(context),
        icon: const Icon(Icons.add_a_photo_outlined, size: 18),
        label: Text(label),
      );
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          PhotoEvidencePreview(path: photoPath!, width: 52, height: 52),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Photo attached',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Stored locally on device',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Replace photo',
            onPressed: () => _showSourceChooser(context),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Remove photo',
            onPressed: () => onPhotoSelected(null),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}
