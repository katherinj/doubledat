import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';

part 'photo_picker.g.dart';

enum PhotoPickSource { camera, library }

/// Picks a photo and prepares it for upload (DD-TDD-001 section 9, step 1): at most 1,600 px on its long side,
/// saved as JPEG, with EXIF (GPS, device) stripped. Returns null if the person cancels.
abstract interface class PhotoPicker {
  Future<Uint8List?> pick(PhotoPickSource source);
}

/// Longest side of an uploaded photo.
const maxPhotoSide = 1600;

class SystemPhotoPicker implements PhotoPicker {
  final _picker = ImagePicker();

  @override
  Future<Uint8List?> pick(PhotoPickSource source) async {
    final XFile? file;
    try {
      file = await _picker.pickImage(
        source: switch (source) {
          PhotoPickSource.camera => ImageSource.camera,
          PhotoPickSource.library => ImageSource.gallery,
        },
        maxWidth: maxPhotoSide.toDouble(),
        maxHeight: maxPhotoSide.toDouble(),
        requestFullMetadata: false,
      );
    } on PlatformException catch (e) {
      throw e.code.contains('access_denied') ? const PhotoFailure(PhotoProblem.accessDenied) : const UnknownFailure();
    }
    if (file == null) return null;

    // Re-encoding drops EXIF (keepExif is false), turns HEIC into JPEG and applies the camera's rotation.
    final jpeg = await FlutterImageCompress.compressWithFile(
      file.path,
      minWidth: maxPhotoSide,
      minHeight: maxPhotoSide,
      quality: 85,
    );
    if (jpeg == null) throw const PhotoFailure(PhotoProblem.invalid);
    return jpeg;
  }
}

@Riverpod(keepAlive: true)
PhotoPicker photoPicker(Ref ref) => SystemPhotoPicker();
