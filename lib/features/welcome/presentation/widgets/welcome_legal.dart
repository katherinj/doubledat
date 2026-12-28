import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/links/link_opener.dart';
import '../../../../core/theme/dd_sticker.dart';
import '../../../../l10n/app_localizations.dart';

/// The line under the Welcome buttons, linking to the Terms, Privacy and Cookies pages.
class WelcomeLegal extends ConsumerStatefulWidget {
  const WelcomeLegal({super.key});

  @override
  ConsumerState<WelcomeLegal> createState() => _WelcomeLegalState();
}

class _WelcomeLegalState extends ConsumerState<WelcomeLegal> {
  late final _terms = TapGestureRecognizer()..onTap = () => _open(DdLinks.terms);
  late final _privacy = TapGestureRecognizer()..onTap = () => _open(DdLinks.privacy);
  late final _cookies = TapGestureRecognizer()..onTap = () => _open(DdLinks.cookies);

  /// Stand in for the links, so the sentence can be split wherever a translation puts them.
  static const _termsMark = '\u0001';
  static const _privacyMark = '\u0002';
  static const _cookiesMark = '\u0003';
  static final _parts = RegExp('[$_termsMark$_privacyMark$_cookiesMark]|[^$_termsMark$_privacyMark$_cookiesMark]+');

  Future<void> _open(Uri url) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context).errorLinkNotOpened;
    final opened = await ref.read(linkOpenerProvider).open(url);
    if (!opened) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    _cookies.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    TextSpan link(String text, TapGestureRecognizer onTap) =>
        TextSpan(text: text, style: DdSticker.legalLink, recognizer: onTap);

    return Text.rich(
      TextSpan(
        children: [
          for (final part in _parts.allMatches(l10n.welcomeLegal(_termsMark, _privacyMark, _cookiesMark)))
            switch (part[0]) {
              _termsMark => link(l10n.welcomeTermsLink, _terms),
              _privacyMark => link(l10n.welcomePrivacyLink, _privacy),
              _cookiesMark => link(l10n.welcomeCookiesLink, _cookies),
              final text => TextSpan(text: text),
            },
        ],
      ),
      style: DdSticker.legal,
      textAlign: TextAlign.center,
    );
  }
}
