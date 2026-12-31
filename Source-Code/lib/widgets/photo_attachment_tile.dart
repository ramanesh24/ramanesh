import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../services/photo_storage_service.dart';
import 'photo_preview_stub.dart'
    if (dart.library.io) 'photo_preview_io.dart';

Future<void> showFullScreenPhotoViewer(
  BuildContext context, {
  required String path,
  String title = 'Damage photo',
}) {
  return Navigator.push<void>(
    context,
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (viewerContext) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: Text(title, style: const TextStyle(color: Colors.white)),
        ),
        body: Center(
          child: InteractiveViewer(
            minScale: 1,
            maxScale: 4,
            child: buildPlatformPhoto(path, fit: BoxFit.contain),
          ),
        ),
      ),
    ),
  );
}

class PhotoEvidencePreview extends StatelessWidget {
  const PhotoEvidencePreview({
    super.key,
    required this.path,
    this.width = 64,
    this.height = 64,
    this.borderRadius = 12,
    this.enableFullScreen = true,
    this.viewerTitle = 'Damage photo',
  });

  final String path;
  final double width;
  final double height;
  final double borderRadius;
  final bool enableFullScreen;
  final String viewerTitle;

  @override
  Widget build(BuildContext context) {
    final preview = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width,
        height: height,
        child: buildPlatformPhoto(path),
      ),
    );
    if (!enableFullScreen) return preview;

    return GestureDetector(
      onTap: () => showFullScreenPhotoViewer(
        context,
        path: path,
        title: viewerTitle,
      ),
      child: preview,
    );
  }
}

class PhotoAttachmentControl extends StatelessWidget {
  const PhotoAttachmentControl({
    super.key,
    required this.photoPath,
    required this.onPhotoSelected,
    this.label = 'Damage photo',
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
          SnackBar(
            content: Text(
              source == ImageSource.camera
                  ? 'Camera is unavailable on this device. Try uploading from gallery.'
                  : 'Could not open gallery on this device.',
            ),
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
              subtitle: const Text('Capture damaged equipment with camera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Upload from gallery'),
              subtitle: const Text('Choose an existing equipment photo'),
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
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pick(context, ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined, size: 18),
                  label: const Text('Camera'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pick(context, ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: const Text('Gallery'),
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              PhotoEvidencePreview(
                path: photoPath!,
                width: 58,
                height: 58,
                viewerTitle: label,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Damage photo attached',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Tap thumbnail to zoom · Saved locally',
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
        ),
      ],
    );
  }
}
