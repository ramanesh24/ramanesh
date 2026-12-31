import 'dart:io';

import 'package:material_ui/material_ui.dart';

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
