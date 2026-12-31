import 'dart:io';

import 'package:image_picker/image_picker.dart';

class MediaValidationException implements Exception {
  const MediaValidationException(this.message);
  final String message;

  @override
  String toString() => message;
}

class MediaStorageService {
  MediaStorageService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  static const int maxPhotos = 5;
  static const int maxFileSizeBytes = 5 * 1024 * 1024; // 5 MB
  static const double _maxDimension = 1280;
  static const int _compressionQuality = 78;

  /// Picks a single compressed photo from the device camera.
  Future<File?> pickFromCamera() async {
    final picked = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: _maxDimension,
      maxHeight: _maxDimension,
      imageQuality: _compressionQuality,
    );
    if (picked == null) return null;
    final file = File(picked.path);
    await _validateFileSize(file);
    return file;
  }

  /// Picks multiple compressed photos from the device gallery.
  Future<List<File>> pickMultipleFromGallery({required int remainingSlots}) async {
    if (remainingSlots <= 0) {
      throw const MediaValidationException('Maximum of $maxPhotos photos allowed per report.');
    }
    final pickedList = await _picker.pickMultiImage(
      maxWidth: _maxDimension,
      maxHeight: _maxDimension,
      imageQuality: _compressionQuality,
    );
    final accepted = <File>[];
    for (final item in pickedList.take(remainingSlots)) {
      final file = File(item.path);
      await _validateFileSize(file);
      accepted.add(file);
    }
    return accepted;
  }

  Future<void> _validateFileSize(File file) async {
    final length = await file.length();
    if (length > maxFileSizeBytes) {
      throw const MediaValidationException('Each photo must be 5 MB or smaller.');
    }
  }

  /// Uploads photos to the configured storage backend (returns local paths until cloud storage is wired).
  Future<List<String>> uploadPhotos(List<File> files, {required String reportId}) async {
    return files.map((f) => f.path).toList();
  }
}
