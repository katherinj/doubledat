import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_messages.dart';
import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/photo.dart';
import '../my_photos_controller.dart';
import 'person_photo.dart';
import 'photo_slot_parts.dart';

/// My six photo slots: the main photo, five more, and a + for the next free slot.
/// Tapping a photo offers "Make main photo" and "Remove"; tapping + offers camera or library.
class MyPhotoSlots extends ConsumerWidget {
  const MyPhotoSlots({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(myPhotosControllerProvider);

    return switch (state) {
      AsyncData(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PhotoSlotRows(
            children: [
              for (var i = 0; i < maxPhotos; i++)
                if (i < value.photos.length)
                  FilledPhotoSlot(
                    position: i + 1,
                    image: PersonPhoto(path: value.photos[i].path, fallback: const SizedBox.shrink()),
                    // Only a rejected photo is marked: it is hidden from everyone else.
                    status: value.photos[i].status == PhotoStatus.rejected ? l10n.photosRejected : null,
                    onTap: () => _photoMenu(context, ref, value.photos[i]),
                  )
                else if (i == value.photos.length)
                  value.uploading ? const BusyPhotoSlot() : AddPhotoSlot(onTap: () => _addMenu(context, ref))
                else
                  const EmptyPhotoSlot(),
            ],
          ),
          const SizedBox(height: DdSpace.s2),
          Text(
            value.photos.isEmpty ? l10n.photosEmptyHint : l10n.photosMainHint,
            style: DdText.caption.copyWith(color: DdColors.inkMuted),
          ),
          if (value.failure case final failure?) ...[
            const SizedBox(height: DdSpace.s2),
            Text(failureMessage(l10n, failure), style: DdText.caption.copyWith(color: DdColors.danger)),
          ],
        ],
      ),
      AsyncError(error: final Failure error) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(failureMessage(l10n, error), style: DdText.caption.copyWith(color: DdColors.danger)),
          TextButton(onPressed: () => ref.invalidate(myPhotosControllerProvider), child: Text(l10n.photosRetry)),
        ],
      ),
      AsyncError() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.errorUnknown, style: DdText.caption.copyWith(color: DdColors.danger)),
          TextButton(onPressed: () => ref.invalidate(myPhotosControllerProvider), child: Text(l10n.photosRetry)),
        ],
      ),
      _ => const PhotoSlotRows(
        children: [
          BusyPhotoSlot(),
          EmptyPhotoSlot(),
          EmptyPhotoSlot(),
          EmptyPhotoSlot(),
          EmptyPhotoSlot(),
          EmptyPhotoSlot(),
        ],
      ),
    };
  }

  Future<void> _addMenu(BuildContext context, WidgetRef ref) async {
    final source = await askPhotoSource(context);
    if (source == null) return;
    await ref.read(myPhotosControllerProvider.notifier).add(source);
  }

  Future<void> _photoMenu(BuildContext context, WidgetRef ref, Photo photo) async {
    final controller = ref.read(myPhotosControllerProvider.notifier);
    final choice = await askPhotoAction(context, isMain: photo.position == 1);
    switch (choice) {
      case PhotoSlotAction.makeMain:
        await controller.makeMain(photo);
      case PhotoSlotAction.remove:
        await controller.remove(photo);
      case null:
        break;
    }
  }
}
