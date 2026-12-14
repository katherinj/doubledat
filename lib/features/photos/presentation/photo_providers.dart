import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/photos_repository.dart';

part 'photo_providers.g.dart';

/// The path of [userId]'s main approved photo, or null.
@riverpod
Future<String?> mainPhotoPath(Ref ref, String userId) => ref.watch(photosRepositoryProvider).mainPhotoPath(userId);

/// A link to the photo at [path]. Kept while it still has a few minutes left, then fetched again.
@riverpod
Future<String> photoUrl(Ref ref, String path) async {
  final url = await ref.watch(photosRepositoryProvider).signedUrl(path);
  final link = ref.keepAlive();
  final refresh = Timer(photoLinkLifetime - const Duration(minutes: 5), link.close);
  ref.onDispose(refresh.cancel);
  return url;
}

/// Turns a link into an image. Tests swap in an in-memory image so nothing touches the network.
@Riverpod(keepAlive: true)
ImageProvider Function(String url) photoImage(Ref ref) => NetworkImage.new;
