import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/sticker/dd_sticker_choice.dart';
import '../../../../l10n/app_localizations.dart';

/// "Resend code", after a one-minute wait: the server refuses a new code sooner than that.
class ResendCode extends StatefulWidget {
  const ResendCode({super.key, required this.onResend});

  /// Null while something else is happening.
  final VoidCallback? onResend;

  static const wait = Duration(minutes: 1);

  @override
  State<ResendCode> createState() => _ResendCodeState();
}

class _ResendCodeState extends State<ResendCode> {
  late final Timer _timer;
  var _left = ResendCode.wait.inSeconds;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _left--);
      if (_left == 0) timer.cancel();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final time = '${_left ~/ 60}:${(_left % 60).toString().padLeft(2, '0')}';
    return DdStickerLink(
      label: _left > 0 ? l10n.signInResendIn(time) : l10n.signInResend,
      onPressed: _left > 0 ? null : widget.onResend,
    );
  }
}
