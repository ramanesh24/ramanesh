import 'dart:io';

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
