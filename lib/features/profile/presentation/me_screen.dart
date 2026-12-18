import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/dd_colors.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/presentation/widgets/account_section.dart';
import '../../auth/data/auth_repository.dart';
import '../../location/presentation/widgets/discovery_section.dart';
import '../../notifications/data/push_registration.dart';
import '../../photos/presentation/widgets/my_photo_slots.dart';
import '../data/profile_repository.dart';
import '../domain/profile.dart';

/// The signed-in home for now: a read-only summary of your profile and sign out.
/// Grows into D14 Me and settings.
class MeScreen extends ConsumerWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(myProfileProvider).value;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: DdSpace.s5, vertical: DdSpace.s4),
          children: [
            Semantics(header: true, child: Text(l10n.meTitle, style: DdText.h2)),
            const SizedBox(height: DdSpace.s5),
            Semantics(header: true, child: Text(l10n.photosTitle, style: DdText.title)),
            const SizedBox(height: DdSpace.s3),
            const MyPhotoSlots(),
            const SizedBox(height: DdSpace.s5),
            if (profile != null) _ProfileCard(profile: profile),
            const SizedBox(height: DdSpace.s4),
            Material(
              // Its own Material, so the tile's background moves with it when rows above change height.
              type: MaterialType.transparency,
              child: ListTile(
                tileColor: DdColors.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DdRadius.md)),
                minTileHeight: DdSize.minTouch,
                title: Text(l10n.meAppBackground, style: DdText.title),
                trailing: const Icon(Icons.chevron_right, color: DdColors.ink),
                onTap: () => context.pushNamed(RouteNames.background),
              ),
            ),
            const SizedBox(height: DdSpace.s6),
            const DiscoverySection(),
            const SizedBox(height: DdSpace.s6),
            const AccountSection(),
            const SizedBox(height: DdSpace.s6),
            OutlinedButton(onPressed: () => _signOut(ref), child: Text(l10n.meSignOut)),
          ],
        ),
      ),
    );
  }
}

/// Stops this device's pushes first: the server only lets me remove my own token while I'm signed in.
Future<void> _signOut(WidgetRef ref) async {
  await ref.read(pushRegistrationProvider).unregister();
  await ref.read(authRepositoryProvider).signOut();
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile});

  final Profile profile;

  String _gender(AppLocalizations l10n, String key, {required bool dating}) => switch (key) {
    GenderKeys.woman => dating ? l10n.datingWomen : l10n.genderWoman,
    GenderKeys.man => dating ? l10n.datingMen : l10n.genderMan,
    GenderKeys.nonbinary => dating ? l10n.datingNonbinary : l10n.genderNonbinary,
    _ => key,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final identity = profile.genderIdentity.map((g) => _gender(l10n, g, dating: false)).join(', ');
    final interested = profile.interestedIn.map((g) => _gender(l10n, g, dating: true)).join(', ');
    return Container(
      padding: const EdgeInsets.all(DdSpace.s5),
      decoration: BoxDecoration(
        color: DdColors.surface,
        borderRadius: BorderRadius.circular(DdRadius.lg),
        boxShadow: DdElevation.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(profile.firstName, style: DdText.h3),
          if (profile.pronouns.isNotEmpty) Text(profile.pronouns.join(', '), style: DdText.caption),
          if (identity.isNotEmpty) ...[const SizedBox(height: DdSpace.s3), Text(identity, style: DdText.bodyText)],
          if (interested.isNotEmpty) ...[
            const SizedBox(height: DdSpace.s3),
            Text(l10n.meInterestedIn, style: DdText.label),
            Text(interested, style: DdText.bodyText),
          ],
          const SizedBox(height: DdSpace.s3),
          Text(l10n.meAgeRange(profile.ageMin, profile.ageMax), style: DdText.bodyText),
          if (profile.bio case final bio?) ...[const SizedBox(height: DdSpace.s3), Text(bio, style: DdText.bodyText)],
          const SizedBox(height: DdSpace.s4),
          OutlinedButton(onPressed: () => context.pushNamed(RouteNames.editProfile), child: Text(l10n.meEditProfile)),
        ],
      ),
    );
  }
}
