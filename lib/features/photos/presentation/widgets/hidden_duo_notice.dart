import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../duos/domain/duo.dart';
import '../photo_providers.dart';

/// Who still needs a photo before other duos can see this duo in Discover (`private.duo_visible` needs one each).
enum MissingPhoto { none, mine, friend }

MissingPhoto missingPhoto(WidgetRef ref, MyDuo myDuo) {
  final mine = ref.watch(mainPhotoPathProvider(myDuo.myId));
  final friend = ref.watch(mainPhotoPathProvider(myDuo.partnerId));
  // Say nothing until both are known, so the notice doesn't flash while photos load or after an error.
  return switch ((mine, friend)) {
    (AsyncData(value: null), _) => MissingPhoto.mine,
    (AsyncData(), AsyncData(value: null)) => MissingPhoto.friend,
    _ => MissingPhoto.none,
  };
}

/// Tells me when my duo is hidden from other duos because one of us has no photo. On Discover it offers a way
/// to add mine; on Your duos ([compact]) it is a short line on the duo card.
class HiddenDuoNotice extends ConsumerWidget {
  const HiddenDuoNotice({super.key, required this.myDuo, this.compact = false});

  final MyDuo myDuo;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (myDuo.isPending) return const SizedBox.shrink();
    final missing = missingPhoto(ref, myDuo);
    final text = switch (missing) {
      MissingPhoto.none => null,
      MissingPhoto.mine => l10n.hiddenNeedsYourPhoto,
      MissingPhoto.friend => l10n.hiddenNeedsFriendPhoto(myDuo.partner?.firstName ?? l10n.duosYourFriend),
    };
    if (text == null) return const SizedBox.shrink();

    if (compact) {
      return Padding(
        padding: const EdgeInsets.only(top: DdSpace.s3),
        child: Text(text, style: DdText.bodySmall),
      );
    }
    return Container(
      margin: const EdgeInsets.only(bottom: DdSpace.s4),
      padding: const EdgeInsets.all(DdSpace.s4),
      decoration: BoxDecoration(
        color: DdColors.surface,
        borderRadius: BorderRadius.circular(DdRadius.md),
        border: Border.all(color: DdColors.borderDashed),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: DdText.bodyText),
          if (missing == MissingPhoto.mine) ...[
            const SizedBox(height: DdSpace.s2),
            OutlinedButton(onPressed: () => context.goNamed(RouteNames.me), child: Text(l10n.hiddenAddPhoto)),
          ],
        ],
      ),
    );
  }
}
