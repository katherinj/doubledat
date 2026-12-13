import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../core/widgets/dd_primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/duo.dart';

/// D03 first step: get a code, share it, wait for the friend to join.
class InviteStep extends StatelessWidget {
  const InviteStep({
    super.key,
    required this.invite,
    required this.busy,
    required this.notJoinedYet,
    required this.now,
    required this.onGetCode,
    required this.onCheck,
  });

  final DuoInvite? invite;
  final bool busy;
  final bool notJoinedYet;
  final DateTime now;
  final VoidCallback onGetCode;
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final invite = this.invite;
    return Container(
      padding: const EdgeInsets.all(DdSpace.s5),
      decoration: BoxDecoration(
        color: DdColors.surface,
        borderRadius: BorderRadius.circular(DdRadius.lg),
        boxShadow: DdElevation.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.makeDuoInviteTitle, style: DdText.title),
          const SizedBox(height: DdSpace.s2),
          Text(l10n.makeDuoInviteBody, style: DdText.bodySmall.copyWith(color: DdColors.inkMuted)),
          const SizedBox(height: DdSpace.s5),
          if (invite == null)
            DdPrimaryButton(label: l10n.makeDuoGetCode, loading: busy, onPressed: onGetCode)
          else if (!invite.expiresAt.isAfter(now)) ...[
            Text(l10n.makeDuoExpired, style: DdText.bodyText),
            const SizedBox(height: DdSpace.s3),
            DdPrimaryButton(label: l10n.makeDuoNewCode, loading: busy, onPressed: onGetCode),
          ] else ...[
            _CodeBox(invite: invite),
            const SizedBox(height: DdSpace.s5),
            Text(l10n.makeDuoWaiting, style: DdText.label, textAlign: TextAlign.center),
            if (notJoinedYet) ...[
              const SizedBox(height: DdSpace.s1),
              Text(l10n.makeDuoNotYet, style: DdText.caption, textAlign: TextAlign.center),
            ],
            const SizedBox(height: DdSpace.s3),
            OutlinedButton(onPressed: busy ? null : onCheck, child: Text(l10n.makeDuoCheckAgain)),
          ],
        ],
      ),
    );
  }
}

class _CodeBox extends StatelessWidget {
  const _CodeBox({required this.invite});

  final DuoInvite invite;

  Future<void> _copy(BuildContext context) async {
    final message = AppLocalizations.of(context).makeDuoCopied;
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: invite.code));
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final expires = DateFormat.MMMd(locale).format(invite.expiresAt.toLocal());
    return Container(
      padding: const EdgeInsets.all(DdSpace.s4),
      decoration: BoxDecoration(color: DdColors.pinkSoft, borderRadius: BorderRadius.circular(DdRadius.md)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.makeDuoCodeLabel, style: DdText.overline, textAlign: TextAlign.center),
          const SizedBox(height: DdSpace.s2),
          SelectableText(invite.code, style: DdText.h2.copyWith(letterSpacing: 4), textAlign: TextAlign.center),
          const SizedBox(height: DdSpace.s1),
          Text(l10n.makeDuoExpires(expires), style: DdText.caption, textAlign: TextAlign.center),
          const SizedBox(height: DdSpace.s3),
          TextButton.icon(
            onPressed: () => _copy(context),
            icon: const Icon(Icons.copy, size: DdSize.iconMedium),
            label: Text(l10n.makeDuoCopy),
          ),
        ],
      ),
    );
  }
}
