import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/error_reporter.dart';
import '../domain/photo.dart';

part 'photos_repository.g.dart';

/// Profile photos (DD-TDD-001 section 9). Files go to the private `photos` bucket under `<my id>/<uuid>.jpg`;
/// the rows in `public.photos` decide who may read them.
abstract interface class PhotosRepository {
  /// My photos in order, whatever their review status.
  Future<List<Photo>> myPhotos();

  /// Uploads a JPEG prepared by [PhotoPicker] and adds it as my next photo, visible straight away.
  Future<void> addPhoto(Uint8List jpeg);

  /// Removes one of my photos and deletes its file.
  Future<void> removePhoto(Photo photo);

  /// Puts my photos in this order; the first is my main photo.
  Future<void> reorder(List<String> photoIds);

  /// The path of [userId]'s main photo (the first not rejected), or null if I may not see one or they have none.
  Future<String?> mainPhotoPath(String userId);

  /// A link to the file at [path] that works for an hour.
  Future<String> signedUrl(String path);

  /// Deletes every file in my folder. Used just before my account is deleted.
  Future<void> deleteAllMyFiles();
}

/// How long a photo link works for: short, so a scraped link soon stops working (T-03).
const photoLinkLifetime = Duration(hours: 1);

class SupabasePhotosRepository implements PhotosRepository {
  SupabasePhotosRepository(this._client);

  final SupabaseClient _client;

  StorageFileApi get _bucket => _client.storage.from('photos');

  String get _myId {
    final id = _client.auth.currentUser?.id;
    if (id == null) throw const NotSignedInFailure();
    return id;
  }

  @override
  Future<List<Photo>> myPhotos() => _guard(() async {
    final rows = await _client
        .from('photos')
        .select('id, path, position, status')
        .eq('user_id', _myId)
        .order('position', ascending: true);
    return [for (final row in rows) Photo.fromJson(row)];
  });

  @override
  Future<void> addPhoto(Uint8List jpeg) => _guard(() async {
    final path = '$_myId/${_newUuid()}.jpg';
    await _bucket.uploadBinary(path, jpeg, fileOptions: const FileOptions(contentType: 'image/jpeg'));
    try {
      await _client.rpc<String>('add_photo', params: {'p_path': path});
    } on PostgrestException {
      // Don't leave an unused file behind.
      await _bucket.remove([path]).catchError((Object _) => <FileObject>[]);
      rethrow;
    }
  });

  @override
  Future<void> removePhoto(Photo photo) => _guard(() async {
    final path = await _client.rpc<String>('remove_photo', params: {'p_photo_id': photo.id});
    // The row is gone, so nobody else can read the file any more; deleting it is housekeeping.
    await _bucket.remove([path]).catchError((Object _) => <FileObject>[]);
  });

  @override
  Future<void> reorder(List<String> photoIds) =>
      _guard(() => _client.rpc<void>('reorder_photos', params: {'p_photo_ids': photoIds}));

  @override
  Future<String?> mainPhotoPath(String userId) => _guard(() async {
    final row = await _client
        .from('photos')
        .select('path')
        .eq('user_id', userId)
        .neq('status', 'rejected')
        .order('position', ascending: true)
        .limit(1)
        .maybeSingle();
    return switch (row) {
      {'path': final String path} => path,
      _ => null,
    };
  });

  @override
  Future<String> signedUrl(String path) => _guard(() => _bucket.createSignedUrl(path, photoLinkLifetime.inSeconds));

  @override
  Future<void> deleteAllMyFiles() => _guard(() async {
    final files = await _bucket.list(path: _myId);
    if (files.isEmpty) return;
    await _bucket.remove([for (final file in files) '$_myId/${file.name}']);
  });

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on Failure {
      rethrow;
    } on PostgrestException catch (e) {
      throw mapPhotoException(e);
    } on StorageException catch (e) {
      throw mapStorageException(e);
    } on SocketException {
      throw const NetworkFailure();
    } on AuthException {
      throw const NotSignedInFailure();
    }
  }
}

/// A random version 4 UUID for a new file name.
String _newUuid() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-'
      '${hex.substring(16, 20)}-${hex.substring(20)}';
}

/// Converts a photo RPC error into a typed failure. The messages are the guard messages raised in
/// supabase/migrations/20261217000000_photos.sql.
Failure mapPhotoException(PostgrestException e) => switch ((e.code, e.message)) {
  ('23514', _) => const PhotoFailure(PhotoProblem.tooMany),
  ('54000', _) => const PhotoFailure(PhotoProblem.dailyLimit),
  ('22023', _) => const PhotoFailure(PhotoProblem.invalid),
  ('42501', 'photo not found') => const PhotoFailure(PhotoProblem.notFound),
  ('42501', _) => const NotSignedInFailure(),
  _ => unexpected(e),
};

/// Storage refuses a file that is too big or not a JPEG/WebP with a 4xx; anything else is unexpected.
Failure mapStorageException(StorageException e) => switch (int.tryParse(e.statusCode ?? '')) {
  401 || 403 => const NotSignedInFailure(),
  final int code when code >= 400 && code < 500 => const PhotoFailure(PhotoProblem.invalid),
  _ => unexpected(e),
};

@Riverpod(keepAlive: true)
PhotosRepository photosRepository(Ref ref) => SupabasePhotosRepository(Supabase.instance.client);
