import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/dd_colors.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_typography.dart';
import '../../../core/widgets/dd_primary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import 'join_duo_controller.dart';
import 'pending_invite.dart';

/// Join a friend's duo with their code. Signed out, the code is kept while the person signs up;
/// signed in, it joins at once and the friend then names the duo.
class JoinDuoScreen extends ConsumerStatefulWidget {
  const JoinDuoScreen({super.key});

  @override
  ConsumerState<JoinDuoScreen> createState() => _JoinDuoScreenState();
}

class _JoinDuoScreenState extends ConsumerState<JoinDuoScreen> {
  late final _code = TextEditingController(text: ref.read(pendingInviteCodeProvider) ?? '');
  String? _formatError;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  bool get _signedIn => ref.read(currentUserIdProvider).value != null;

  void _leave() {
    ref.read(pendingInviteCodeProvider.notifier).clear();
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed(_signedIn ? RouteNames.duos : RouteNames.welcome);
    }
  }

  void _submit() {
    final code = normalizeInviteCode(_code.text);
    if (!isValidInviteCode(code)) {
      setState(() => _formatError = AppLocalizations.of(context).joinCodeInvalidFormat);
      return;
    }
    setState(() => _formatError = null);
    if (_signedIn) {
      ref.read(joinDuoControllerProvider.notifier).join(code);
    } else {
      ref.read(pendingInviteCodeProvider.notifier).save(code);
      context.goNamed(RouteNames.createAccount);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final signedIn = ref.watch(currentUserIdProvider).value != null;
    final state = ref.watch(joinDuoControllerProvider);

    ref.listen(joinDuoControllerProvider, (_, next) {
      if (next case AsyncData(value: final name?)) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.joinJoined(name.isEmpty ? l10n.duosYourFriend : name))));
        context.goNamed(RouteNames.duos);
      }
    });

    final serverError = switch (state) {
      AsyncError(:final error) => failureMessage(l10n, switch (error) {
        final Failure failure => failure,
        _ => const UnknownFailure(),
      }),
      _ => null,
    };

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(icon: const Icon(Icons.arrow_back), tooltip: l10n.back, onPressed: _leave),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: DdSpace.s6, vertical: DdSpace.s4),
          children: [
            Semantics(header: true, child: Text(l10n.joinTitle, style: DdText.h2)),
            const SizedBox(height: DdSpace.s2),
            Text(l10n.joinBody, style: DdText.bodyText.copyWith(color: DdColors.inkMuted)),
            const SizedBox(height: DdSpace.s6),
            Text(l10n.joinCodeLabel, style: DdText.label),
            const SizedBox(height: DdSpace.s2),
            TextField(
              controller: _code,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              style: DdText.title.copyWith(letterSpacing: 2),
              decoration: InputDecoration(hintText: l10n.joinCodeHint, errorText: _formatError ?? serverError),
            ),
            if (!signedIn) ...[const SizedBox(height: DdSpace.s2), Text(l10n.joinSignedOutHelp, style: DdText.caption)],
            const SizedBox(height: DdSpace.s6),
            DdPrimaryButton(
              label: signedIn ? l10n.joinSubmit : l10n.joinContinue,
              loading: state.isLoading,
              onPressed: _submit,
            ),
            const SizedBox(height: DdSpace.s2),
            TextButton(onPressed: _leave, child: Text(l10n.joinNotNow)),
          ],
        ),
      ),
    );
  }
}
