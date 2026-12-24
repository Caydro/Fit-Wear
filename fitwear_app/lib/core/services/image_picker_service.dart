import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

/// Take a new photo, or choose one from the phone.
enum ImageSourceKind { camera, gallery }

/// Picks a photo, already downscaled on the device. Wraps image_picker.
abstract interface class ImagePickerService {
  /// Path of the picked file, or null if the member cancelled.
  Future<String?> pick(ImageSourceKind source, {double maxSize = 1600, int quality = 85});

  /// Several photos from the gallery, downscaled to [maxSize] px on the device.
  Future<List<String>> pickMany({required int limit, double maxSize = 1600, int quality = 85});
}

/// The phone's own camera and photo picker; photos are made smaller on the way in.
@LazySingleton(as: ImagePickerService)
class ImagePickerPackageService implements ImagePickerService {
  final _picker = ImagePicker();

  @override
  Future<String?> pick(ImageSourceKind source, {double maxSize = 1600, int quality = 85}) async {
    final file = await _picker.pickImage(
      source: source == ImageSourceKind.camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: maxSize,
      maxHeight: maxSize,
      imageQuality: quality,
    );
    return file?.path;
  }

  @override
  Future<List<String>> pickMany({
    required int limit,
    double maxSize = 1600,
    int quality = 85,
  }) async {
    if (limit < 1) return const [];
    final files = await _picker.pickMultiImage(
      maxWidth: maxSize,
      maxHeight: maxSize,
      imageQuality: quality,
      limit: limit < 2 ? null : limit,
    );
    return files.take(limit).map((file) => file.path).toList();
  }
}
