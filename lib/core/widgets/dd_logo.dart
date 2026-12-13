import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/dd_typography.dart';

/// The lowercase "double dat" wordmark.
class DdLogo extends StatelessWidget {
  const DdLogo({super.key});

  @override
  Widget build(BuildContext context) => Text(AppLocalizations.of(context).appName, style: DdText.logo);
}
