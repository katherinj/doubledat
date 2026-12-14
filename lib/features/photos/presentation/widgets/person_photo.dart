import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../photo_providers.dart';

/// The photo at [path], filling its box. Shows [fallback] while it loads, when there is no photo, and when the
/// photo can't be loaded, so a missing photo never leaves a hole. Decorative: the screen names the person.
class PersonPhoto extends ConsumerWidget {
  const PersonPhoto({super.key, required this.path, required this.fallback});

  final String? path;
  final Widget fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photoPath = path;
    if (photoPath == null) return fallback;
    final url = ref.watch(photoUrlProvider(photoPath)).value;
    if (url == null) return fallback;
    return Image(
      image: ref.watch(photoImageProvider)(url),
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      frameBuilder: (_, child, frame, loadedAtOnce) => frame == null && !loadedAtOnce ? fallback : child,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

/// [PersonPhoto] for a person by id: their main approved photo, if I may see it.
class PersonPhotoById extends ConsumerWidget {
  const PersonPhotoById({super.key, required this.userId, required this.fallback});

  final String userId;
  final Widget fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      PersonPhoto(path: ref.watch(mainPhotoPathProvider(userId)).value, fallback: fallback);
}
