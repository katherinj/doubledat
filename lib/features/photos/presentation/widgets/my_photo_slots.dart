import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_messages.dart';
import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../core/widgets/dd_action_sheet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/photo_picker.dart';
import '../../domain/photo.dart';
import '../my_photos_controller.dart';
import 'person_photo.dart';

/// My three photo slots (D02 Your profile): the main photo, two more, and a + for the next free slot.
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
          _SlotRow(
            children: [
              for (var i = 0; i < maxPhotos; i++)
                if (i < value.photos.length)
                  _PhotoSlot(
                    photo: value.photos[i],
                    main: i == 0,
                    onTap: () => _photoMenu(context, ref, value.photos[i]),
                  )
                else if (i == value.photos.length)
                  value.uploading ? const _BusySlot() : _AddSlot(onTap: () => _addMenu(context, ref))
                else
                  const _EmptySlot(),
            ],
          ),
          const SizedBox(height: DdSpace.s2),
          Text(
            value.photos.isEmpty ? l10n.photosEmptyHint : l10n.photosReviewHint,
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
      _ => const _SlotRow(children: [_BusySlot(), _EmptySlot(), _EmptySlot()]),
    };
  }

  Future<void> _addMenu(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final source = await showDdActionSheet<PhotoPickSource>(context, [
      (
        value: PhotoPickSource.library,
        label: l10n.photosFromLibrary,
        icon: Icons.photo_library_outlined,
        danger: false,
      ),
      (value: PhotoPickSource.camera, label: l10n.photosTakePhoto, icon: Icons.photo_camera_outlined, danger: false),
    ]);
    if (source == null) return;
    await ref.read(myPhotosControllerProvider.notifier).add(source);
  }

  Future<void> _photoMenu(BuildContext context, WidgetRef ref, Photo photo) async {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(myPhotosControllerProvider.notifier);
    final choice = await showDdActionSheet<_PhotoAction>(context, [
      if (photo.position != 1)
        (value: _PhotoAction.makeMain, label: l10n.photosMakeMain, icon: Icons.star_outline, danger: false),
      (value: _PhotoAction.remove, label: l10n.photosRemove, icon: Icons.delete_outline, danger: true),
    ]);
    switch (choice) {
      case _PhotoAction.makeMain:
        await controller.makeMain(photo);
      case _PhotoAction.remove:
        await controller.remove(photo);
      case null:
        break;
    }
  }
}

enum _PhotoAction { makeMain, remove }

class _SlotRow extends StatelessWidget {
  const _SlotRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: DdSize.profilePhotoSlot,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const SizedBox(width: DdSpace.s2),
          Expanded(child: child),
        ],
      ],
    ),
  );
}

class _SlotBox extends StatelessWidget {
  const _SlotBox({required this.child, this.border = false});

  final Widget child;
  final bool border;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: border ? DdColors.surface : DdColors.photoSlotFill,
      borderRadius: BorderRadius.circular(DdRadius.md),
      border: border ? Border.all(color: DdColors.photoSlotBorder, width: 2) : null,
    ),
    child: ClipRRect(borderRadius: BorderRadius.circular(DdRadius.md), child: child),
  );
}

class _PhotoSlot extends StatelessWidget {
  const _PhotoSlot({required this.photo, required this.main, required this.onTap});

  final Photo photo;
  final bool main;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = switch (photo.status) {
      PhotoStatus.pending => l10n.photosPending,
      PhotoStatus.rejected => l10n.photosRejected,
      PhotoStatus.approved => null,
    };
    final name = main ? l10n.photosMain : l10n.photosNumber(photo.position);
    return Semantics(
      button: true,
      label: [name, ?status].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DdRadius.md),
        child: _SlotBox(
          child: Stack(
            fit: StackFit.expand,
            children: [
              PersonPhoto(path: photo.path, fallback: const SizedBox.shrink()),
              if (status != null)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: double.infinity,
                    color: DdColors.surface.withValues(alpha: 0.85),
                    padding: const EdgeInsets.symmetric(horizontal: DdSpace.s1, vertical: DdSpace.s1),
                    child: Text(
                      status,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: DdText.overline.copyWith(
                        color: photo.status == PhotoStatus.rejected ? DdColors.danger : DdColors.inkMuted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddSlot extends StatelessWidget {
  const _AddSlot({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: AppLocalizations.of(context).photosAdd,
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DdRadius.md),
      child: const _SlotBox(
        border: true,
        child: Center(
          child: Icon(Icons.add, color: DdColors.photoSlotIcon, size: DdSize.iconMedium),
        ),
      ),
    ),
  );
}

class _BusySlot extends StatelessWidget {
  const _BusySlot();

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).photosUploading,
    child: const _SlotBox(
      child: Center(
        child: SizedBox.square(
          dimension: DdSize.iconMedium,
          child: CircularProgressIndicator(strokeWidth: 2, color: DdColors.inkMuted),
        ),
      ),
    ),
  );
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot();

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(child: _SlotBox(child: SizedBox.shrink()));
}
