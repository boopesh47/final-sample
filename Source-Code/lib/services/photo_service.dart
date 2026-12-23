import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Result of picking a barrier photograph on Android or Chrome Web.
class PhotoResult {
  const PhotoResult({required this.bytes, required this.name});

  final Uint8List bytes;
  final String name;
}

/// Web- and Android-safe photo picking wrapper with graceful failure handling.
class PhotoService {
  PhotoService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<PhotoResult?> pickFromGallery() =>
      _pick(ImageSource.gallery, 'Could not open photo gallery.');

  Future<PhotoResult?> pickFromCamera() =>
      _pick(ImageSource.camera, 'Camera unavailable; use Choose photo instead.');

  Future<PhotoResult?> _pick(ImageSource source, String fallbackMessage) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1400,
        imageQuality: 80,
      );
      if (file == null) return null;
      final bytes = await file.readAsBytes();
      return PhotoResult(bytes: bytes, name: file.name);
    } catch (_) {
      // On Chrome Web the camera source can be unavailable or denied.
      return null;
    }
  }
}
