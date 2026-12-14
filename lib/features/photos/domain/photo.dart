import 'package:freezed_annotation/freezed_annotation.dart';

part 'photo.freezed.dart';
part 'photo.g.dart';

/// Matches `public.photo_status`. Photos show to others as soon as they're uploaded; a rejected one is hidden.
enum PhotoStatus { pending, approved, rejected }

/// One of my photos (a row of `public.photos`). [position] 1 is the main photo.
@freezed
abstract class Photo with _$Photo {
  const factory Photo({required String id, required String path, required int position, required PhotoStatus status}) =
      _Photo;

  factory Photo.fromJson(Map<String, Object?> json) => _$PhotoFromJson(json);
}

/// Most photos a person can have (`public.photos` position check).
const maxPhotos = 3;
