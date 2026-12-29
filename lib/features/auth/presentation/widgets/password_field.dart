import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_sticker.dart';
import '../../../../core/widgets/sticker/dd_sticker_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/password_rules.dart';

/// A password box: dots, with an eye button to show it.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    required this.autofillHint,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;

  /// Tells the password manager whether to fill a saved password or suggest a new one.
  final String autofillHint;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  var _shown = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DdStickerField(
      controller: widget.controller,
      label: widget.label,
      obscured: !_shown,
      autocorrect: false,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      autofillHints: [widget.autofillHint],
      inputFormatters: [LengthLimitingTextInputFormatter(maxPasswordLength)],
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      trailing: IconButton(
        tooltip: _shown ? l10n.passwordHide : l10n.passwordShow,
        onPressed: () => setState(() => _shown = !_shown),
        icon: Icon(_shown ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: DdSticker.hint),
      ),
    );
  }
}
