import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

/// Where a cover photo comes from.
enum CoverPhotoSource {
  /// A new photo taken with the camera.
  camera,

  /// An existing photo from the photo library.
  gallery,
}

/// The user has refused the app access to the camera or the photo library.
class CoverPhotoAccessDeniedException implements Exception {
  /// Creates a [CoverPhotoAccessDeniedException].
  const CoverPhotoAccessDeniedException();
}

/// Taking or picking a photo failed for a reason other than refused access.
class CoverPhotoPickException implements Exception {
  /// Creates a [CoverPhotoPickException] caused by [cause].
  const CoverPhotoPickException(this.cause);

  /// The platform failure behind this exception.
  final Object cause;

  @override
  String toString() => 'CoverPhotoPickException: $cause';
}

/// {@template cover_photo_picker}
/// Takes or picks a cover photo, downscaled to at most 1600 px a side.
/// {@endtemplate}
class CoverPhotoPicker {
  /// {@macro cover_photo_picker}
  CoverPhotoPicker({ImagePicker? imagePicker})
    : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  /// Asks the user for a photo from [source] and returns the path of the
  /// downscaled copy, or null when the user cancels.
  ///
  /// Throws a [CoverPhotoAccessDeniedException] when access is refused, and a
  /// [CoverPhotoPickException] for any other platform failure.
  Future<String?> pick(CoverPhotoSource source) async {
    try {
      final file = await _imagePicker.pickImage(
        source: switch (source) {
          CoverPhotoSource.camera => ImageSource.camera,
          CoverPhotoSource.gallery => ImageSource.gallery,
        },
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      return file?.path;
    } on PlatformException catch (error) {
      if (error.code case 'camera_access_denied' || 'photo_access_denied') {
        throw const CoverPhotoAccessDeniedException();
      }
      throw CoverPhotoPickException(error);
    }
  }
}
