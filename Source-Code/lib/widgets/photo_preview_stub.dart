import 'package:material_ui/material_ui.dart';

Future<String> persistPhotoFile(String sourcePath) async => sourcePath;

Widget buildPlatformPhoto(String path, {BoxFit fit = BoxFit.cover}) {
  return Image.network(
    path,
    fit: fit,
    errorBuilder: (context, error, stackTrace) {
      final scheme = Theme.of(context).colorScheme;
      return Container(
        color: scheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: Icon(
          Icons.image_outlined,
          color: scheme.onSurfaceVariant,
        ),
      );
    },
  );
}
