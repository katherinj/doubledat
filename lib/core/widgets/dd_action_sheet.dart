import 'package:material_ui/material_ui.dart';

import '../theme/dd_colors.dart';
import '../theme/dd_spacing.dart';
import '../theme/dd_typography.dart';

/// One choice in a ⋯ menu. [danger] actions (report, leave) are in the danger color.
typedef DdSheetAction<T> = ({T value, String label, IconData icon, bool danger});

/// A ⋯ menu as a bottom sheet of full-width rows. Completes with the chosen value, or null if dismissed.
Future<T?> showDdActionSheet<T>(BuildContext context, List<DdSheetAction<T>> actions) => showModalBottomSheet<T>(
  context: context,
  useSafeArea: true,
  // Over the whole screen, tab bar included, not just the tab it was opened from.
  useRootNavigator: true,
  showDragHandle: true,
  backgroundColor: DdColors.surface,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(DdRadius.sheet))),
  builder: (context) => Padding(
    padding: const EdgeInsets.only(bottom: DdSpace.s6),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final action in actions)
          ListTile(
            minTileHeight: DdSize.minTouch + DdSpace.s2,
            leading: Icon(action.icon, color: action.danger ? DdColors.danger : DdColors.ink),
            title: Text(
              action.label,
              style: DdText.bodyText.copyWith(color: action.danger ? DdColors.danger : DdColors.ink),
            ),
            onTap: () => Navigator.of(context).pop(action.value),
          ),
      ],
    ),
  ),
);
