import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../l10n/app_localizations.dart';

/// The longest message the server accepts (send_message()).
const maxMessageLength = 2000;

/// The message box and the round send button in the mix color. [onSend] returns true once the message is
/// sent; the box clears only then, so nothing typed is lost when sending fails.
class ChatComposer extends StatefulWidget {
  const ChatComposer({super.key, required this.mix, required this.onSend});

  final Color mix;
  final Future<bool> Function(String body) onSend;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _controller = TextEditingController();
  var _sending = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSend => !_sending && _controller.text.trim().isNotEmpty;

  Future<void> _send() async {
    if (!_canSend) return;
    setState(() => _sending = true);
    final sent = await widget.onSend(_controller.text.trim());
    if (!mounted) return;
    setState(() => _sending = false);
    if (sent) _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            minLines: 1,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [LengthLimitingTextInputFormatter(maxMessageLength)],
            onSubmitted: (_) => _send(),
            style: DdText.bodyText,
            decoration: InputDecoration(
              hintText: l10n.chatMessageHint,
              filled: true,
              fillColor: DdColors.surface,
              contentPadding: const EdgeInsets.symmetric(horizontal: DdSpace.s4 + 2, vertical: DdSpace.s3),
              constraints: const BoxConstraints(minHeight: DdSize.composerHeight),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DdRadius.lg),
                borderSide: const BorderSide(color: DdColors.border, width: 2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DdRadius.lg),
                borderSide: const BorderSide(color: DdColors.border, width: 2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DdRadius.lg),
                borderSide: BorderSide(color: widget.mix, width: 2),
              ),
            ),
          ),
        ),
        const SizedBox(width: DdSpace.s3 - 2),
        Semantics(
          button: true,
          enabled: _canSend,
          label: l10n.chatSend,
          excludeSemantics: true,
          child: Material(
            color: _canSend ? widget.mix : widget.mix.withValues(alpha: 0.5),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _canSend ? _send : null,
              child: SizedBox.square(
                dimension: DdSize.composerHeight,
                child: _sending
                    ? const Padding(
                        padding: EdgeInsets.all(DdSpace.s3 + 2),
                        child: CircularProgressIndicator(strokeWidth: 2, color: DdColors.ink),
                      )
                    : const Icon(Icons.arrow_upward_rounded, color: DdColors.ink, size: DdSize.iconMedium),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
