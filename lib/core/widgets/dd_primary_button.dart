import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Full-width primary button with a loading state (DD-UXD-001 section 9, Buttons).
class DdPrimaryButton extends StatelessWidget {
  const DdPrimaryButton({super.key, required this.label, required this.onPressed, this.loading = false});

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    return FilledButton(
      onPressed: loading ? null : onPressed,
      child: loading
          ? SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: onPrimary,
                semanticsLabel: AppLocalizations.of(context).loading,
              ),
            )
          : Text(label),
    );
  }
}
