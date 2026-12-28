import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/failure_messages.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_sticker.dart';
import '../../../../core/widgets/sticker/dd_sticker_step.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../photos/domain/photo.dart';
import '../../../photos/presentation/widgets/photo_slot_parts.dart';
import '../setup_photos_controller.dart';

/// The six photo slots during setup, three across. Hold and drag a photo to move it; tap it for "Make main photo"
/// and "Remove". The photos stay on the phone until the profile is saved.
class SetupPhotoSlots extends ConsumerWidget {
  const SetupPhotoSlots({super.key});

  static const _columns = 3;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final source = await askPhotoSource(context);
    if (source != null) await ref.read(setupPhotosControllerProvider.notifier).add(source);
  }

  Future<void> _menu(BuildContext context, WidgetRef ref, int index) async {
    final controller = ref.read(setupPhotosControllerProvider.notifier);
    switch (await askPhotoAction(context, isMain: index == 0)) {
      case PhotoSlotAction.makeMain:
        controller.move(index, 0);
      case PhotoSlotAction.remove:
        controller.remove(index);
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(setupPhotosControllerProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - DdSpace.s3 * (_columns - 1)) / _columns;
            final size = Size(width, width / DdSticker.photoRatio);
            return Wrap(
              spacing: DdSpace.s3,
              runSpacing: DdSpace.s3,
              children: [
                for (var i = 0; i < maxPhotos; i++)
                  SizedBox.fromSize(
                    size: size,
                    child: i < state.photos.length
                        ? _FilledSlot(
                            index: i,
                            size: size,
                            jpeg: state.photos[i],
                            onTap: () => _menu(context, ref, i),
                            onDrop: (from) => ref.read(setupPhotosControllerProvider.notifier).move(from, i),
                          )
                        : _EmptySlot(
                            busy: state.preparing && i == state.photos.length,
                            // One + for screen readers; any empty slot works by touch.
                            next: i == state.photos.length,
                            onTap: () => _add(context, ref),
                          ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: DdSpace.s4),
        if (state.failure case final failure?) DdStickerError(failureMessage(l10n, failure)),
        Text(l10n.setupPhotosDrag, style: DdSticker.note),
      ],
    );
  }
}

BoxDecoration _slotBox() => DdSticker.box(radius: DdSticker.fieldRadius, shadow: DdSticker.smallShadowOffset);

class _FilledSlot extends StatelessWidget {
  const _FilledSlot({
    required this.index,
    required this.size,
    required this.jpeg,
    required this.onTap,
    required this.onDrop,
  });

  final int index;
  final Size size;
  final Uint8List jpeg;
  final VoidCallback onTap;
  final ValueChanged<int> onDrop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final photo = _photo(l10n);
    return Semantics(
      button: true,
      label: index == 0 ? l10n.photosMain : l10n.photosNumber(index + 1),
      excludeSemantics: true,
      onTap: onTap,
      child: DragTarget<int>(
        onWillAcceptWithDetails: (details) => details.data != index,
        onAcceptWithDetails: (details) => onDrop(details.data),
        builder: (context, incoming, _) => LongPressDraggable<int>(
          data: index,
          feedback: SizedBox.fromSize(size: size, child: photo),
          childWhenDragging: Container(decoration: _slotBox()),
          child: GestureDetector(
            onTap: onTap,
            child: Opacity(opacity: incoming.isEmpty ? 1 : 0.6, child: photo),
          ),
        ),
      ),
    );
  }

  Widget _photo(AppLocalizations l10n) => Container(
    decoration: _slotBox(),
    clipBehavior: Clip.antiAlias,
    child: Stack(
      fit: StackFit.expand,
      children: [
        Image.memory(
          jpeg,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
        if (index == 0)
          Align(
            alignment: Alignment.bottomLeft,
            child: Container(
              margin: const EdgeInsets.all(DdSpace.s2),
              padding: const EdgeInsets.symmetric(horizontal: DdSpace.s2),
              decoration: DdSticker.box(
                color: DdSticker.selected,
                radius: DdRadius.pill,
                border: DdSticker.thinBorder,
                shadow: Offset.zero,
              ),
              child: Text(l10n.setupPhotosMainTag, style: DdSticker.chip),
            ),
          ),
      ],
    ),
  );
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot({required this.busy, required this.next, required this.onTap});

  final bool busy;
  final bool next;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ExcludeSemantics(
      excluding: !next,
      child: Semantics(
        button: !busy,
        label: busy ? l10n.photosUploading : l10n.photosAdd,
        excludeSemantics: true,
        onTap: busy ? null : onTap,
        child: GestureDetector(
          onTap: busy ? null : onTap,
          child: Container(
            decoration: _slotBox(),
            alignment: Alignment.center,
            child: busy
                ? const SizedBox.square(
                    dimension: DdSticker.mark,
                    child: CircularProgressIndicator(strokeWidth: DdSticker.borderWidth, color: DdSticker.pink),
                  )
                : Container(
                    width: DdSticker.plus,
                    height: DdSticker.plus,
                    decoration: DdSticker.box(
                      color: DdSticker.pink,
                      radius: DdRadius.pill,
                      border: DdSticker.thinBorder,
                      shadow: Offset.zero,
                    ),
                    child: const Icon(Icons.add, color: DdSticker.onBlue),
                  ),
          ),
        ),
      ),
    );
  }
}
