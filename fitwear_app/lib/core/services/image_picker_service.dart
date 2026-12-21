import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

enum ImageSourceKind { camera, gallery }

/// Picks a photo, already downscaled on the device. Wraps image_picker.
abstract interface class ImagePickerService {
  /// Path of the picked file, or null if the member cancelled.
  Future<String?> pick(ImageSourceKind source, {double maxSize = 1600, int quality = 85});
}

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
}
