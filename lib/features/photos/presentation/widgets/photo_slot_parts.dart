import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../core/widgets/dd_action_sheet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/photo_picker.dart';

/// The pieces of my photo slots on Me. The two menus are shared with the photos chosen during profile setup.

/// What a tap on a filled slot offers.
enum PhotoSlotAction { makeMain, remove }

/// Asks whether to take a photo or pick one from the library; null if the person closes the sheet.
Future<PhotoPickSource?> askPhotoSource(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showDdActionSheet<PhotoPickSource>(context, [
    (value: PhotoPickSource.library, label: l10n.photosFromLibrary, icon: Icons.photo_library_outlined, danger: false),
    (value: PhotoPickSource.camera, label: l10n.photosTakePhoto, icon: Icons.photo_camera_outlined, danger: false),
  ]);
}

/// Offers "Make main photo" (unless it already is) and "Remove" for a filled slot.
Future<PhotoSlotAction?> askPhotoAction(BuildContext context, {required bool isMain}) {
  final l10n = AppLocalizations.of(context);
  return showDdActionSheet<PhotoSlotAction>(context, [
    if (!isMain) (value: PhotoSlotAction.makeMain, label: l10n.photosMakeMain, icon: Icons.star_outline, danger: false),
    (value: PhotoSlotAction.remove, label: l10n.photosRemove, icon: Icons.delete_outline, danger: true),
  ]);
}

/// Slots in rows of three, 8 apart.
class PhotoSlotRows extends StatelessWidget {
  const PhotoSlotRows({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var start = 0; start < children.length; start += 3) ...[
        if (start > 0) const SizedBox(height: DdSpace.s2),
        SizedBox(
          height: DdSize.profilePhotoSlot,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, child) in children.skip(start).take(3).indexed) ...[
                if (i > 0) const SizedBox(width: DdSpace.s2),
                Expanded(child: child),
              ],
            ],
          ),
        ),
      ],
    ],
  );
}

/// The rounded slot: soft gray when empty or filled, white with a border for the + slot.
class PhotoSlotBox extends StatelessWidget {
  const PhotoSlotBox({super.key, required this.child, this.border = false});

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

/// A filled slot: [image], with [status] along the bottom when there is one. Read out as "Main photo" or
/// "Photo 2" plus the status.
class FilledPhotoSlot extends StatelessWidget {
  const FilledPhotoSlot({super.key, required this.position, required this.image, required this.onTap, this.status});

  /// 1 for the main photo.
  final int position;
  final Widget image;
  final VoidCallback onTap;
  final String? status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = position == 1 ? l10n.photosMain : l10n.photosNumber(position);
    return Semantics(
      button: true,
      label: [name, ?status].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DdRadius.md),
        child: PhotoSlotBox(
          child: Stack(
            fit: StackFit.expand,
            children: [
              image,
              if (status case final status?)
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
                      style: DdText.overline.copyWith(color: DdColors.danger),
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

/// The + slot for the next free place.
class AddPhotoSlot extends StatelessWidget {
  const AddPhotoSlot({super.key, required this.onTap});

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
      child: const PhotoSlotBox(
        border: true,
        child: Center(
          child: Icon(Icons.add, color: DdColors.photoSlotIcon, size: DdSize.iconMedium),
        ),
      ),
    ),
  );
}

/// A slot whose photo is being prepared or uploaded.
class BusyPhotoSlot extends StatelessWidget {
  const BusyPhotoSlot({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).photosUploading,
    child: const PhotoSlotBox(
      child: Center(
        child: SizedBox.square(
          dimension: DdSize.iconMedium,
          child: CircularProgressIndicator(strokeWidth: 2, color: DdColors.inkMuted),
        ),
      ),
    ),
  );
}

/// A slot after the + slot: not usable until the ones before it are filled.
class EmptyPhotoSlot extends StatelessWidget {
  const EmptyPhotoSlot({super.key});

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(child: PhotoSlotBox(child: SizedBox.shrink()));
}
