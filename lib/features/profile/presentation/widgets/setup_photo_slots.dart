import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/failure_messages.dart';
import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../photos/domain/photo.dart';
import '../../../photos/presentation/widgets/photo_slot_parts.dart';
import '../setup_photos_controller.dart';

/// The three photo slots on D02 during setup. The photos stay on the phone until the profile is saved.
class SetupPhotoSlots extends ConsumerWidget {
  const SetupPhotoSlots({super.key, required this.enabled});

  /// False while the profile and photos are saving.
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(setupPhotosControllerProvider);
    final controller = ref.read(setupPhotosControllerProvider.notifier);

    Future<void> add() async {
      final source = await askPhotoSource(context);
      if (source != null) await controller.add(source);
    }

    Future<void> menu(int index) async {
      final choice = await askPhotoAction(context, isMain: index == 0);
      switch (choice) {
        case PhotoSlotAction.makeMain:
          controller.makeMain(index);
        case PhotoSlotAction.remove:
          controller.remove(index);
        case null:
          break;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(l10n.photosTitle, style: DdText.label)),
        const SizedBox(height: DdSpace.s2),
        IgnorePointer(
          ignoring: !enabled,
          child: PhotoSlotRow(
            children: [
              for (var i = 0; i < maxPhotos; i++)
                if (i < state.photos.length)
                  FilledPhotoSlot(
                    position: i + 1,
                    image: Image.memory(
                      state.photos[i],
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                    onTap: () => menu(i),
                  )
                else if (i == state.photos.length)
                  state.preparing ? const BusyPhotoSlot() : AddPhotoSlot(onTap: add)
                else
                  const EmptyPhotoSlot(),
            ],
          ),
        ),
        const SizedBox(height: DdSpace.s2),
        Text(
          state.photos.isEmpty ? l10n.profilePhotosHint : l10n.photosMainHint,
          style: DdText.caption.copyWith(color: DdColors.inkMuted),
        ),
        if (state.failure case final failure?) ...[
          const SizedBox(height: DdSpace.s2),
          Text(failureMessage(l10n, failure), style: DdText.caption.copyWith(color: DdColors.danger)),
        ],
      ],
    );
  }
}
