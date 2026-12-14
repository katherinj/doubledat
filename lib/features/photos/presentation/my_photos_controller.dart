import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../auth/data/auth_repository.dart';
import '../data/photo_picker.dart';
import '../data/photos_repository.dart';
import '../domain/photo.dart';
import 'photo_providers.dart';

part 'my_photos_controller.freezed.dart';
part 'my_photos_controller.g.dart';

@freezed
abstract class MyPhotosState with _$MyPhotosState {
  const factory MyPhotosState({
    @Default(<Photo>[]) List<Photo> photos,

    /// A new photo is being prepared or uploaded into the next free slot.
    @Default(false) bool uploading,
    Failure? failure,
  }) = _MyPhotosState;
}

/// My three photo slots (D02): add, remove and choose the main photo.
@riverpod
class MyPhotosController extends _$MyPhotosController {
  @override
  Future<MyPhotosState> build() async => MyPhotosState(photos: await ref.watch(photosRepositoryProvider).myPhotos());

  PhotosRepository get _repository => ref.read(photosRepositoryProvider);

  Future<void> add(PhotoPickSource source) => _change(() async {
    final jpeg = await ref.read(photoPickerProvider).pick(source);
    if (jpeg == null) return;
    _set((s) => s.copyWith(uploading: true));
    await _repository.addPhoto(jpeg);
  });

  Future<void> remove(Photo photo) => _change(() => _repository.removePhoto(photo));

  Future<void> makeMain(Photo photo) => _change(() {
    final others = [
      for (final p in state.value?.photos ?? const <Photo>[])
        if (p.id != photo.id) p.id,
    ];
    return _repository.reorder([photo.id, ...others]);
  });

  void _set(MyPhotosState Function(MyPhotosState) update) {
    final current = state.value;
    if (current != null) state = AsyncData(update(current));
  }

  /// Runs [change], then reloads my photos; a refusal is shown under the slots.
  Future<void> _change(Future<void> Function() change) async {
    if (state.value?.uploading ?? true) return;
    _set((s) => s.copyWith(failure: null));
    try {
      await change();
      final photos = await _repository.myPhotos();
      if (!ref.mounted) return;
      state = AsyncData(MyPhotosState(photos: photos));
    } on Failure catch (failure) {
      if (!ref.mounted) return;
      _set((s) => s.copyWith(uploading: false, failure: failure));
    }
    // My own avatars elsewhere show my main photo.
    final myId = ref.mounted ? ref.read(authRepositoryProvider).currentUserId : null;
    if (myId != null) ref.invalidate(mainPhotoPathProvider(myId));
  }
}
