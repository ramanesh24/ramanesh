import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

Future<String> persistPhotoFile(String sourcePath) async {
  try {
    final file = File(sourcePath);
    if (!await file.exists()) return sourcePath;
    final dir = await getApplicationDocumentsDirectory();
    final photosDir = Directory('${dir.path}/playgroundlens_photos');
    if (!await photosDir.exists()) {
      await photosDir.create(recursive: true);
    }
    final ext = sourcePath.contains('.')
        ? sourcePath.substring(sourcePath.lastIndexOf('.'))
        : '.jpg';
    final destPath =
        '${photosDir.path}/photo_${DateTime.now().microsecondsSinceEpoch}$ext';
    await file.copy(destPath);
    return destPath;
  } catch (_) {
    return sourcePath;
  }
}

Widget buildPlatformPhoto(String path, {BoxFit fit = BoxFit.cover}) {
  final file = File(path);
  return Image.file(
    file,
    fit: fit,
    errorBuilder: (context, error, stackTrace) => _BrokenPhotoFallback(),
  );
}

class _BrokenPhotoFallback extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.broken_image_outlined,
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}
