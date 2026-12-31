import 'photo_storage_stub.dart'
    if (dart.library.io) 'photo_storage_io.dart';

abstract final class PhotoStorageService {
  static Future<String> persist(String sourcePath) =>
      persistPhotoFile(sourcePath);
}
