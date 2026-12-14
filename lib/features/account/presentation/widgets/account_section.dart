import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_messages.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/account_repository.dart';
import '../../data/export_sharer.dart';

/// The Account rows on Me: download my data, and delete my account.
class AccountSection extends ConsumerStatefulWidget {
  const AccountSection({super.key});

  @override
  ConsumerState<AccountSection> createState() => _AccountSectionState();
}

class _AccountSectionState extends ConsumerState<AccountSection> {
  bool _exporting = false;

  Future<void> _export(BuildContext rowContext) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final box = rowContext.findRenderObject();
    final origin = box is RenderBox ? box.localToGlobal(Offset.zero) & box.size : null;
    setState(() => _exporting = true);
    try {
      final json = await ref.read(accountRepositoryProvider).exportData();
      await ref.read(exportSharerProvider).share(json, now: DateTime.now(), origin: origin);
    } on Failure catch (failure) {
      messenger.showSnackBar(SnackBar(content: Text(failureMessage(l10n, failure))));
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorUnknown)));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(DdRadius.md));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.meAccountHeader.toUpperCase(), style: DdText.label.copyWith(color: DdColors.inkMuted)),
        ),
        const SizedBox(height: DdSpace.s2),
        Builder(
          builder: (rowContext) => Material(
            // Its own Material, so the tile's background moves with it when rows above change height.
            type: MaterialType.transparency,
            child: ListTile(
              tileColor: DdColors.surface,
              shape: shape,
              minTileHeight: DdSize.minTouch,
              title: Text(l10n.meDownloadData, style: DdText.title),
              subtitle: Text(l10n.meDownloadDataHint, style: DdText.caption),
              trailing: _exporting
                  ? SizedBox.square(
                      dimension: DdSize.radio,
                      child: CircularProgressIndicator(strokeWidth: 3, semanticsLabel: l10n.loading),
                    )
                  : const Icon(Icons.download, color: DdColors.ink),
              onTap: _exporting ? null : () => _export(rowContext),
            ),
          ),
        ),
        const SizedBox(height: DdSpace.s2),
        Material(
          // Its own Material, so the tile's background moves with it when rows above change height.
          type: MaterialType.transparency,
          child: ListTile(
            tileColor: DdColors.surface,
            shape: shape,
            minTileHeight: DdSize.minTouch,
            title: Text(l10n.meDeleteAccount, style: DdText.title.copyWith(color: DdColors.danger)),
            trailing: const Icon(Icons.chevron_right, color: DdColors.danger),
            onTap: () => context.pushNamed(RouteNames.deleteAccount),
          ),
        ),
      ],
    );
  }
}
