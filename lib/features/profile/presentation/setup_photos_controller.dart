import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../photos/data/photo_picker.dart';
import '../../photos/domain/photo.dart';

part 'setup_photos_controller.freezed.dart';
part 'setup_photos_controller.g.dart';

@freezed
abstract class SetupPhotosState with _$SetupPhotosState {
  const factory SetupPhotosState({
    /// Prepared JPEGs (resized, EXIF stripped), main photo first.
    @Default(<Uint8List>[]) List<Uint8List> photos,

    /// A photo is being picked and prepared.
    @Default(false) bool preparing,
    Failure? failure,
  }) = _SetupPhotosState;
}

/// Photos chosen on D02 during profile setup. `add_photo` needs a saved profile, so they stay on the phone
/// until the profile is saved; then [ProfileSetupController] uploads them in order.
@riverpod
class SetupPhotosController extends _$SetupPhotosController {
  @override
  SetupPhotosState build() => const SetupPhotosState();

  Future<void> add(PhotoPickSource source) async {
    if (state.preparing || state.photos.length >= maxPhotos) return;
    state = state.copyWith(preparing: true, failure: null);
    try {
      final jpeg = await ref.read(photoPickerProvider).pick(source);
      if (!ref.mounted) return;
      state = state.copyWith(preparing: false, photos: [...state.photos, ?jpeg]);
    } on Failure catch (failure) {
      if (!ref.mounted) return;
      state = state.copyWith(preparing: false, failure: failure);
    }
  }

  void remove(int index) => state = state.copyWith(photos: [...state.photos]..removeAt(index), failure: null);

  /// Moves a photo to another place; the first place is the main photo.
  void move(int from, int to) {
    final photos = [...state.photos];
    photos.insert(to, photos.removeAt(from));
    state = state.copyWith(photos: photos, failure: null);
  }

  /// Called once the first photo has uploaded, so a retry uploads only the rest.
  void dropFirst() => state = state.copyWith(photos: state.photos.sublist(1));
}
