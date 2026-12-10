import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content.dart';
import '../design/action_button.dart';
import '../design/form_controls.dart';
import '../design/tokens.dart';
import '../enquiry_client.dart';
import '../site_controller.dart';

/// "Enter your email address" with its attached red "Get started": posts
/// `{email, source: "gts-home"}` to the enquiries service.
class EmailCapture extends ConsumerStatefulWidget {
  const EmailCapture({super.key, required this.compact});

  final bool compact;

  @override
  ConsumerState<EmailCapture> createState() => _EmailCaptureState();
}

class _EmailCaptureState extends ConsumerState<EmailCapture> {
  final _email = TextEditingController();
  bool _sending = false;
  bool _done = false;
  String? _message;
  bool _error = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending) return;
    final value = _email.text;
    if (!isPlausibleEmail(value)) {
      setState(() {
        _error = true;
        _message = SiteCopy.emailInvalid;
      });
      return;
    }
    setState(() {
      _sending = true;
      _error = false;
      _message = null;
    });
    final result = await ref.read(enquiryClientProvider).submitEmail(value);
    if (!mounted) return;
    setState(() {
      _sending = false;
      switch (result) {
        case EnquiryReceived():
          _done = true;
          _message = SiteCopy.emailReceived;
          _email.clear();
        case EnquiryRefused(:final message):
          _error = true;
          _message = message;
        case EnquiryRateLimited():
          _error = true;
          _message = SiteCopy.rateLimited;
        case EnquiryFailed():
          _error = true;
          _message = SiteCopy.sendFailed;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final compact = widget.compact;
    final height = compact ? GtsLayout.touchTarget : GtsLayout.controlHeight;
    final focus = ref.read(siteNavigatorProvider).emailFocus;
    final field = SiteTextField(
      controller: _email,
      focusNode: focus,
      hint: SiteCopy.emailHint,
      height: height,
      error: _error,
      strokeColor: GtsColors.accent,
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email],
      textInputAction: TextInputAction.send,
      onSubmitted: (_) => _submit(),
      maxLength: 254,
    );
    final button = ActionButton(
      label: SiteCopy.getStarted,
      style: ActionButtonStyle.filled,
      width: GtsLayout.captureButtonWidth,
      height: height,
      busy: _sending,
      onPressed: _submit,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth:
                GtsLayout.captureFieldWidth + GtsLayout.captureButtonWidth,
          ),
          child: Row(
            children: [
              Expanded(child: field),
              button,
            ],
          ),
        ),
        AnimatedSwitcher(
          duration: GtsMotion.standard,
          child: _message == null
              ? const SizedBox(height: 40, key: ValueKey('none'))
              : Padding(
                  key: ValueKey(_message),
                  padding: const EdgeInsets.only(top: 14),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      _message!,
                      textAlign: TextAlign.center,
                      style: GtsType.status.copyWith(
                        color: _error && !_done
                            ? GtsColors.accent
                            : GtsColors.grey600,
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
